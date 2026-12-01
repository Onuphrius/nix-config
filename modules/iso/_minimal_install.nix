{self, pkgs, ...}:
{
  installer = pkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      "${pkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
      ./iso/minimal.nix
    ];
  };  
  packages."x86_64-linux".iso = self.nixosConfigurations.installer.config.system.build.isoImage;
}
