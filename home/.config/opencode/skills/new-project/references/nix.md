# Nix development environment

Use `nix develop` for interactive work and `nix develop --command make check`
for unattended validation. Provide `nix-shell shell.nix --run 'make check'`
for Machina. Both entry points must select the same tools and versions.

## One shell, one pin

Define `devShells.<system>.default` in `flake.nix`, passing pinned `pkgs` to
`shell.nix`. Include `x86_64-linux` and other supported systems. For example:

```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }: {
    devShells = nixpkgs.lib.genAttrs [ "x86_64-linux" ] (system: {
      default = import ./shell.nix { pkgs = nixpkgs.legacyPackages.${system}; };
    });
  };
}
```

Generate and track `flake.lock`. Let `shell.nix` use the same lock when
called directly. Adapt `example` and `EXAMPLE` to the project name, using
a valid uppercase shell identifier for the marker.

```nix
{ pkgs ?
    let
      pin = (builtins.fromJSON (builtins.readFile ./flake.lock)).nodes.nixpkgs.locked;
    in import (builtins.fetchTarball {
      url = "https://github.com/${pin.owner}/${pin.repo}/archive/${pin.rev}.tar.gz";
      sha256 = pin.narHash;
    }) {}
}:
pkgs.mkShell {
  packages = [ pkgs.gnumake pkgs.git ];
  shellHook = ''
    export EXAMPLE_DEV_SHELL=1
    case "''${PS1:-}" in
      *"[example-dev]"*) ;;
      *) export PS1="[example-dev] ''${PS1:-}" ;;
    esac
  '';
}
```

Add the project's runtimes, package managers and other required tools to
`packages`. For Python, include uv and set `UV_PYTHON` to the chosen Nix
interpreter's absolute path and `UV_PYTHON_DOWNLOADS = "never"` in `mkShell`.
Keep dependency installation in `make setup`, outside the shell hook.

Git-backed flakes see only tracked files. Ensure new Nix files are visible to
the flake when validating; use an isolated copy if needed. Avoid changing
unrelated pins or relying on the host's Nix channels.
