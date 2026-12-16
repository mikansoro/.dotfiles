{ config, pkgs, lib, ... }:

{
  config = lib.mkIf config.mikansoro.shell.enable {
    home.packages = with pkgs; [
      dig
      fd
      gnused
      htop
      jq
      ripgrep
      tmux
      tree
      yq-go
    ] ++ lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
      whois
    ];

    # shell history in sqlite
    programs.atuin = {
      enable = true;
      package = pkgs.unstable.atuin;
      enableZshIntegration = true;
      daemon.enable = true;
      flags = [ "--disable-up-arrow" ];
      settings = {
        update_check = false;
        auto_sync = true;
        sync_address = "https://atuin.int.mikansystems.com";
        sync_frequency = "5m";
        secrets_filter = true;
        threads = {
          enabled = true;
          capture = true;
          #resume = {
          #  # https://docs.atuin.sh/main/ai/threads/#settings
          #  claude = "claude --resume {id}";
          #};
        };
      };
    };

    # shell tools
    programs.bat.enable = true;
    programs.btop.enable = true;
    programs.tmux = {
      enable = true;
      keyMode = "vi";
      mouse = true;
      shell = "${pkgs.zsh}/bin/zsh";
    };

    programs.vim.enable = true;
    programs.bash.enable = true;

    programs.fzf = {
      enable = false;
      enableZshIntegration = true;
    };

    # direnv
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };

    # starship
    xdg.configFile."starship.toml".text = (builtins.readFile ./starship.toml);
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };
  };
}
