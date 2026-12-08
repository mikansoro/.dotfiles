{ config, lib, self, ... }:

# Rex server for michael. Off by default.
# https://www.superlogical.com/rex/docs/linux/server-modes

let
  cfg = config.mikansoro.rex;
in
{
  imports = [ self.inputs.rex.nixosModules.default ];

  options.mikansoro.rex = {
    enable = lib.mkEnableOption "a Rex server";

    mode = lib.mkOption {
      type = lib.types.enum [ "personal" "login" ];
      default = "personal";
      description = ''
        personal: a server as michael's systemd user service, reached over
        ssh:// as michael.
        login: root process that runs a server per account, as that account.
        Its local socket is root-only, so reach it remotely (e.g. Tailscale).
      '';
    };

    loginPrincipals = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "tailscale:michael@example.com" ];
      description = "Principals allowed to use the michael account in login mode.";
    };

    rune.enable = lib.mkEnableOption "rex-rune, with its cachix cache";

    iosApp.enable = lib.mkEnableOption "the hmac-sha2-256 sshd MAC the Rex iOS app needs";
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      # Keep the server running while logged out. Login mode needs this too,
      # for the account servers it starts.
      users.users.michael.linger = true;
    }
    (lib.mkIf (cfg.mode == "personal") {
      home-manager.users.michael.mikansoro.rex = {
        enable = true;
        server.enable = true;
      };
    })
    (lib.mkIf (cfg.mode == "login") {
      assertions = [{
        assertion = cfg.loginPrincipals != [ ];
        message = "mikansoro.rex.loginPrincipals must be set in login mode.";
      }];
      services.rex.loginServer = {
        enable = true;
        accounts.michael.principals = cfg.loginPrincipals;
      };
    })
    (lib.mkIf cfg.rune.enable {
      home-manager.users.michael.mikansoro.rex = {
        enable = true;
        rune.enable = true;
      };
      nix.settings = {
        extra-substituters = [ "https://rex-rune.cachix.org" ];
        extra-trusted-public-keys = [ "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E=" ];
      };
    })
    (lib.mkIf cfg.iosApp.enable {
      # NixOS defaults plus hmac-sha2-256.
      services.openssh.settings.Macs = [
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
        "umac-128-etm@openssh.com"
        "hmac-sha2-256"
      ];
    })
  ]);
}
