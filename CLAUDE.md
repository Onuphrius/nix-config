# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A personal NixOS flake configuration using the **dendritic pattern**: instead of a
fixed directory layout where files are imported by path from a central place,
every `.nix` file under `modules/` is auto-discovered via `import-tree` and
contributes to the flake by setting attributes under `flake.modules.nixos.<name>`
or `flake.modules.homeManager.<name>`. There is no central list of imports to edit —
adding a new module file is enough to make it discoverable by name everywhere else.

## Commands

- Build/switch the system (must be run as root/with sudo on the target host):
  `sudo nixos-rebuild switch --flake .#pc`
- Build without activating (good for checking that a change evaluates/builds):
  `nixos-rebuild build --flake .#pc` or `nix build .#nixosConfigurations.pc.config.system.build.toplevel`
- Check flake evaluation/syntax without building derivations:
  `nix flake check`
- Format a nix file: no formatter is configured in the flake; match the existing
  file's indentation style exactly (tabs appear in some older files, spaces in newer ones).
- Update inputs: `nix flake update` (updates `flake.lock`), or
  `nix flake lock --update-input <name>` for a single input.
- There is only one host defined: `pc`. There are no tests in this repo.

## Architecture

### Entry point and module aggregation

- `flake.nix` defines flake inputs (nixpkgs 26.05, nixpkgs-unstable, home-manager,
  disko, `import-tree`, `flake-parts`, and a `wallpapers` input) and calls
  `inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules)`.
  `import-tree` recursively collects every `.nix` file under `modules/` and feeds
  them all to flake-parts as module imports — this is the entire wiring mechanism.
- `modules/flake-parts.nix` pulls in the flake-parts `modules` flake module (which
  provides the `flake.modules.*` namespace used everywhere) and the home-manager
  flake module, and sets `systems = [ "x86_64-linux" ]`.

### The `flake.modules.*` convention (dendritic pattern)

Every module file sets one or more named entries under:

- `flake.modules.nixos.<name>` — a NixOS module fragment
- `flake.modules.homeManager.<name>` — a home-manager module fragment

A file can define a leaf module directly (e.g. `modules/desktop/sway.nix` sets
`flake.modules.homeManager.sway` to actual sway config), or it can be a grouping
module that just imports other named modules by referencing
`config.flake.modules.nixos` / `config.flake.modules.homeManager` (e.g.
`modules/system/default.nix` builds `flake.modules.nixos.system` out of
`bootloader`, `plymouth`, `networking`, `nix`, `ssh`, `security`, etc.). This
"`default.nix` per directory re-exports the directory's modules under one name"
pattern repeats in `modules/desktop/default.nix` and `modules/programs/default.nix`.

Because all modules share one flat namespace (`config.flake.modules.nixos.*` /
`config.flake.modules.homeManager.*`), module **names must be unique across the
whole repo** regardless of which directory they live in — there's no per-directory
scoping. When adding a new module, give it a distinct `flake.modules.<class>.<name>`
key and wire it into the relevant `default.nix`'s `imports` list (or directly into
a host's module list) to actually have it applied.

### Hosts

- `modules/hosts/pc/default.nix` is where an actual `nixosConfigurations.pc` is
  instantiated via `inputs.nixpkgs.lib.nixosSystem`. It assembles a host by
  listing named entries from `config.flake.modules.nixos` (e.g. `system`,
  `programs`, `desktop`, `user_bigschniff`, `nvidia`, `unstable`), directly
  includes host-local files that aren't registered as named modules
  (`./_hardware.nix`, `./_disko.nix`), and configures home-manager for user
  `bigschniff` using named entries from `config.flake.modules.homeManager`.
- Files prefixed with `_` (e.g. `_hardware.nix`, `_disko.nix`, `_settings.nix`)
  are host-specific, plain NixOS/home-manager modules imported by relative path
  rather than registered under the `flake.modules.*` namespace — they're not
  meant to be reused by name from other hosts.
- To add a new host, create `modules/hosts/<name>/default.nix` following the
  `pc` example, plus any `_hardware.nix`/`_disko.nix` it needs.

### Directory layout by concern

- `modules/system/` — OS-level concerns (bootloader, nix settings, networking,
  security, ssh, internationalisation, nvidia, users) aggregated into
  `flake.modules.nixos.system`.
- `modules/desktop/` — Wayland/sway desktop environment, split across both
  `nixos` (e.g. `tuigreet` greeter) and `homeManager` (sway, waybar, mako, rofi,
  hyprlock, swayidle, wlsunset, fonts) modules, aggregated in one `default.nix`.
- `modules/programs/` — user-facing applications; also split across `nixos`
  (e.g. `steam`) and `homeManager` (kitty, zsh/shell, neovim, git, librewolf,
  discord, `cli-tools` package list) modules.
- `modules/services/` — standalone NixOS services not part of the `system`
  aggregate (ddclient, minecraft server) — pull these in explicitly per-host.
- `modules/unstable.nix` — adds an overlay exposing `pkgs.unstable` (nixpkgs-unstable
  with `allowUnfree`), for cherry-picking individual unstable packages.

### Known quirks

- `modules/hosts/pc/default.nix` sets `system = "x85_64-linux"` for the
  nixosSystem call — note this looks like a typo, but it is not relied upon
  elsewhere.
