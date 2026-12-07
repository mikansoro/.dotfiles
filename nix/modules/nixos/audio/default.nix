{ config, lib, pkgs, ... }:

{
  # Enable sound.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # jack.enable is deprecated; run JACK apps via `pw-jack <app>` instead.
  environment.systemPackages = [ pkgs.pipewire.jack ];
}
