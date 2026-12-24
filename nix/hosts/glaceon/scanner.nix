{ config, lib, pkgs, ... }:

{
  hardware.sane = {
    enable = true;
    drivers.scanSnap.enable = true;
  };

  users.users.michael.extraGroups = [ "scanner" "lp" ];

  environment.systemPackages = with pkgs; [
    sane-backends
    # Pillow 13 refuses to save mode "I" images as PNG; backport upstream fix.
    (scantpaper.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        (fetchpatch {
          url = "https://github.com/carygravel/scantpaper/commit/4b1c9450.patch";
          hash = "sha256-Kkndchj+dtSyI2qOtsAfg1WWKunsK5CW7YXoMGY95yw=";
        })
      ];
    }))
    simple-scan
  ];
}
