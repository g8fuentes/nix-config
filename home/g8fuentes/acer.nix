{ ... }:
{

  imports = [
    ../common/optional/desktop/cosmic.nix

    ../common/optional/browsers/qutebrowser.nix
    ../common/optional/browsers/firefox.nix
    ../common/optional/terminals/kitty.nix
    ../common/optional/cli
    ../common/optional/neovim
    ../common/optional/programs
    ../common/optional/services
    ../common/optional/dev

  ];

  # layout do teclado vem do host (services.xserver.xkb), o cosmic-comp le dali
}
