# larpix

My personal NixOS configuration for a single machine (`larpix`). Uses flakes, `flake-parts`, and `import-tree` to automatically load modules, with [mango](https://github.com/mangowm/mango) as the Wayland compositor and [Home Manager](https://github.com/nix-community/home-manager) as a NixOS module.

## Structure

- `flake.nix` — inputs and flake definition
- `modules/system/` — NixOS modules (host, users, networking, boot, nix settings, etc.)
- `modules/hardware/` — hardware-specific config (graphics, sound, bluetooth, power, ...)
- `modules/desktop/` — desktop setup (mango, portals, clipboard, screenshots, cursor, menus)
- `modules/home/` — Home Manager modules (shell, editor, browser, terminal, apps, gaming)
- `wallpapers/` — wallpapers

Steam and Prism Launcher are configured in `modules/home/base.nix`, while UMU Launcher has its own module in `modules/home/umu-launcher.nix`.

## Future ideas

- [ ] Maybe add `steam-tui` — a terminal UI client for `steamcmd`. It needs `steamcmd` initialized once (run `steamcmd +quit`, and possibly log in once) before it works; initialization could likely be automated in a Home Manager activation script.
- [ ] Adjust Yazi settings such as the number of columns; if changing the Tokyo Black flavor, check whether its pinned Nix fetch hash needs updating.
- [ ] Consider replacing the Python script used to apply declarative Helium settings with Nushell.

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
