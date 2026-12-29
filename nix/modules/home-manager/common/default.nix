{ config, lib, pkgs, ... }:

{
  imports = [
    ./mpv.nix
  ];
  
  config = lib.mkIf config.mikansoro.common.enable {
    home = {
      packages = with pkgs; [
        _1password-cli
        argocd
        dive # docker image inspector
        ffmpeg
        gcrane # like skopeo, docker image copy tools
        gitu
        gnumake
        ipmitool
        jless
        (lib.hiPrio kubectl) # minikube ships a bin/kubectl shim
        kubectx
        k9s
        kubernetes-helm
        kustomize
        #minikube
        moreutils # extra utilities
        mosh
        nmap
        # TODO(mrowland): revert to stable after upgrade to 25.05
        # need https://github.com/NixOS/nixpkgs/pull/358620 for IME support in plasma
        unstable.obsidian
        p7zip
        pandoc
        pgcli
        #sqlite
        stern # k8s log tailing that doesn't suck
        #terraform
        tmux
        unzip
        yubikey-personalization
        yubikey-manager
        unstable.yt-dlp
        wt
        zip
      ] ++ lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
        # TODO(mrowland): revert to stable after upgrade to 25.05
        # need https://github.com/NixOS/nixpkgs/pull/358620 for IME support in plasma
        unstable.chromium
        spotify
        yubioath-flutter
      ] ++ lib.optionals (config.mikansoro.machineUsage == "work") [
        awscli2
        aws-iam-authenticator
        eks-node-viewer
        kind
        slack
      ] ++ lib.optionals (config.mikansoro.machineUsage == "personal") [
        unstable.darktable
        nextcloud-client
        remmina
        filebot
        forgejo-cli
        woodpecker-cli
        #unstable.opencode
        
        unstable.discord
        signal-desktop
        #vesktop
        #webcord
      ];
    };

    programs.zsh = {
      initContent = lib.mkOrder 550 ''
        eval "$(${pkgs.wt}/bin/wt shell-init)"
        '';
    };
  };
}
  
