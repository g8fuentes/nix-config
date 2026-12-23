{
  pkgs,
  lib,
  config,
  ...
}:
let
  c = config.lib.stylix.colors.withHashtag;
  # mesmas cores da waybar (waybar.nix): fundo base00 a 78%,
  # borda base0D a 60% e texto ciano base0C (#RRGGBBAA)
  bg = "${c.base00}c7";
  border = "${c.base0D}99";
  fg = c.base0C;

  alert = pkgs.writeShellScript "alert.sh" ''
    ${pkgs.pipewire}/bin/pw-play --volume=0.4 ${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/message.oga
  '';
in
{
  services.dunst = {
    enable = true;
    package = pkgs.dunst;

    settings = {
      global = {
        # geometria: "pílula" no canto superior esquerdo, ocupando o espaço
        # vazio à esquerda da waybar (mesma margem e mesma altura da barra,
        # ver waybar.nix: margin-top 8, margin-left 12, height 34)
        origin = "top-left";
        # o dunst é posicionado abaixo da zona exclusiva da waybar (8 + 34 px);
        # o y negativo sobe a pílula de volta pra mesma linha da barra
        offset = "(12, -34)";
        width = "(220, 520)";
        height = "(34, 34)";
        # uma por vez e sempre a mais recente (sort = update); as anteriores
        # ficam na fila e reaparecem ao fechar a atual (clique direito)
        notification_limit = 1;
        indicate_hidden = false;
        corner_radius = 12;
        layer = "overlay";

        # borda igual à da waybar (2px, base0D translúcido)
        frame_width = 2;
        frame_color = lib.mkForce border;
        separator_height = 0;

        # espaçamento interno enxuto
        padding = 4;
        horizontal_padding = 10;
        text_icon_padding = 8;

        # ícone pequeno à esquerda
        icon_position = "left";
        min_icon_size = 16;
        max_icon_size = 18;
        icon_corner_radius = 4;

        # texto numa linha só, todo em ciano: título em negrito + corpo
        font = lib.mkForce "${config.stylix.fonts.monospace.name} Bold 9";
        markup = "full";
        format = "<b>%s</b>  %b";
        alignment = "left";
        vertical_alignment = "center";
        ellipsize = "end";
        word_wrap = false;
        ignore_newline = true;
        show_age_threshold = -1;
        stack_duplicates = true;
        hide_duplicate_count = false;
        show_indicators = false;
        sort = "update";

        # barra de progresso desligada: não cabe na altura da pílula
        progress_bar = false;

        # mouse: esquerdo abre ação, meio fecha todas, direito fecha
        mouse_left_click = "do_action, close_current";
        mouse_middle_click = "close_all";
        mouse_right_click = "close_current";

        history_length = 30;
      };

      urgency_low = {
        background = lib.mkForce bg;
        foreground = lib.mkForce fg;
        frame_color = lib.mkForce border;
        highlight = lib.mkForce fg;
        timeout = 0; # fica à mostra até chegar outra ou ser fechada
      };

      urgency_normal = {
        background = lib.mkForce bg;
        foreground = lib.mkForce fg;
        frame_color = lib.mkForce border;
        highlight = lib.mkForce fg;
        timeout = 0; # fica à mostra até chegar outra ou ser fechada
      };

      # crítico: mesmo visual, mas com borda vermelha pra se diferenciar
      urgency_critical = {
        background = lib.mkForce bg;
        foreground = lib.mkForce fg;
        frame_color = lib.mkForce c.base08;
        highlight = lib.mkForce c.base08;
        timeout = 0;
      };

      play_sound = {
        summary = "*";
        script = "${alert}";
      };
    };
  };

  home.packages = with pkgs; [ libnotify ];
}
