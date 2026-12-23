{ pkgs, ... }:
let
<<<<<<< Updated upstream
  # wallpaper em vídeo: extensão "Gnome Live Wallpaper" (gnome-wallpaper-engine),
  # que roda o mpv atrás das janelas. Ela lê o vídeo de
  # ~/.local/share/gnome-wallpaper-engine/backgrounds/<nome> e usa
  # <nome-sem-ext>-thumb.jpg como fundo estático (pausa/fullscreen).
  wallpaperName = "wallpaper";
  wallpaperVideo = ../../../../wallpapers + "/${wallpaperName}.mp4";
  wallpaperThumb =
    pkgs.runCommand "${wallpaperName}-thumb.jpg" { nativeBuildInputs = [ pkgs.ffmpeg ]; }
      ''
        ffmpeg -loglevel error -ss 1 -i ${wallpaperVideo} -frames:v 1 -q:v 2 -f image2 $out
      '';
  backgroundsDir = "gnome-wallpaper-engine/backgrounds";
=======
  # Hanabi nao esta no nixpkgs (e nao tem branch pro GNOME 51), entao uso essa
  wallpaperExt = pkgs.gnomeExtensions.gnome-wallpaper-engine;
  videoName = "wallpaper.mp4";
>>>>>>> Stashed changes
in
{
  imports = [
    ../browsers/vivaldi.nix
    ../cli
    ../programs
    ../services
    ../terminals/kitty.nix
    ../neovim
  ];

<<<<<<< Updated upstream
  # a extensão procura o mpv no PATH da sessão
  home.packages = [ pkgs.mpv ];

  xdg.dataFile = {
    "${backgroundsDir}/${wallpaperName}.mp4".source = wallpaperVideo;
    "${backgroundsDir}/${wallpaperName}-thumb.jpg".source = wallpaperThumb;
  };

  # passa a gerenciar org/gnome/shell/enabled-extensions: as demais extensões
  # habilitadas também precisam estar listadas aqui
  programs.gnome-shell = {
    enable = true;
    extensions = map (package: { inherit package; }) (
      with pkgs.gnomeExtensions;
      [
        gnome-wallpaper-engine
        user-themes
        appindicator
        caffeine
        color-picker
      ]
    );
  };

  dconf.settings."org/gnome/shell/extensions/gnome-wallpaper-engine" = {
    current-wallpaper = "${wallpaperName}.mp4";
    autostart = true;
  };
=======
  dconf.settings = {
    "org/gnome/shell".enabled-extensions = [
      "user-theme@gnome-shell-extensions.gcampax.github.com"
      "appindicatorsupport@rgcjonas.gmail.com"
      "caffeine@patapon.info"
      "color-picker@tuberry"
      wallpaperExt.extensionUuid
    ];
    "org/gnome/shell/extensions/gnome-wallpaper-engine" = {
      # a extensao espera so o NOME do arquivo, resolvido em
      # ~/.local/share/gnome-wallpaper-engine/backgrounds/
      current-wallpaper = videoName;
      autostart = true;
    };
  };

  home.file.".local/share/gnome-wallpaper-engine/backgrounds/${videoName}".source =
    ../../../../wallpapers/wallpaper.mp4;

  home.packages = [ wallpaperExt pkgs.mpv ] ++ (with pkgs.gst_all_1; [
    # backend GStreamer usado pela extensao (wallpaper em video)
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
    gst-plugins-rs
  ]);
>>>>>>> Stashed changes
}
