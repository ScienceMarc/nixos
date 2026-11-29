{
  pkgs,
  inputs,
  config,
  ...
}:
{
  #hyprland = inputs.hyprland.packages.${pkgs.system}.hyprland;

  imports = [
    ./ashell.nix
    ./hyprlock.nix
    ./hypridle.nix
    ./hyprpaper.nix
  ];

  home.packages = with pkgs; [
    #waybar # Bar
    #ashell # Bar
    swaynotificationcenter # Notif daemon
    libnotify # Needed by swaync
    foot # Terminal
    anyrun # App launcher
    cliphist # Clipboard history
    rofi # Clipboard history picker
    #cinnamon.nemo #

    hyprpaper # Wallpaper
    swappy
    slurp
    grim
    wl-clipboard # Screenshot
    hyprpicker # Color picker
    hyprlock # Lock screen
    hypridle # Idle daemon
    nwg-look # Cursor
    # nwg-displays # Display config

    networkmanagerapplet # Wifi
    blueman # Bluetooth
    brightnessctl # Brightness keys
    lxqt.lxqt-policykit # polkit
    playerctl # Deal with media keys
  ];

  xdg.configFile."anyrun/config.ron".text = ''
    Config(
      plugins: [
        "${pkgs.anyrun}/lib/librink.so",
        "${pkgs.anyrun}/lib/libapplications.so",
        "${pkgs.anyrun}/lib/libsymbols.so",
        "${pkgs.anyrun}/lib/libshell.so",
        "${pkgs.anyrun}/lib/libtranslate.so",
      ],
    )
  '';

  # home.sessionVariables = {
  #     "NIXOS_OZONE_WL" = "1";
  #     "ELECTRON_OZONE_PLATFORM_HINT" = "auto";
  # };

  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "monospace:size=11";
      };
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    extraConfig = builtins.readFile ./hyprland.lua;
  };
}
