{ config, ... }:

{
  flake.modules.nixos.system = {
    imports = with config.flake.modules.nixos; [
      bootloader
      plymouth
      internationalisation
      networking
      nix
      ssh
      security
      direnv
    ];
  };
}
