{ theme, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../common/optional/hardware/bluetooth.nix
    ../../common/optional/hardware/logitech.nix

    ../../common/optional/hardware/gpu/nvidia-prime.nix

    ../../common/optional/boot/grub.nix

    ../../common/optional/login/gdm.nix

    ../../common/optional/desktop/gnome.nix
    ../../common/optional/desktop/hyprland.nix

    ../../common/optional/services/backlight.nix

    ../../common/optional/services/temperature.nix
    ../../common/optional/services/dev

    ../../common/users/g8fuentes.nix
    ../../common/optional/stylix.nix

  ];

  console.keyMap = "us";
  services.xserver.xkb.layout = "us";

  stylix.image = theme.wallpaper "avell";
  networking.hostName = "avell";

}
