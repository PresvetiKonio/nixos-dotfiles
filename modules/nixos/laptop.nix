# Power management, lid/power-button behaviour, hibernation, backlight.
{ pkgs, ... }:

{
  services.auto-cpufreq = {
    enable = true;
    settings = {
      battery = {
        governor = "powersave";
        turbo = "auto";
      };
      charger = {
        governor = "performance";
        turbo = "auto";
      };
    };
  };

  services.power-profiles-daemon.enable = false;

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "lock";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };

  # Hibernation. The swap device itself is declared once in
  # hardware-configuration.nix; reference it by UUID here so it survives
  # device reordering.
  boot.resumeDevice = "/dev/disk/by-uuid/04b3efa8-d576-44af-86e9-3922b7033668";
  systemd.sleep.settings.Sleep.hibernateDelaySec = "1h";

  # Let the `video` group change brightness without root.
  services.udev.extraRules = ''
    SUBSYSTEM=="backlight", ACTION=="add", RUN+="${pkgs.coreutils}/bin/chgrp video $sys$devpath/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w $sys$devpath/brightness"
  '';
  environment.systemPackages = [ pkgs.brightnessctl ];

  services.libinput.enable = true;
}
