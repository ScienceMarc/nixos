{ config, pkgs, ... }:

{
  imports = [
    ./laptop/hardware-configuration.nix
    ./shared.nix
  ];

  networking.hostName = "marc-fw13"; # Define your hostname.

  # Timezone must be set imperatively because auto timzeone stuff didn't work
  time.timeZone = null;

  swapDevices = [
    {
      device = "/swapfile";
      size = 32 * 1024; # Size of swap in MB
    }
  ];

  # Keep short breaks fast, then hibernate to the encrypted root's swap file.
  services.logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "6h";
    HibernateOnACPower = false;
  };

  # services.thermald.enable = true;
  # powerManagement.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "altgr-intl";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;
  services.power-profiles-daemon.enable = true;

  services.fwupd.enable = true;
  networking.firewall.allowedTCPPorts = [
    3000
    8010
  ];

  hardware.sane = {
    enable = true;
    extraBackends = [
      pkgs.sane-airscan
      pkgs.sane-backends
    ];
  };

  services.udev.packages = [ pkgs.sane-backends ];

  # Optional GUI scanner
  environment.systemPackages = with pkgs; [
    brscan4
    simple-scan
  ];
}
