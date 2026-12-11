{ pkgs, config, ... }:

{
  # COSMIC tem painel, launcher e notificacoes proprios, entao nao se importa
  # desktop/common (waybar/rofi/dunst sao dos WMs).
  imports = [
    ./common/mpv.nix
  ];

  programs.zathura.enable = true;

  home.packages = with pkgs; [
    cosmic-ext-calculator
    cosmic-ext-tweaks
  ];

  # cosmic-config guarda cada chave em um arquivo
  # ($XDG_CONFIG_HOME/cosmic/<id>/v<versao>/<chave>). Stylix nao tem target
  # cosmic: so o claro/escuro acompanha o polarity, a paleta e a do COSMIC.
  xdg.configFile = {
    "cosmic/com.system76.CosmicTheme.Mode/v1/is_dark".text =
      if config.stylix.polarity == "light" then "false" else "true";
    "cosmic/com.system76.CosmicTheme.Mode/v1/auto_switch".text = "false";
  };
}
