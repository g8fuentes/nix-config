{ config, pkgs, lib, ... }:

{
  imports = [
    ../../common/users/g8-fuentes.nix

    ../../common/optional/services/dev
  ];
  networking.hostName = "desktop";

  wsl = {
    enable = true;
    wslConf.network.hostname = config.networking.hostName;
    useWindowsDriver = true;
    interop.register = true;

    defaultUser = "g8-fuentes";
    startMenuLaunchers = true;

    docker-desktop.enable = true;
  };

  networking.wireless.enable = lib.mkDefault false;
  systemd.services.wpa_supplicant.enable = false;

  environment.systemPackages = with pkgs; [
    wget
  ];

  programs.nix-ld.enable = true;
}
