{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.local.hyprland;

  scrollingWorkspaces = map (ws: {
    workspace = toString ws;
    persistent = true;
  }) (lib.range 1 9);
in
{
  config = mkIf (cfg.enable && cfg.layout == "scrolling") {
    wayland.windowManager.hyprland.settings = {
      general.layout = "scrolling";
      workspace_rule = scrollingWorkspaces;
    };
  };
}
