{ theme, ... }:
{

  imports = [
    ../common/optional/neovim
    ../common/optional/dev
    ../common/optional/cli
    ../common/optional/programs/vscode.nix
    ../common/optional/terminals/kitty.nix

  ];

  stylix.image = theme.wallpaper "m1";
}
