{
  pkgs ? import <nixpkgs> { config.allowUnfree = true; },
}:
pkgs.callPackage (
  {
    mkShell,
    claude-code,
  }:
  mkShell {
    packages = [claude-code];
    shellHook = ''echo "❄️ NixOS config dev env loaded"'';
  }
) { }

