{ pkgs, ... }: {
  imports = [
    ../browsers/firefox.nix
    ../browsers/chromium.nix
    ../cli
    ../programs
    ../services
    ../terminals/ghostty.nix
    ../neovim
  ];

  # backend GStreamer do GTK4, usado pela extensao Hanabi (wallpaper em video)
  home.packages = with pkgs.gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
    gst-plugins-rs
  ];
}
