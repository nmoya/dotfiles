# dotfiles

NixOS + Home Manager configuration and dotfiles for nmoya.

## Validating the repository

The single repository-owned validation command is:

```sh
nix flake check --no-write-lock-file
```

Run it from any clean checkout or Git worktree. It is non-privileged and
read-only, so developers, CI and Machina can all run the exact same check.

What it covers:

- **Bash syntax check** — the `checks.x86_64-linux.bash-syntax` flake check
  parses every Git-tracked shell script with `bash -n` (parse only, never
  executed). The check discovers files by walking the flake source itself,
  which Nix filters down to the Git-tracked files (hidden paths included),
  and selects:
  - every tracked `*.sh` file — root-level scripts and scripts in hidden
    directories included (e.g. `check_system_update.sh`,
    `system_update.sh`, `home/.tool_scripts/avitomp4.sh`),
  - any other tracked file that declares a Bash shebang — this covers the
    extensionless Bash helpers in `home/.tool_scripts/` (hidden paths
    included), while an extensionless non-Bash (e.g. Python) helper there
    is not treated as Bash.

  A script with invalid Bash syntax makes the command fail.
- **Nix evaluation** — `nix flake check` also evaluates the flake itself and
  the `nixosConfigurations.nixos` output (including `system/`, `home/` and
  everything they import), so malformed Nix in the flake or in any imported
  configuration makes the command fail, while the existing
  `nixosConfigurations.nixos` keeps evaluating.

What it deliberately does **not** do: it never runs `sudo`,
`nixos-rebuild switch`, the symlink installer (`create_symlinks.sh`), the
update scripts, or anything else that applies changes to the live system, and
`--no-write-lock-file` guarantees `flake.lock` is never written.

Note: Nix flakes only see Git-tracked files, so `git add` new scripts before
running the check, or they will not be picked up.
