{ theme, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../common/optional/hardware/bluetooth.nix
    ../../common/optional/hardware/logitech.nix

    ../../common/optional/hardware/gpu/nvidia-prime.nix

    ../../common/optional/boot/grub.nix

    ../../common/optional/desktop/gnome.nix
    # ../../common/optional/desktop/cosmic.nix

    ../../common/optional/services/backlight.nix

    ../../common/optional/services/temperature.nix
    ../../common/optional/services/dev

    ../../common/users/g8fuentes.nix
    ../../common/optional/stylix.nix

  ];

  console.keyMap = "br-abnt2";
  services.xserver.xkb.layout = "br";
  services.xserver.xkb.variant = "abnt2";

  stylix.image = theme.wallpaper "avell";
  networking.hostName = "avell";

}
