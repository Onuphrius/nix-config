{
  flake.modules.homeManager.cli-tools = { pkgs, ...}: {
    home.packages = with pkgs; [
      btop
      unzip
      tree
      fastfetch
      tack
    ];
  };
}
