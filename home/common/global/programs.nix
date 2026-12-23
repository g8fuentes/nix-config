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
    claude-code = {
      enable = true;
    };
    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      settings.git_protocol = "https";
      extensions = [ pkgs.gh-eco ];
    };

    gh-dash.enable = true;

    fastfetch = {
      enable = true;
      # Linux: config padrão (logo NixOS_small: floco compacto, ~14x7).
      # macOS: versão alternativa com logo da Apple e só módulos que
      # funcionam no Darwin. Listas curtas para casar com a altura do logo.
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
              "uptime"
              "packages"
              "shell"
              "cpu"
              "memory"
            ];
          }
        else
          {
            # Sem `modules` explícito o fastfetch pode mostrar só o logo,
            # por isso a lista de módulos é definida aqui.
            logo = {
              # NixOS_small: ~metade do NixOS2 (14x7 vs 32x17)
              source = "NixOS_small";
              padding.top = 1;
            };
            display.separator = "  ";
            modules = [
              "title"
              "separator"
              "os"
              "kernel"
              "uptime"
              "packages"
              "wm"
              "cpu"
              "memory"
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
        export CLAUDE_CODE_OAUTH_TOKEN=$(cat ${config.sops.secrets.claude-token.path})
      ''
      + ''
        if [[ -o interactive ]] && command -v fastfetch >/dev/null 2>&1; then
          fastfetch
        fi
      '';
      shellAliases = {
        cjpg = "mogrify -format jpg *.png && rm *.png";
        pick = "hyprpicker -a";
        clock = "clock-rs --color cyan";
        matrix = "cmatrix -b -f -C red";
        mixer = "pulsemixer";

        rotate = "echo 0 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate1 = "echo 1 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate2 = "echo 2 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate3 = "echo 3 | sudo tee /sys/class/graphics/fbcon/rotate_all";
        rotate4 = "echo 4 | sudo tee /sys/class/graphics/fbcon/rotate_all";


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
