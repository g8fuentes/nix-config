{ pkgs, config, ... }:
{
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
    systemd.enable = true;
    settings = [
      {
        fixed-center = true;
        name = "top";
        layer = "top";
        position = "top";
        exclusive = true;
        # altura fixa: o dunst (dunst.nix) usa a mesma altura e posição
        # pra encaixar as notificações no espaço vazio à esquerda
        height = 34;
        # barra "flutuante": desgrudada das bordas da tela
        margin-top = 8;
        margin-bottom = 0;
        margin-left = 12;
        margin-right = 12;
        # esquerda vazia de propósito: é onde as notificações aparecem
        modules-left = [ ];
        modules-center = [ "hyprland/workspaces" ];
        modules-right = [
          "network"
          "pulseaudio"
          "backlight"
          "battery"
          "tray"
          "clock"
        ];
        "hyprland/workspaces" = {
          "all-outputs" = true;
          "active-only" = false;
          "on-scroll-up" = "hyprctl dispatch workspace e+1";
          "on-scroll-down" = "hyprctl dispatch workspace e-1";
          "on-click" = "activate";
          "format" = "{icon}";
          "format-icons" = {
            "1" = "<span font='16' rise='1000'>󰯬</span>";
            "2" = "<span font='16' rise='1000'>󰯯</span>";
            "3" = "<span font='16' rise='1000'>󰯲</span>";
            "4" = "<span font='16' rise='1000'>󰯵</span>";
            "5" = "<span font='16' rise='1000'>󰯸</span>";
            "6" = "<span font='16' rise='1000'>󰯻</span>";
            "7" = "<span font='16' rise='1000'>󰯾</span>";
            "8" = "<span font='16' rise='1000'>󰰁</span>";
            "9" = "<span font='16' rise='1000'>󰰄</span>";
            "urgent" = "";
            "default" = "";
          };
          "persistent-workspaces" = {
            "*" = 9;
          };
        };
        "tray" = {
          "icon-size" = 16;
          "spacing" = 10;
        };
        "clock" = {
          "timezone" = "America/Sao_Paulo";
          "format" = "{:%H:%M:%S}";
          interval = 1;
          tooltip = true;
          "tooltip-format" = "{:%d/%m/%Y}";
          "format-alt" = "{:%d-%m-%y}";
        };
        "backlight" = {
          "format" = "{icon} {percent}%";
          "format-icons" = [
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
          ];
        };
        "battery" = {
          "states" = {
            "good" = 100;
            "warning" = 30;
            "critical" = 15;
          };
          "format" = "{icon} {capacity}%";
          "format-charging" = " {capacity}%";
          "format-plugged" = " {capacity}%";
          "format-alt" = "{time} {icon}";
          "format-good" = "{icon} {capacity}%";
          "format-full" = "{icon} {capacity}%";
          "format-icons" = [
            " "
            " "
            " "
            " "
            " "
          ];
        };
        "network" = {
          "format-wifi" = "  {essid}";
          "format-ethernet" = "󱂇 Connected";
          "tooltip-format" = "{ifname} via {gwaddr}";
          "format-linked" = "{ifname} (No IP)";
          "format-disconnected" = "󰅛 Disconnected";
          "format-alt" = "{essid} - {signalStrength}%";
        };
        "pulseaudio" = {
          "scroll-step" = 1;
          "format" = "{icon} {volume}%";
          "format-bluetooth" = "󰋋 {volume}%";
          "format-bluetooth-muted" = "󰟎 {volume}%";
          "format-muted" = "󰖁 {volume}%";
          "format-source" = "";
          "format-source-muted" = "";
          "format-icons" = {
            "headphone" = "󰋋";
            "hands-free" = "";
            "headset" = "";
            "phone" = "";
            "portable" = "";
            "car" = "";
            "default" = [
              ""
              " "
              " "
            ];
          };
          "on-click" = "kitty -e pulsemixer";
        };
      }
    ];
    style = ''
      * {
          font-family: ${config.stylix.fonts.monospace.name};
          font-weight: bold;
          font-size: 12px;
      }

      /* a janela em si fica invisível; cada grupo de módulos vira um "widget" */
      window#waybar {
          background: transparent;
          color: #${config.lib.stylix.colors.base0C};
      }

      /* ilhas flutuantes (o blur do hyprland respeita o ignore_alpha do layerrule) */
      .modules-center,
      .modules-right {
          background: alpha(#${config.lib.stylix.colors.base00}, 0.78);
          border: 2px solid alpha(#${config.lib.stylix.colors.base0D}, 0.6);
          border-radius: 12px;
          padding: 0 6px;
      }

      #clock,
      #battery,
      #pulseaudio,
      #network,
      #backlight {
        padding: 4px 6px;
        margin: 4px 2px;
      }

      #workspaces {
          margin: 0 4px;
      }

      #workspaces button {
        color: #${config.lib.stylix.colors.base0D};
        background-color: transparent;
        padding: 0 4px;
        margin: 0 2px;
        border-radius: 8px;
      }

      #workspaces button.active {
        /* laranja do tokyo night (o esquema base16 não tem laranja) */
        color: #ff966c;
        background-color: transparent;
        font-weight: bold;
        box-shadow: none;
        text-shadow: none;
      }

      #workspaces button.focused {
        color: #${config.lib.stylix.colors.base00};
        background-color: transparent;
      }

      #workspaces button.urgent {
        color: #${config.lib.stylix.colors.base00};
        background: #${config.lib.stylix.colors.base08};
      }

      #workspaces button:hover {
        background-color: transparent;
        color: #${config.lib.stylix.colors.base05};
      }

      #backlight {
        color: #${config.lib.stylix.colors.base0C};
      }

      #network {
        color: #${config.lib.stylix.colors.base09};
      }

      #pulseaudio {
        color: #${config.lib.stylix.colors.base0D};
      }

      #battery {
        color: #${config.lib.stylix.colors.base0A};
      }

      #clock {
        color: #${config.lib.stylix.colors.base0C};
        margin-right: 4px;
      }
    '';
  };
}
