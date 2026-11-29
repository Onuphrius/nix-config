{
  flake.wayland.defaultCompositor = "sway";
  programs.waybar.settings."sway/workspaces".persistent-workspaces = { "1" = []; "2" = []; "3" = []; "4" = [];};
}
