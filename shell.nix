{ pkgs ? import <nixpkgs> {} }:
  pkgs.mkShell {
    shellHook = ''
    echo "❄️ NixOS config dev env loaded"
    '';
}
