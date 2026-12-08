{ config, lib, pkgs, modulesPath, ... }:

# Description:
# Headless EC2 dev box. Runs a personal Rex server for michael (see home.nix).

{
  imports = [
    "${modulesPath}/virtualisation/amazon-image.nix"
  ];

  mikansoro.machineUsage = "work";
  networking.hostName = "michaelr-z-c2";

  # amazon-image handles networking and disks; drop desktop bits from shared modules.
  networking.networkmanager.enable = lib.mkForce false;
  programs.nm-applet.enable = lib.mkForce false;
  programs._1password-gui.enable = lib.mkForce false;
  services.pipewire.enable = lib.mkForce false;
  services.blueman.enable = lib.mkForce false;
  hardware.bluetooth.enable = lib.mkForce false;
  i18n.inputMethod.enable = lib.mkForce false;
  services.pcscd.enable = lib.mkForce false;

  services.openssh = {
    enable = true;
    settings = {
      KbdInteractiveAuthentication = false;
      PasswordAuthentication = false;
    };
  };

  # Keep michael's user services (the Rex server) running while logged out.
  users.users.michael.linger = true;

  system.stateVersion = "26.11";
}
