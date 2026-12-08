{ config, lib, pkgs, ... }:

# Description:
# Physical Workstation

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./scanner.nix
    ];

  mikansoro.machineUsage = "personal";

  # Use the systemd-boot EFI boot loader.
  #boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.enable = true;
  boot.initrd.luks.devices = {
    root = {
      device = "/dev/disk/by-uuid/606849d7-64ac-41a5-b3a3-1f2eb15fccb8"; # /dev/nvme0n1p2
    };
  };

  services.xrdp = {
    enable = true;
    openFirewall = true;
    defaultWindowManager = "startplasma-x11";
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.NetworkManager.wifi.scan" &&
          subject.isInGroup("networkmanager")) {
        return polkit.Result.YES;
      }
    });
  '';

  # i18n.inputMethod = {
  #   enable = true;
  #   type = "fcitx5";
  #   fcitx5 = {
  #     waylandFrontend = true;
  #     addons = with pkgs; [
  #       fcitx5-mozc
  #       fcitx5-gtk
  #     ];
  #   };
  # };
  # services.blueman.enable = true;
  # hardware.bluetooth = {
  #   enable = true;
  #   powerOnBoot = true;
  # };

  # Personal Rex server; reach it with `rex -S ssh://michael@glaceon`.
  mikansoro.rex = {
    enable = true;
    rune.enable = true;
    iosApp.enable = true;
  };

  # hostname
  networking.domain = "int.mikansystems.com";
  networking.hostName = "glaceon"; # Define your hostname.

  environment.systemPackages = with pkgs; [
    refind
    easyeffects
    crosspipe

    steam-tui
    steam-run
    lutris

    unar
  ];

  # build apps with cuda support by default
  #nixpkgs.config = {
  #  cudaSupport = true;
  #};
  
  # Tailscale
  services.resolved.enable = true;
  #networking.networkmanager.dns = "systemd-resolved";
  networking.interfaces."tailscale0".useDHCP = lib.mkForce false;

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    disableTaildrop = false;

    extraSetFlags = [
      "--accept-dns"
      "--accept-routes"
    ];
  };
  # End Tailscale

  #services.mullvad-vpn = {
  #  enable = true;
  #  package = pkgs.mullvad-vpn;
  #};

  fileSystems."/remotehome" = {
    device = "172.16.1.10:/mnt/data1/homedirs/michael";  # server IP : exported path
    fsType = "nfs";
    options = [ "x-systemd.automount" "noauto" "x-systemd.idle-timeout=600" ];
  };

  # graphical environment
  services.xserver.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;

  # video
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    nvidiaSettings = true;
    open = true;
    #package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  hardware.nvidia-container-toolkit.enable = true;
  hardware.graphics = {
    enable = true;
    #driSupport32Bit = true; # removed in 24.11
  };

  xdg.portal = {
    enable = true;
    #extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    config.common.default = "kde";
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
    extest.enable = true;
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  virtualisation.podman = {
    enable = true;
    dockerSocket.enable = false;
  };

  services.openssh.enable = true;

  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  #networking.wg-quick.interfaces.wg0.configFile = "/etc/wireguard/wg0.conf";
  #services.resolved.enable = true;

  # ios mounting
  services.usbmuxd.enable = true;

  # required to run electron applications natively in wayland
  # instead of using xwayland
  # can check with `xlsclients`
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # fix an nvidia bug that causes simpledrm to stay around as an
  # extra frame buffer that harms gpu render performance
  # https://github.com/NixOS/nixpkgs/issues/302059#issuecomment-2192598395
  boot.kernelParams = [ "nvidia-drm.fbdev=1" ];

  # makemkv needs SCSI generic devices (/dev/sg*) to see optical drives
  boot.kernelModules = [ "sg" ];

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.11"; # Did you read the comment?

}
