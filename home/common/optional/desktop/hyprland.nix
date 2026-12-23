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
      type == "regular"
      && builtins.match ".*\\.(mp4|webm|mkv|mov)" (lib.toLower (baseNameOf path)) != null;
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
    ../programs/xdg.nix
  ];
  home.packages = [
    pkgs.mpvpaper
    hyprWallpaper
  ];
  services.gnome-keyring.enable = true;
  # Hyprland >= 0.57 só lê ~/.config/hypr/hyprland.lua; o hyprland.conf (hyprlang)
  # é ignorado e ele gera um lua padrão no lugar (ou entra em "emergency mode"
  # se o lua tiver erro e nenhum bind for registrado).
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd.enable = true;
    systemd.variables = [ "--all" ];
    settings = {
      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      };
      # cada chave de settings vira hl.<chave>(...); opções vão em hl.config
      config = {
        general = {
          gaps_in = 4;
          gaps_out = 12;
          border_size = 3;
          "col.active_border" = lib.mkForce "rgba(${config.lib.stylix.colors.base0C}ff)";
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
            size = 3;
            passes = 2; # raio efetivo ≈ size·2^passes: 12 (antes 2·2³ = 16)
            vibrancy = 0.1696;
          };
        };
        animations.enabled = true;
        dwindle.preserve_split = true;
        input = {
          follow_mouse = 1;
          sensitivity = 0;
          touchpad.natural_scroll = false;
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
    };

    extraConfig = ''
      local mainMod = "SUPER"
      local term = "${term}"
      local wallpaper = "${lib.getExe hyprWallpaper}"

      local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

      hl.on("hyprland.start", function()
        hl.exec_cmd(wallpaper .. " start")
      end)

      ---- animações ----
      hl.curve("myBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
      hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
      hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
      hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
      hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
      hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
      hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })

      ---- regras ----
      hl.window_rule({
        name = "kitty",
        match = { class = "^(kitty)$" },
        suppress_event = "maximize",
        -- transparência do terminal feita pelo compositor (janela inteira,
        -- inclusive padding e programas que pintam o próprio fundo)
        opacity = "0.90 0.90",
      })

      -- waybar, dunst e rofi translúcidos: blur só onde há fundo (namespace = bar "name" / "notifications" / "rofi")
      hl.layer_rule({
        name = "waybar-blur",
        match = { namespace = "^(waybar|top|notifications|rofi)$" },
        blur = true,
        ignore_alpha = 0.5,
      })

      ---- binds ----
      hl.bind(mainMod .. " + Return", exec(term))
      hl.bind(mainMod .. " + Escape", hl.dsp.exit())
      hl.bind(mainMod .. " + Space",  exec('rofi -modes "drun" -show-icons -show drun'))
      hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
      hl.bind(mainMod .. " + S",      hl.dsp.layout("togglesplit")) -- dwindle
      hl.bind(mainMod .. " + F",      hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mainMod .. " + M",      hl.dsp.window.fullscreen({ mode = "fullscreen" }))

      hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
      hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

      for i = 1, 10 do
        local key = i % 10 -- workspace 10 = tecla 0
        hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
        hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
      end

      hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
      hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      -- submap de redimensionar
      hl.bind("CTRL + SHIFT + R", hl.dsp.submap("resize"))
      hl.define_submap("resize", function()
        hl.bind("right", hl.dsp.window.resize({ x = 10,  y = 0,   relative = true }), { repeating = true })
        hl.bind("left",  hl.dsp.window.resize({ x = -10, y = 0,   relative = true }), { repeating = true })
        hl.bind("up",    hl.dsp.window.resize({ x = 0,   y = -10, relative = true }), { repeating = true })
        hl.bind("down",  hl.dsp.window.resize({ x = 0,   y = 10,  relative = true }), { repeating = true })
        hl.bind("escape", hl.dsp.submap("reset"))
      end)

      hl.bind("XF86MonBrightnessUp",   exec("xbacklight -inc 10"))
      hl.bind("XF86MonBrightnessDown", exec("xbacklight -dec 10"))

      hl.bind("XF86AudioRaiseVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ +5%"))
      hl.bind("XF86AudioLowerVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ -5%"))
      hl.bind("XF86AudioMute",        exec("pactl set-sink-mute @DEFAULT_SINK@ toggle"))
      hl.bind("XF86AudioMicMute",     exec("pactl set-source-mute @DEFAULT_SOURCE@ toggle"))

      hl.bind("XF86AudioPrev", exec("playerctl previous"))
      hl.bind("XF86AudioPlay", exec("playerctl play-pause"))
      hl.bind("XF86AudioNext", exec("playerctl next"))

      hl.bind("Print",               exec('grim -g "$(slurp)" - | wl-copy'))
      hl.bind("SUPER + SHIFT + S",   exec('grim -g "$(slurp)" - | wl-copy'))

      hl.bind(mainMod .. " + F1",  exec("rofi -show calc -modi calc -no-show-match -no-sort"))
      hl.bind(mainMod .. " + F2",  exec("rofi -modi emoji -show emoji"))
      hl.bind(mainMod .. " + F8",  exec("rofi-systemd"))
      hl.bind(mainMod .. " + F9",  exec("rofi-pulse-select sink"))
      hl.bind(mainMod .. " + F10", exec("rofi-bluetooth"))
      hl.bind(mainMod .. " + F11", exec("rofi-rbw --clipboarder wl-copy --keybindings 'Ctrl+1:copy:username,Ctrl+2:copy:password,Ctrl+3:copy:totp,Ctrl+4:copy:notes,Ctrl+5:sync'"))
      hl.bind(mainMod .. " + F12", exec("rofi -show p -modi p:rofi-power-menu -lines 6"))

      hl.bind(mainMod .. " + SHIFT + P", exec("${pkgs.hyprpicker}/bin/hyprpicker -a"))
      hl.bind(mainMod .. " + SHIFT + B", exec("vivaldi"))
      hl.bind(mainMod .. " + SHIFT + E", exec(term .. " -e nvim"))
      hl.bind(mainMod .. " + SHIFT + F", exec(term .. " -e yazi"))

      hl.bind("ALT + Space", exec("hyprctl switchxkblayout all next"))

      -- wallpapers em vídeo (nix-config/wallpapers)
      hl.bind(mainMod .. " + CTRL + right", exec(wallpaper .. " next"))
      hl.bind(mainMod .. " + CTRL + left",  exec(wallpaper .. " prev"))
      hl.bind(mainMod .. " + CTRL + R",     exec(wallpaper .. " random"))
      hl.bind(mainMod .. " + W",            exec(wallpaper .. " pick"))
    '';
  };
}
