{ lib, ... }:
{
  imports = [ ./nixvim.nix ];

  programs = {
    ripgrep.enable = true;
    tmux = {
      enable = true;
      # o tema base16 do stylix pinta painéis e status bar com base00;
      # volta para o fundo padrão do terminal (transparente)
      extraConfig = lib.mkAfter ''
        set-option -g window-style "bg=default"
        set-option -g window-active-style "bg=default"
        set-option -g status-style "fg=default,bg=default"
        set-window-option -g window-status-style "bg=default"
        set-window-option -g window-status-activity-style "bg=default"
      '';
    };
  };
}
