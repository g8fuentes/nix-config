{ theme, ... }:
{

  imports = [
    ../common/optional/desktop/gnome.nix
    # ../common/optional/desktop/cosmic.nix

    ../common/optional/browsers/vivaldi.nix
    ../common/optional/terminals/kitty.nix
    ../common/optional/cli
    ../common/optional/neovim
    ../common/optional/programs
    ../common/optional/services
    ../common/optional/dev

  ];

  stylix.image = theme.wallpaper "avell";

  # layout do teclado vem do host (services.xserver.xkb)
}
