{ theme, ... }:
{

  imports = [
    ../common/optional/desktop/hyprland.nix

    ../common/optional/browsers/qutebrowser.nix
    ../common/optional/browsers/firefox.nix
    ../common/optional/browsers/chromium.nix
    ../common/optional/terminals/kitty.nix
    ../common/optional/cli
    ../common/optional/neovim
    ../common/optional/programs
    ../common/optional/services
    ../common/optional/dev

  ];

  stylix.image = theme.wallpaper "avell";

  # teclado ABNT2 (pt-br) no hyprland; ele nao le services.xserver.xkb do host
  wayland.windowManager.hyprland.settings.config.input = {
    kb_layout = "br";
    kb_variant = "abnt2";
  };
}
