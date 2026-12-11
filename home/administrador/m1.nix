{ theme, ... }:
{

  imports = [
    ../common/optional/neovim
    ../common/optional/dev
    ../common/optional/cli
    ../common/optional/programs/vscode.nix
    ../common/optional/terminals/ghostty.nix
    ../common/optional/browsers/zen-browser.nix

  ];

  stylix.image = theme.wallpaper "m1";
}
