# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A personal NixOS flake configuration using the **dendritic pattern**: every `.nix` file under `modules/` is auto-discovered via `import-tree` and contributes to the flake by setting attributes under `flake.modules.nixos.<name>` or `flake.modules.homeManager.<name>`. There is no central list of imports to edit — adding a new module file is enough to make it discoverable by name everywhere else.

The flake supports multiple hosts (currently `pc` and `laptop`), each with its own NixOS configuration that reuses the shared module namespace.

## Commands

- **Build/switch a host**: `sudo nixos-rebuild switch --flake .#<hostname>` (e.g. `.#pc` or `.#laptop`)
- **Build without activating**: `nixos-rebuild build --flake .#<hostname>` or `nix build .#nixosConfigurations.<hostname>.config.system.build.toplevel`
- **Check flake syntax**: `nix flake check`
- **Update inputs**: `nix flake update` (all inputs) or `nix flake lock --update-input <name>` (single input)
- **Format nix files**: No formatter is configured; match the existing file's indentation (spaces in newer files, tabs in older ones)

## Architecture

### Entry point and module aggregation

- `flake.nix` defines inputs (nixpkgs 26.05, nixpkgs-unstable, home-manager, disko, import-tree, flake-parts, wallpapers) and calls `inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules)`. 
- `import-tree` recursively collects every `.nix` file under `modules/` and feeds them all to flake-parts as module imports — the entire auto-discovery mechanism.
- `modules/flake-parts.nix` pulls in the flake-parts `modules` flake module (enabling the `flake.modules.*` namespace) and the home-manager flake module, sets `systems = ["x86_64-linux"]`.

### The `flake.modules.*` namespace (dendritic pattern)

Every module file defines one or more named entries under:

- `flake.modules.nixos.<name>` — a NixOS module fragment
- `flake.modules.homeManager.<name>` — a home-manager module fragment

Modules can be:

- **Leaf modules**: define config directly (e.g. `modules/desktop/sway.nix` sets `flake.modules.homeManager.sway`)
- **Grouping modules**: import other named modules (e.g. `modules/system/default.nix` builds `flake.modules.nixos.system` out of `bootloader`, `internationalisation`, `networking`, `nix`, `ssh`, `security`). This "`default.nix` per directory re-exports the directory's modules under one name" pattern repeats in `modules/desktop/default.nix` and `modules/programs/default.nix`.

**Namespace rule**: module names must be unique across the whole repo — there's no per-directory scoping. When adding a new module, give it a distinct `flake.modules.<class>.<name>` key and wire it into the relevant `default.nix`'s `imports` list (or directly into a host's module list) to have it applied.

### Hosts

- `modules/hosts/<name>/default.nix` instantiates a `nixosConfigurations.<name>` via `inputs.nixpkgs.lib.nixosSystem`. It assembles a host by:
  - Listing named entries from `config.flake.modules.nixos` (e.g. `system`, `programs`, `desktop`, `user_bigschniff`, `nvidia`, `unstable`)
  - Directly including host-local files via relative path that aren't registered as named modules (`./_hardware.nix`, `./_settings.nix`, `./_disko.nix`)
  - Configuring home-manager for user `bigschniff` using named entries from `config.flake.modules.homeManager`

- Files prefixed with `_` (e.g. `_hardware.nix`, `_disko.nix`, `_settings.nix`) are **host-specific** and imported by relative path rather than registered under `flake.modules.*` — they're not meant to be reused by name across hosts.

**To add a new host**: create `modules/hosts/<name>/default.nix` following the `pc` example, plus any `_hardware.nix`/`_disko.nix` needed.

### Directory layout

- `modules/system/` — OS-level concerns (bootloader, nix settings, networking, security, ssh, internationalisation, users) aggregated into `flake.modules.nixos.system`
- `modules/desktop/` — Wayland/sway desktop environment split across nixos (`tuigreet` greeter) and homeManager (`sway`, `waybar`, `mako`, `rofi`, `hyprlock`, `swayidle`, `wlsunset`, fonts) modules
- `modules/programs/` — user-facing applications split across nixos (`steam`) and homeManager (`kitty`, `shell`, `neovim`, `git`, `librewolf`, `discord`, `cli-tools` package list)
- `modules/services/` — standalone NixOS services not part of the `system` aggregate (ddclient, minecraft_server) — pull these in explicitly per-host
- `modules/unstable.nix` — overlay exposing `pkgs.unstable` (nixpkgs-unstable with `allowUnfree`) for cherry-picking individual unstable packages

### Git state note

The `result` and `result-*` symlinks created by `nix build` are gitignored. Build outputs live in `/nix/store/`.
