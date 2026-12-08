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
    emacs.enable = true;
    firefox.enable = true;
    claude.enable = true;
    pi-coding-agent.enable = true;
  };

  # Rex client (CLI, terminfo); no persistent server.
  programs.rex.enable = true;
  # ~/.ssh/config comes from nix-private as home.file, not programs.ssh.
  programs.rex.sshGuard = false;

  programs.home-manager.enable = true;

  xdg = {
    enable = true;
  };

  home = {
    stateVersion = "25.11";
  };
}
