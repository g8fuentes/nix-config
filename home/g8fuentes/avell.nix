{ theme, ... }:
{

  imports = [
    ../common/optional/desktop/gnome.nix
    ../common/optional/desktop/hyprland.nix

    ../common/optional/cli
    ../common/optional/neovim
    ../common/optional/programs
    ../common/optional/services
    ../common/optional/dev

  ];

  stylix.image = theme.wallpaper "avell";
}
