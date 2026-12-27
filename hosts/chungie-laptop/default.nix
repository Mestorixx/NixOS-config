{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./graphics.nix
  ];

  networking.hostName = "chungie-laptop";
  system.stateVersion = "24.11";

  users.users.mestorixx = {
    isNormalUser = true;
    description = "mestorixx";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" ];
  };

  # Retained for the previously reported Intel HD 620 panel refresh issue.
  boot.kernelParams = [ "i915.enable_psr=0" ];

  # Preserve the external-monitor-with-lid-closed workflow.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    enableNotifications = true;
  };

  services.thermald.enable = true;
  services.fstrim.enable = true;
  services.power-profiles-daemon.enable = true;

  services.journald.settings = {
    Journal.SystemMaxUse = "100M";
  };

  # Additional services stay disabled unless explicitly imported here.
}
