{ ... }:
{

  imports = [
    ../common/optional/desktop/hyprland.nix

    ../common/optional/browsers/qutebrowser.nix
    ../common/optional/browsers/firefox.nix
    ../common/optional/terminals/kitty.nix
    ../common/optional/cli
    ../common/optional/neovim
    ../common/optional/programs
    ../common/optional/services
    ../common/optional/dev

  ];

  wayland.windowManager.hyprland.settings.input = {
    kb_layout = "br";
    kb_variant = "abnt2";
  };

  # sem wallpaper: o fundo é a cor base00 do tema (hyprland misc.background_color)
}
