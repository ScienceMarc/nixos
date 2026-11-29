{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  ...
}:
{
  programs.ashell = {
    enable = true;
    # Stable ashell 0.8 cannot dispatch workspaces with Hyprland's Lua config.
    package = pkgs-unstable.ashell;
    settings = {
      modules = {
        left = [ "Workspaces" ];
        center = [ "WindowTitle" ];
        right = [
          [
            "Tray"
            "Tempo"
            "Privacy"
            "Settings"
          ]
        ];
      };

      workspaces = {
        visibility_mode = "MonitorSpecificExclusive";
      };

      tempo = {
        clock_format = "%a %d %b %-I:%M%p";
      };

      tray = {
        right_click = "Menu";
        blocklist = [ ];
      };
    };
  };
}
