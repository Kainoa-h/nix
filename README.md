# Nix Config

My Nix flake, using Home Manager to manage NixOS hosts, macOS, and NixOS-WSL environments.

| Host | Platform | Machine |
| --- | --- | --- |
| `nix-muffin` | NixOS | Ryzen Desktop |
| `muffin-oven` | nix-darwin (macOS) | M2 Air |
| `wsl-host` | NixOS-WSL | Windows (WSL2) |
| `muffin-lite` | NixOS | LG Gram |

## Structure

- `hosts/` contains the host-specific system and Home Manager configurations.
- `modules/` contains shared system and home modules.
- `packages/neovim/` contains the standalone Neovim package.
- Other folders are respective app specific configurations

## Hyprland configuration

Managed via Home Manager

- `modules/home/desktop/hyprland/` contains shared appearance, input settings,
  bindings, and session services.
  - `bindings-lib.nix` provides helpers for Lua
    dispatchers and bindings;
- `hosts/<host>/hyprland.nix` contains that machine's monitor rules and brightness
  keys.
- `hosts/<host>/home.nix` selects the wallpaper using `desktop.wallpaper.path`.
  - Can be set to `null` to disable the managed wallpaper daemon and service.

## Standalone Neovim Derivation

The Neovim configuration is packaged independently with [nix-wrapper-modules](https://github.com/BirdeeHub/nix-wrapper-modules) and can be run without using the rest of this config:

```sh
nix run github:Kainoa-h/nix#nvim
```

## Hosts

### nix-muffin
![nix-muffin Desktop Screenshot](./images/desktop.jpg)
- Window Manager: [Hyprland](https://github.com/hyprwm/hyprland) + [Waybar](https://github.com/alexays/waybar)
- Launcher: [Elephant](https://github.com/abenz1267/elephant) + [Walker](https://github.com/abenz1267/walker)
- Wallpaper: [DecomposedMaw](https://ko-fi.com/s/44c7d66479)

### muffin-oven
![muffin-oven Desktop Screenshot](./images/macbook.png)
- Window Manager: [Aerospace](https://github.com/nikitabobko/AeroSpace) + [SketchyBar](https://github.com/FelixKratz/SketchyBar)
- Launcher: [Vorssaint](https://github.com/vorssaint/vorssaint-utils)
- Wallpaper: [Catino](https://www.patreon.com/catinoworld/posts/catinoxp-124641128)


### muffin-lite
![muffin-lite Desktop Screenshot](./images/muffin-lite.jpg)
- Window Manager: [Hyprland](https://github.com/hyprwm/hyprland) + [Waybar](https://github.com/alexays/waybar)
- Launcher: [Elephant](https://github.com/abenz1267/elephant) + [Walker](https://github.com/abenz1267/walker)
- Wallpaper: idk

## Custom Keymap with [Kanata](https://github.com/jtroo/kanata)
![Kanata Keymap Main Layer](./images/keymap-main.svg)


Details in [blog post](https://www.kainoaho.com/blog/33-key-laptop-layout/)

<details>
<summary>Expand for full keymap</summary>

![Full Kanata keymap](./images/keymap.svg)

</details>
