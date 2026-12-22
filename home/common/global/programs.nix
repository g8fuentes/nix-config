{
  pkgs,
  config,
  lib,
  options,
  ...
}:
let
  gitSettings = {
    http.postBuffer = "524288000";
    pull.rebase = false;
    push.autoSetupRemote = true;
    init.defaultBranch = "main";
    user = {
      name = "Guilherme Fuentes";
      email = "guifuentes8@gmail.com";
    };
    alias = {
      a = "add .";
      ch = "checkout";
      new = "checkout -b";
      cm = "commit -m";
      ps = "push";
      pl = "pull";
      fe = "fetch";
      st = "status";
      rs = "reset HEAD~1 --hard";
    };
  };
in
{

  home.packages = [
    pkgs.age
  ];

  programs = {

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      settings.git_protocol = "https";
      extensions = [ pkgs.gh-eco ];
    };

    gh-dash.enable = true;

    fastfetch = {
      enable = true;
      # Linux: config padrão (detecção automática da distro, logo pequeno).
      # macOS: versão alternativa com logo da Apple e só módulos que
      # funcionam no Darwin (sem WM/DE/init system, com chip/bateria/display).
      settings =
        if pkgs.stdenv.hostPlatform.isDarwin then
          {
            logo = {
              source = "macos_small";
              padding.top = 1;
            };
            display.separator = "  ";
            modules = [
              "title"
              "separator"
              "os"
              "host"
              "kernel"
              "uptime"
              "packages"
              "shell"
              "terminal"
              "display"
              "cpu"
              "gpu"
              "memory"
              "disk"
              "battery"
              "localip"
              "break"
              "colors"
            ];
          }
        else
          {
            # Sem `modules` explícito o fastfetch pode mostrar só o logo,
            # por isso a lista de módulos é definida aqui.
            logo = {
              source = "nixos";
              padding.top = 1;
            };
            display.separator = "  ";
            modules = [
              "title"
              "separator"
              "os"
              "host"
              "kernel"
              "uptime"
              "packages"
              "shell"
              "display"
              "wm"
              "terminal"
              "cpu"
              "gpu"
              "memory"
              "swap"
              "disk"
              "battery"
              "localip"
              "break"
              "colors"
            ];
          };
    };

    git = {
      enable = true;
      lfs.enable = true;
    }
    // (
      if options.programs.git ? settings then
        { settings = gitSettings; }
      else
        {
          userName = gitSettings.user.name;
          userEmail = gitSettings.user.email;
          aliases = gitSettings.alias;
          extraConfig = removeAttrs gitSettings [
            "user"
            "alias"
          ];
          delta.enable = true;
        }
    );
    gpg.enable = true;

    home-manager.enable = true;

    starship = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      ${if options.programs.zsh ? initContent then "initContent" else "initExtra"} = ''
        unset -v SSH_ASKPASS
      ''
      + lib.optionalString (options ? sops) ''
        export GITHUB_TOKEN=$(cat ${config.sops.secrets.github-token.path})
      ''
      + ''
        if [[ -o interactive ]] && command -v fastfetch >/dev/null 2>&1; then
          fastfetch
        fi
      '';
      shellAliases = {
        cjpg = "mogrify -format jpg *.png && rm *.png";
        pick = "hyprpicker -a";
        clock = "clock-rs";
        matrix = "cmatrix -b -f -C red";
        climabauru = "girouette -q -c '1h' -L 'pt_BR' -l 'Bauru' -u metric";
        climasp = "girouette -q -c '1h' -L 'pt_BR' -l 'São Paulo' -u metric";
        torrent = "rtorrent";
        feed = "tuifeed";
        mail = "aerc";
        mixer = "pulsemixer";

        rotate = "echo 0 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate1 = "echo 1 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate2 = "echo 2 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate3 = "echo 3 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate4 = "echo 4 | sudo tee /sys/class/graphics/fbcon/rotate_all";

        testnet = "speedtest-rs";
        music = "ncspot";

        up = "${
          if pkgs.stdenv.hostPlatform.isDarwin then "nh darwin switch" else "nh os switch"
        } && nh home switch";
      };
    };
  }
  // lib.optionalAttrs (options.programs ? delta) {
    delta = {
      enable = true;
      enableGitIntegration = true;
    };
  }
  // lib.optionalAttrs (options.programs ? nh) {
    nh = {
      enable = true;
      clean.enable = true;
      flake = "${config.home.homeDirectory}/nix-config";
    };
  };

  home.sessionVariables = lib.mkIf (!(options.programs ? nh)) {
    FLAKE = "${config.home.homeDirectory}/nix-config";
  };

}
