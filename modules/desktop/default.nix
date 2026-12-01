{ config, ... }:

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
      sway
    ];
  };
  flake.modules.nixos.desktop = {
    imports = with config.flake.modules.nixos; [
      greeter
    ];
  };
}

