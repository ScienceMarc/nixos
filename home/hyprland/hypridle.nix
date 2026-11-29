{
  config,
  pkgs,
  lib,
  ...
}:
{
  services.hypridle = {
    enable = true;
    settings = {
      general = {

      };

      listener = [
        {
          timeout = 300;
          "on-timeout" = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          "on-resume" = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
        # {
        #     timeout = 600;
        #     "on-timeout" = "hyprlock";
        # }
      ];
    };
  };
}
