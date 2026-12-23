{ pkgs, ... }:
let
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
}
