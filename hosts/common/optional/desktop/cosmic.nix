{ pkgs, ... }:

{
  services = {
    desktopManager.cosmic.enable = true;
    # O cosmic-greeter e um greeter do greetd: enquanto ele estiver aqui nao
    # se importa login/greet (aquele chama tuigreet com --cmd start-hyprland).
    displayManager.cosmic-greeter.enable = true;
  };

  # xdg.portal (cosmic + gtk), dconf, polkit, upower, power-profiles-daemon,
  # networkmanager e gnome-keyring ja vem do modulo do COSMIC.

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    cosmic-ext-tweaks # cor de destaque e temas custom
    cosmic-ext-ctl # le/escreve as chaves do cosmic-config na CLI
    cosmic-ext-applet-minimon
    wl-clipboard
  ];

  environment.cosmic.excludePackages = [ ];
}
