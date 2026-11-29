{ config, lib, ... }:

let
  compositor = config.flake.wayland.defaultCompositor or "sway";
in
{
  flake.modules.homeManager.desktop = {
    imports = with config.flake.modules.homeManager; [
      font
      hyprlock
      mako
      rofi
      swayidle
      waybar
      wlsunset
    ] ++ lib.optional (compositor == "sway") sway
      ++ lib.optional (compositor == "niri") niri;
  };
  flake.modules.nixos.desktop = {
    imports = with config.flake.modules.nixos; [
      tuigreet
    ];
  };
}

