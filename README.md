# larpix

My personal NixOS configuration for a single machine (`larpix`). Uses flakes, `flake-parts`, and `import-tree` to automatically load modules, with [mango](https://github.com/mangowm/mango) as the Wayland compositor and [Home Manager](https://github.com/nix-community/home-manager) as a NixOS module.

## Structure

- `flake.nix` — inputs and flake definition
- `modules/system/` — NixOS modules (host, users, networking, boot, nix settings, etc.)
- `modules/hardware/` — hardware-specific config (graphics, sound, bluetooth, power, ...)
- `modules/desktop/` — desktop setup (mango, portals, clipboard, screenshots, cursor, menus)
- `modules/home/` — Home Manager modules (shell, editor, browser, terminal, apps)
- `modules/themes/` — Stylix palette (Builtin Pastel Dark, Base24)
- `wallpapers/` — wallpapers

## TODO

- [ ] Change `modules/home/gaming.nix` a bit and add Prism Launcher.

## Usage

Rebuild the system:

```sh
sudo nixos-rebuild switch --flake .#larpix
```

Update flake inputs:

```sh
nix flake update
```

Garbage collect old generations (also runs automatically weekly):

```sh
sudo nix-collect-garbage --delete-older-than 14d
```
