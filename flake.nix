{
    description = "NixOS configuration for nmoya";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
        nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

        home-manager = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = { nixpkgs, nixpkgs-unstable, home-manager, ... }:
    let
        system = "x86_64-linux";
        lib = nixpkgs.lib;
        pkgs = nixpkgs.legacyPackages.${system};
        unstablePkgs = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
        };

        # Enumerate every regular file of the flake source. When the flake
        # lives in a Git checkout or worktree, Nix copies only the
        # Git-tracked files into the store, so walking the flake source
        # yields exactly the tracked files (dotfiles/hidden paths included).
        trackedFiles =
            let
                walk = dir:
                    let
                        entries = builtins.readDir (if dir == "" then ./. else ./. + "/${dir}");
                    in
                    builtins.concatMap
                        (name:
                            let
                                path = if dir == "" then name else "${dir}/${name}";
                                type = entries.${name};
                            in
                            if name == ".git" then [ ]
                            else if type == "directory" then walk path
                            else if type == "regular" then [ path ]
                            else [ ])
                        (builtins.attrNames entries);
            in
            builtins.sort (a: b: a < b) (walk "");

        trackedFilesList = builtins.toFile "tracked-files.txt" (
            lib.concatStringsSep "\n" trackedFiles + "\n"
        );
    in
    {
        nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = {
                inherit unstablePkgs;
            };
            modules = [
                ./system/configuration.nix
                home-manager.nixosModules.home-manager
            ];
        };

        # Read-only repository validation, run by:
        #
        #     nix flake check --no-write-lock-file
        #
        # Together with `nix flake check` evaluating the flake and the
        # `nixosConfigurations.nixos` output above (so malformed Nix in the
        # flake or any imported configuration fails), this checks the Bash
        # syntax of every tracked shell script with `bash -n`:
        #
        #   - every tracked `*.sh` file,
        #   - every tracked file under `home/.tool_scripts/` (the executable
        #     helper scripts, dotfiles/hidden paths included),
        #   - any other tracked file that declares a Bash shebang.
        #
        # `bash -n` only parses, it never executes anything, so this check
        # never runs sudo, nixos-rebuild, the symlink installers or the
        # update scripts, never touches the live system, and (with
        # --no-write-lock-file) never writes flake.lock.
        checks.${system}.bash-syntax = pkgs.runCommand "bash-syntax-check"
            {
                nativeBuildInputs = [ pkgs.bash pkgs.coreutils ];
            }
            ''
                src=${./.}
                fail=0
                checked=0
                while IFS= read -r rel || [ -n "$rel" ]; do
                    [ -z "$rel" ] && continue
                    file="$src/$rel"
                    case "$rel" in
                        *.sh|home/.tool_scripts/*)
                            ;;
                        *)
                            # Only other files that are Bash scripts by shebang.
                            first=$(head -n 1 "$file" 2>/dev/null || true)
                            case "$first" in
                                '#!'*bash*) ;;
                                *) continue ;;
                            esac
                            ;;
                    esac
                    checked=$((checked + 1))
                    if ${pkgs.bash}/bin/bash -n "$file"; then
                        echo "bash -n OK: $rel"
                    else
                        echo "bash -n FAILED: $rel" >&2
                        fail=1
                    fi
                done < ${trackedFilesList}
                if [ "$fail" -ne 0 ]; then
                    echo "Bash syntax check failed for the script(s) listed above" >&2
                    exit 1
                fi
                echo "bash -n passed for $checked tracked shell script(s)"
                mkdir -p "$out"
            '';
    };
}
