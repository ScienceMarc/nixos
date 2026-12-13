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

  # Protect the session even if no desktop notification service is running.
  services.upower = {
    enable = true;
    usePercentageForPolicy = true;
    percentageLow = 20;
    percentageCritical = 10;
    percentageAction = 5;
    criticalPowerAction = "Hibernate";
  };

  systemd.user.services.battery-warning = {
    description = "Periodic low battery reminders";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "30s";
    };
    script =
      let
        inherit (config.services.upower) percentageLow percentageCritical percentageAction;
      in
      ''
        battery=/sys/class/power_supply/BAT1
        next_warning=0
        notification_id=0
        while true; do
          read -r charge < "$battery/capacity"
          read -r status < "$battery/status"
          if [[ $status != Discharging ]] || (( charge > ${toString percentageLow} )); then
            next_warning=0
          elif (( charge <= ${toString percentageCritical} || SECONDS >= next_warning )); then
            urgency=normal
            if (( charge <= ${toString percentageCritical} )); then
              urgency=critical
            fi
            notification_id=$(${pkgs.libnotify}/bin/notify-send \
              --print-id --replace-id="$notification_id" --urgency="$urgency" \
              --app-name=Battery --icon=battery-caution-symbolic \
              "Low battery: $charge%" "Plug in now. The laptop will hibernate at ${toString percentageAction}%.")
            next_warning=$((SECONDS + 300))
          fi
          sleep 60
        done
      '';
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

  # The Framework module enables fprintd. Opt in per service; Plasma already
  # provides its own kde-fingerprint service for screen unlock.
  services.fprintd.enablePam = false;
  security.pam.services =
    let
      fingerprintFirst = {
        fprintAuth = true;
        rules.auth.fprintd.settings.timeout = 5;
      };
    in
    {
      # Hyprlock handles the reader directly, in parallel with PAM passwords.
      hyprlock.fprintAuth = false;
      sudo = fingerprintFirst;
      polkit-1 = fingerprintFirst;
    };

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
