{
  flake.modules.homeManager.niri = {config, pkgs, wallpapers, ...}: {
    programs.niri = {
      enable = true;
      package = pkgs.niri;
      settings = {
        input = {
          keyboard = {
            xkb = {
              layout = "de";
              numlock = "on";
            };
          };
        };

        output = {
          "*" = {
            mode = {
              width = 1920;
              height = 1080;
              refresh = 144.0;
            };
            background = {
              path = "${wallpapers}/dark_queen.jpg";
              fit = "fill";
            };
          };
        };

        layout = {
          gaps = 5;
          struts = {
            left = 0;
            right = 0;
            top = 0;
            bottom = 0;
          };
        };

        prefer-no-csd = true;
        screenshot-path = "~/Pictures/Screenshots/screenshot-%Y-%m-%d %H:%M:%S.png";

        binds = {
          "Super+Q" = { action = "close-window"; };
          "Super+T" = { action = "spawn"; args = ["kitty"]; };
          "Super+S" = { action = "spawn"; args = ["sh" "-c" "grim -g \"$(slurp)\" - | wl-copy"]; };
          "Super+L" = { action = "spawn"; args = ["hyprlock"]; };
          "Super+N" = { action = "spawn"; args = ["wlsunset-toggle"]; };
          "Super+W" = {
            action = "spawn";
            args = ["rofi" "-show" "window" "-theme-str" "window { location: west; width: 20%;} inputbar {enabled: false;} listview {lines: 10; columns:1;}" "-window-format" "{t}"];
          };

          # Window navigation
          "Super+Left" = { action = "focus-column-left"; };
          "Super+Right" = { action = "focus-column-right"; };
          "Super+Up" = { action = "focus-window-up"; };
          "Super+Down" = { action = "focus-window-down"; };

          # Window movement
          "Super+Shift+Left" = { action = "move-column-left"; };
          "Super+Shift+Right" = { action = "move-column-right"; };
          "Super+Shift+Up" = { action = "move-window-up"; };
          "Super+Shift+Down" = { action = "move-window-down"; };

          # Workspace navigation
          "Super+1" = { action = "focus-workspace"; args = [1]; };
          "Super+2" = { action = "focus-workspace"; args = [2]; };
          "Super+3" = { action = "focus-workspace"; args = [3]; };
          "Super+4" = { action = "focus-workspace"; args = [4]; };
          "Super+5" = { action = "focus-workspace"; args = [5]; };
          "Super+6" = { action = "focus-workspace"; args = [6]; };
          "Super+7" = { action = "focus-workspace"; args = [7]; };
          "Super+8" = { action = "focus-workspace"; args = [8]; };
          "Super+9" = { action = "focus-workspace"; args = [9]; };
          "Super+0" = { action = "focus-workspace"; args = [10]; };

          # Workspace movement
          "Super+Shift+1" = { action = "move-window-to-workspace"; args = [1]; };
          "Super+Shift+2" = { action = "move-window-to-workspace"; args = [2]; };
          "Super+Shift+3" = { action = "move-window-to-workspace"; args = [3]; };
          "Super+Shift+4" = { action = "move-window-to-workspace"; args = [4]; };
          "Super+Shift+5" = { action = "move-window-to-workspace"; args = [5]; };
          "Super+Shift+6" = { action = "move-window-to-workspace"; args = [6]; };
          "Super+Shift+7" = { action = "move-window-to-workspace"; args = [7]; };
          "Super+Shift+8" = { action = "move-window-to-workspace"; args = [8]; };
          "Super+Shift+9" = { action = "move-window-to-workspace"; args = [9]; };
          "Super+Shift+0" = { action = "move-window-to-workspace"; args = [10]; };

          "Super+D" = { action = "spawn"; args = ["rofi" "-show" "drun"]; };
        };

        animations = {
          slowdown = 3.0;
        };
      };
    };

    home.packages = with pkgs; [
      grim
      slurp
    ];
  };
}
