{ config, lib, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
  c = config.lib.stylix.colors;

  # mesma linguagem visual da waybar/dunst: fundo base00 a 78%,
  # borda base0D a 60%, destaque ciano base0C
  bg = mkLiteral "#${c.base00}c7";
  border = mkLiteral "#${c.base0D}99";
  accent = mkLiteral "#${c.base0C}";
  selected = mkLiteral "#${c.base02}99";
  fg = mkLiteral "#${c.base05}";
  muted = mkLiteral "#${c.base03}";
  transparent = mkLiteral "transparent";
in
{
  "*" = {
    background-color = lib.mkForce transparent;
    text-color = lib.mkForce fg;
    border-radius = mkLiteral "0px";
  };

  "configuration" = {
    modi = "drun,run,window";
    show-icons = true;
    drun-display-format = "{name}";
    drun-match-fields = "name,generic,exec,categories,keywords";
    location = 0;
    disable-history = false;
    hide-scrollbar = true;
    sidebar-mode = false;
  };

  "window" = {
    width = mkLiteral "520px";
    padding = mkLiteral "10px";
    border = mkLiteral "2px";
    border-radius = mkLiteral "12px";
    border-color = lib.mkForce border;
    background-color = lib.mkForce bg;
  };

  "mainbox" = {
    children = map mkLiteral [
      "inputbar"
      "message"
      "listview"
    ];
    spacing = mkLiteral "8px";
  };

  # ---- busca: só um "›" e o texto ---------------------------------------
  "inputbar" = {
    children = map mkLiteral [
      "textbox-prompt-colon"
      "entry"
    ];
    padding = mkLiteral "4px 6px";
    spacing = mkLiteral "8px";
  };

  "textbox-prompt-colon" = {
    expand = false;
    str = "›";
    text-color = lib.mkForce accent;
  };

  "entry" = {
    placeholder = "";
    cursor = mkLiteral "text";
  };

  # ---- lista enxuta -----------------------------------------------------
  "listview" = {
    columns = 1;
    lines = 8;
    fixed-height = false;
    dynamic = true;
    cycle = true;
    spacing = mkLiteral "2px";
    scrollbar = false;
  };

  "element" = {
    padding = mkLiteral "5px 8px";
    spacing = mkLiteral "10px";
    border-radius = mkLiteral "8px";
    cursor = mkLiteral "pointer";
  };

  # rofi pinta normal/alternate/active/urgent; deixa tudo transparente
  "element normal.normal, element alternate.normal, element normal.active, element alternate.active" =
    {
      background-color = lib.mkForce transparent;
      text-color = lib.mkForce fg;
    };

  "element selected.normal, element selected.active" = {
    background-color = lib.mkForce selected;
    text-color = lib.mkForce accent;
  };

  "element-icon" = {
    size = mkLiteral "18px";
    vertical-align = mkLiteral "0.5";
  };

  "element-text" = {
    text-color = mkLiteral "inherit";
    vertical-align = mkLiteral "0.5";
    highlight = mkLiteral "bold";
  };

  "message" = {
    padding = mkLiteral "4px 6px";
  };

  "textbox" = {
    text-color = lib.mkForce muted;
  };
}
