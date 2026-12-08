{ config, lib, pkgs, self, ... }:

{
  imports = [
    self.inputs.rex.homeManagerModules.default
  ];

  mikansoro = {
    machineUsage = "work";
    common.enable = true;
    shell.enable = true;
    git.enable = true;
    claude.enable = true;
    pi-coding-agent.enable = true;
  };

  # Personal Rex server as a systemd user service; reach it with
  # `rex -S ssh://michael@<host>`.
  services.rex.enable = true;
  # Lets programs.rex add the xterm-rex SSH fallback to ~/.ssh/config.
  programs.ssh.enable = true;

  programs.home-manager.enable = true;

  xdg.enable = true;

  home.stateVersion = "26.11";
}
