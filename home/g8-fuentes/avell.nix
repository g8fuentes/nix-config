{ theme, ... }:
{

  imports = [
    ../common/optional/desktop/kde.nix

    ../common/optional/cli
    ../common/optional/neovim
    ../common/optional/programs
    ../common/optional/services
    ../common/optional/dev

  ];

  stylix.image = theme.wallpaper "avell";
}
