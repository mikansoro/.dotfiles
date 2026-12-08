{ config, lib, self, ... }:

# System-level Rex server, as an alternative to the home-manager personal
# server (services.rex in home.nix). Off by default.
# https://www.superlogical.com/rex/docs/linux/server-modes

let
  cfg = config.mikansoro.rex;
in
{
  imports = [ self.inputs.rex.nixosModules.default ];

  options.mikansoro.rex = {
    enable = lib.mkEnableOption "the system Rex server";

    mode = lib.mkOption {
      type = lib.types.enum [ "login" "shared" ];
      default = "login";
      description = ''
        login: root process that runs a server per account, as that account.
        Its local socket is root-only, so reach it remotely (e.g. Tailscale).
        shared: one server as the `rex` account; `rex` group members connect
        over its socket (works over ssh://), and programs run as `rex`.
      '';
    };

    loginPrincipals = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "tailscale:michael@example.com" ];
      description = "Principals allowed to use the michael account in login mode.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (lib.mkIf (cfg.mode == "shared") {
      services.rex.enable = true;
      users.users.michael.extraGroups = [ "rex" ];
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
      # Account servers started by the login server need lingering.
      users.users.michael.linger = true;
    })
  ]);
}
