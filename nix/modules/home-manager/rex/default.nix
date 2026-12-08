{ config, lib, pkgs, self, ... }:

# Rex client, plus an optional personal server as a systemd user service.
# On NixOS, set mikansoro.rex in the system config instead; it turns these on.

let
  cfg = config.mikansoro.rex;
in
{
  imports = [ self.inputs.rex.homeManagerModules.default ];

  config = lib.mkIf cfg.enable {
    programs.rex.enable = true;
    # ~/.ssh/config isn't managed by programs.ssh on these hosts; add the
    # guard with `rex terminfo setup` instead.
    programs.rex.sshGuard = lib.mkDefault false;

    # Reach it with `rex -S ssh://<user>@<host>`.
    services.rex.enable = cfg.server.enable;

    home.packages = lib.optional cfg.rune.enable
      self.inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
