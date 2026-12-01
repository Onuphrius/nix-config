{
  flake.modules.nixos.direnv = {
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
      silent = true;
      settings = {
        hide_env_diff = true;
      };
    };
    environment.variables.DIRENV_LOG_FORMAT = "";
  };
}
