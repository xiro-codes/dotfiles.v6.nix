{
  config,
  lib,
  ...
}:
let
  inherit (lib) generators mkIf;
  lua = generators.mkLuaInline;
  cfg = config.local.hyprland;

  masterWorkspaces = map (ws: {
    workspace = toString ws;
    persistent = true;
    layout = "master";
  }) (lib.range 1 9);
in
{
  config = mkIf (cfg.enable && cfg.layout == "master") {
    wayland.windowManager.hyprland.settings = {
      config.general.layout = "master";

      workspace_rule = masterWorkspaces;

      config.master = {
        mfact = 0.65;
        new_on_top = false;
      };

      bind = [
        {
          _args = [
            "SUPER + Space"
            (lua ''hl.dsp.layout("swapwithmaster")'')
          ];
        }
        {
          _args = [
            "SUPER + N"
            (lua ''hl.dsp.layout("togglesplit")'')
          ];
        }
      ];
    };
  };
}
