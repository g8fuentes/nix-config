{ pkgs, ... }: {
  boot.loader = {
    grub = {
      enable = true;
      useOSProber = true;
      efiSupport = true;
      device = "nodev";
      theme = pkgs.nixos-grub2-theme;
    };
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };
  environment.systemPackages = with pkgs; [
    ntfs3g
  ];

}
