{
  lib,
  pkgs,
  config,
  ...
}:
let
  term = "kitty";

  # vídeos (mp4/webm/mkv/mov) de nix-config/wallpapers, copiados pro nix store
  wallpaperDir = builtins.path {
    name = "video-wallpapers";
    path = ../../../../wallpapers;
    filter =
      path: type:
      type == "regular" && builtins.match ".*\\.(mp4|webm|mkv|mov)" (lib.toLower (baseNameOf path)) != null;
  };

  # hypr-wallpaper start|next|prev|random|pick
  # troca o vídeo em tempo real via socket IPC do mpv; se o mpvpaper não
  # estiver rodando (ou o socket não responder), reinicia ele com o vídeo novo
  hyprWallpaper = pkgs.writeShellApplication {
    name = "hypr-wallpaper";
    runtimeInputs = with pkgs; [
      mpvpaper
      socat
      jq
      findutils
      coreutils
      procps
      util-linux
      libnotify
    ];
    text = ''
      dir="''${WALLPAPER_DIR:-${wallpaperDir}}"
      state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/hypr-wallpaper"
      state="$state_dir/current"
      sock="''${XDG_RUNTIME_DIR:-/tmp}/mpvpaper.sock"
      mpv_opts="no-audio-display --loop-file --panscan=1.0 --input-ipc-server=$sock"
      cmd="''${1:-next}"

      mkdir -p "$state_dir"
      mapfile -t files < <(find -L "$dir" -maxdepth 1 -type f \
        \( -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' \) | sort)
      n=''${#files[@]}
      if [ "$n" -eq 0 ]; then
        notify-send -a wallpaper "Nenhum vídeo em $dir" || true
        exit 1
      fi

      current=""
      [ -f "$state" ] && current="$(cat "$state")"
      idx=-1
      for i in "''${!files[@]}"; do
        if [ "''${files[$i]}" = "$current" ]; then idx=$i; break; fi
      done

      case "$cmd" in
        start)
          if [ "$idx" -ge 0 ]; then target="$current"; else target="''${files[0]}"; fi
          ;;
        next) target="''${files[$(( (idx + 1) % n ))]}" ;;
        prev)
          [ "$idx" -lt 0 ] && idx=0
          target="''${files[$(( (idx - 1 + n) % n ))]}"
          ;;
        random) target="''${files[$(( RANDOM % n ))]}" ;;
        pick)
          choice="$(for f in "''${files[@]}"; do basename "$f"; done \
            | rofi -dmenu -i -p wallpaper)" || exit 0
          [ -n "$choice" ] || exit 0
          target="$dir/$choice"
          ;;
        *)
          echo "uso: hypr-wallpaper start|next|prev|random|pick" >&2
          exit 2
          ;;
      esac

      printf '%s\n' "$target" > "$state"

      if [ "$cmd" = start ]; then
        pkill -f "/bin/mpvpaper " || true
        exec mpvpaper -o "$mpv_opts" '*' "$target"
      fi

      if [ -S "$sock" ] && pgrep -f "/bin/mpvpaper " >/dev/null \
        && jq -nc --arg f "$target" '{command: ["loadfile", $f, "replace"]}' \
          | socat - "UNIX-CONNECT:$sock" >/dev/null 2>&1; then
        :
      else
        pkill -f "/bin/mpvpaper " || true
        setsid -f mpvpaper -o "$mpv_opts" '*' "$target" >/dev/null 2>&1
      fi

      notify-send -a wallpaper -t 1500 "Wallpaper" "$(basename "$target")" || true
    '';
  };
in
{
  imports = [
    ./common/wayland.nix
  ];
  home.packages = [
    pkgs.mpvpaper
    hyprWallpaper
  ];
  services.gnome-keyring.enable = true;
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "hyprlang";
    systemd.enable = true;
    systemd.variables = [ "--all" ];
    settings = {
      monitor = ",preferred,auto,1";
      general = {
        gaps_in = 8;
        gaps_out = 16;
        border_size = 2;
        "col.active_border" = lib.mkForce "rgba(${config.lib.stylix.colors.base09}ff)";
        "col.inactive_border" = lib.mkForce "rgba(${config.lib.stylix.colors.base0D}ff)";
        resize_on_border = false;
        allow_tearing = false;
        layout = "dwindle";
      };
      decoration = {
        rounding = 8;
        active_opacity = 1.0;
        inactive_opacity = 1.0;
        blur = {
          enabled = true;
          size = 2;
          passes = 3;
          vibrancy = 0.1696;
        };
      };
      animations = {
        enabled = true;
        bezier = "myBezier, 0.05, 0.9, 0.1, 1.05";
        animation = [
          "windowsOut, 1, 7, default, popin 80%"
          "windows, 1, 7, myBezier"
          "border, 1, 10, default"
          "borderangle, 1, 8, default"
          "fade, 1, 7, default"
          "workspaces, 1, 6, default"
        ];
      };
      dwindle = {
        preserve_split = true;
      };
      input = {
        follow_mouse = 1;
        sensitivity = 0;
        touchpad = {
          natural_scroll = false;
        };
      };
      # sem wallpaper de video: fundo solido base00 (stylix), sem a logo do hyprland
      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
      };

      cursor = {
        no_hardware_cursors = true;
        enable_hyprcursor = false;
        hide_on_touch = true;
      };

    };

    extraConfig = ''
      $mainMod = SUPER
      $term = ${term}

      exec-once = ${lib.getExe hyprWallpaper} start

      windowrule = match:class ^(kitty)$, suppress_event maximize
      windowrule = match:class ^(kitty)$, opacity 0.85 0.85

      # waybar translúcida: blur só onde a barra tem fundo (namespace = bar "name")
      layerrule = match:namespace ^(waybar|top)$, blur true
      layerrule = match:namespace ^(waybar|top)$, ignore_alpha 0.5

      bind = $mainMod, Return, exec, $term
      bind = $mainMod, Escape, exit,
      bind = $mainMod, Space, exec, rofi -modes "drun" -show-icons -show drun
      bind = $mainMod, Q, killactive,
      bind = $mainMod, S, layoutmsg, togglesplit # dwindle
      bind = $mainMod, F, togglefloating,
      bind = $mainMod, M, fullscreen, 0

      bind = $mainMod, left, movefocus, l
      bind = $mainMod, right, movefocus, r
      bind = $mainMod, up, movefocus, u
      bind = $mainMod, down, movefocus, d

      bind = $mainMod, 1, workspace, 1
      bind = $mainMod, 2, workspace, 2
      bind = $mainMod, 3, workspace, 3
      bind = $mainMod, 4, workspace, 4
      bind = $mainMod, 5, workspace, 5
      bind = $mainMod, 6, workspace, 6
      bind = $mainMod, 7, workspace, 7
      bind = $mainMod, 8, workspace, 8
      bind = $mainMod, 9, workspace, 9
      bind = $mainMod, 0, workspace, 10
      bind = $mainMod SHIFT, 1, movetoworkspace, 1
      bind = $mainMod SHIFT, 2, movetoworkspace, 2
      bind = $mainMod SHIFT, 3, movetoworkspace, 3
      bind = $mainMod SHIFT, 4, movetoworkspace, 4
      bind = $mainMod SHIFT, 5, movetoworkspace, 5
      bind = $mainMod SHIFT, 6, movetoworkspace, 6
      bind = $mainMod SHIFT, 7, movetoworkspace, 7
      bind = $mainMod SHIFT, 8, movetoworkspace, 8
      bind = $mainMod SHIFT, 9, movetoworkspace, 9
      bind = $mainMod SHIFT, 0, movetoworkspace, 10

      bind = $mainMod, mouse_down, workspace, e+1
      bind = $mainMod, mouse_up, workspace, e-1

      bindm = $mainMod, mouse:272, movewindow
      bindm = $mainMod, mouse:273, resizewindow

      bind=CTRL_SHIFT,R,submap,resize
      submap=resize

      binde=,right,resizeactive,10 0
      binde=,left,resizeactive,-10 0
      binde=,up,resizeactive,0 -10
      binde=,down,resizeactive,0 10

      bind=,escape,submap,reset 

      submap=reset

      bind = ,XF86MonBrightnessUp, exec, xbacklight -inc 10
      bind = ,XF86MonBrightnessDown, exec, xbacklight -dec 10
              
      bind = ,XF86AudioRaiseVolume, exec, pactl set-sink-volume @DEFAULT_SINK@ +5%
      bind = ,XF86AudioLowerVolume, exec, pactl set-sink-volume @DEFAULT_SINK@ -5%
      bind = ,XF86AudioMute, exec, pactl set-sink-mute @DEFAULT_SINK@ toggle
      bind = ,XF86AudioMicMute, exec, pactl set-source-mute @DEFAULT_SOURCE@ toggle
              
      bind = ,XF86AudioPrev, exec, playerctl previous
      bind = ,XF86AudioPlay, exec, playerctl play-pause
      bind = ,XF86AudioNext, exec, playerctl next


      bind = ,Print, exec, grim -g "$(slurp)" - | wl-copy 
      bind = SUPER SHIFT, S, exec, grim -g "$(slurp)" - | wl-copy 

      bind = $mainMod, F1, exec, rofi -show calc -modi calc -no-show-match -no-sort
      bind = $mainMod, F2, exec, rofi -modi emoji -show emoji
      bind = $mainMod, F8, exec, rofi-systemd
      bind = $mainMod, F9, exec, rofi-pulse-select sink
      bind = $mainMod, F10, exec, rofi-bluetooth
      bind = $mainMod, F11, exec, rofi-rbw --clipboarder wl-copy --keybindings 'Ctrl+1:copy:username,Ctrl+2:copy:password,Ctrl+3:copy:totp,Ctrl+4:copy:notes,Ctrl+5:sync'
      bind = $mainMod, F12, exec, rofi -show p -modi p:rofi-power-menu -lines 6

      bind = $mainMod SHIFT, p, exec, ${pkgs.hyprpicker}/bin/hyprpicker -a
      bind = $mainMod SHIFT, b, exec, qutebrowser
      bind = $mainMod CTRL, b, exec, chromium
      bind = $mainMod SHIFT, m, exec, ${term} -e ncspot
      bind = $mainMod SHIFT, e, exec, ${term} -e nvim
      bind = $mainMod SHIFT, f, exec, ${term} -e yazi

      bind = ALT, Space, exec, hyprctl switchxkblayout all next

      # wallpapers em vídeo (nix-config/wallpapers)
      bind = $mainMod CTRL, right, exec, ${lib.getExe hyprWallpaper} next
      bind = $mainMod CTRL, left, exec, ${lib.getExe hyprWallpaper} prev
      bind = $mainMod CTRL, r, exec, ${lib.getExe hyprWallpaper} random
      bind = $mainMod, W, exec, ${lib.getExe hyprWallpaper} pick

    '';
  };
}
