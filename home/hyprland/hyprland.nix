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

    (writeShellApplication {
      name = "frozen-screenshot";
      runtimeInputs = [
        coreutils
        grim
        hyprpicker
        slurp
        swappy
        wl-clipboard
      ];
      text = ''
        image=$(mktemp --suffix=.png)
        freeze_pid=
        cleanup() {
          if [ -n "$freeze_pid" ]; then
            kill "$freeze_pid" 2>/dev/null || true
            wait "$freeze_pid" 2>/dev/null || true
          fi
          rm -f "$image"
        }
        trap cleanup EXIT

        hyprpicker -r -z &
        freeze_pid=$!
        sleep 0.2
        if ! kill -0 "$freeze_pid" 2>/dev/null; then
          echo "Could not freeze the screen" >&2
          exit 1
        fi

        geometry=$(slurp) || exit 0
        grim -g "$geometry" "$image"

        kill "$freeze_pid" 2>/dev/null || true
        wait "$freeze_pid" 2>/dev/null || true
        freeze_pid=

        case "''${1:-}" in
          copy) wl-copy --type image/png < "$image" ;;
          edit) swappy -f "$image" ;;
          *) echo "Expected copy or edit" >&2; exit 1 ;;
        esac
      '';
    })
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
    # The default stop/start sequence also stops UWSM's graphical session.
    # Only plain Hyprland needs Home Manager to start the session target.
    systemd.extraCommands = [
      "(uwsm check is-active hyprland.desktop || systemctl --user start hyprland-session.target)"
    ];
    configType = "lua";
    extraConfig = builtins.readFile ./hyprland.lua;
  };
}
