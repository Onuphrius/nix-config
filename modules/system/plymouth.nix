{
  flake.modules.nixos.plymouth = { pkgs, ... }:
  let
    logo-theme = pkgs.runCommand "plymouth-theme-nixos-logo"
      { nativeBuildInputs = [ pkgs.librsvg ]; }
      ''
        dir=$out/share/plymouth/themes/nixos-logo
        mkdir -p $dir

        # render the logo large and sharp (change -w for a bigger/smaller logo)
        rsvg-convert -w 500 \
          ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg \
          -o $dir/logo.png

        cat > $dir/nixos-logo.plymouth <<EOF
        [Plymouth Theme]
        Name=NixOS Logo
        Description=Centered logo, no spinner
        ModuleName=script

        [script]
        ImageDir=$dir
        ScriptFile=$dir/nixos-logo.script
        EOF

        cat > $dir/nixos-logo.script <<'EOF'
        Window.SetBackgroundTopColor(0, 0, 0);
        Window.SetBackgroundBottomColor(0, 0, 0);

        logo.image = Image("logo.png");
        logo.sprite = Sprite(logo.image);
        logo.sprite.SetX(Window.GetX() + Window.GetWidth() / 2 - logo.image.GetWidth() / 2);
        logo.sprite.SetY(Window.GetY() + Window.GetHeight() / 2 - logo.image.GetHeight() / 2);
        EOF
      '';
  in
  {
    boot = {
      plymouth = {
        enable = true;
        theme = "nixos-logo";
        themePackages = [ logo-theme ];
      };

      consoleLogLevel = 3;
      initrd.verbose = false;
      initrd.systemd.enable = true;
      initrd.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_drm" ];
      kernelParams = [ "quiet" "splash" "udev.log_level=3" "rd.systemd.show_status=false" ];
    };
  };
}
