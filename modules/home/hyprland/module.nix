{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (lib)
    generators
    getExe
    getExe'
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  lua = generators.mkLuaInline;

  dsp = {
    exec = cmd: lua ''hl.dsp.exec_cmd("${cmd}")'';
    close = lua "hl.dsp.window.close()";
    exit = lua "hl.dsp.exit()";
    float = lua ''hl.dsp.window.float({ action = "toggle" })'';
    fullscreen = lua "hl.dsp.window.fullscreen()";
    pseudo = lua "hl.dsp.window.pseudo()";
    layout = msg: lua ''hl.dsp.layout("${msg}")'';
    focus = dir: lua ''hl.dsp.focus({ direction = "${dir}" })'';
    swap = dir: lua ''hl.dsp.window.swap({ direction = "${dir}" })'';
    toggleSpecial = name: lua ''hl.dsp.workspace.toggle_special("${name}")'';
    moveToSpecial = name: lua ''hl.dsp.window.move({ workspace = "special:${name}" })'';
    focusWorkspace = ws: lua ''hl.dsp.focus({ workspace = "${toString ws}" })'';
    moveToWorkspace = ws: lua ''hl.dsp.window.move({ workspace = "${toString ws}" })'';
    drag = lua "hl.dsp.window.drag()";
    resize = lua "hl.dsp.window.resize()";
    sendshortcut = mod: key: lua ''hl.dsp.send_shortcut({ mods = "${mod}", key = "${key}" })'';
  };

  bind = keys: dispatcher: {
    _args = [
      keys
      dispatcher
    ];
  };

  bindOpts = keys: dispatcher: opts: {
    _args = [
      keys
      dispatcher
      opts
    ];
  };

  getSystem = p: p.stdenv.hostPlatform.system;

  cfg = config.local.hyprland;
  variables = config.local.variables;
  caelestia-live = inputs.caelestia-live.packages.${getSystem pkgs}.default;

  startupScript = pkgs.writeShellScriptBin "start" ''
    ${getExe' pkgs.wl-clipboard "wl-paste"} --type text --watch cliphist store
  '';
in
{
  options.local.hyprland = {
    enable = mkEnableOption "Functional Hyprland setup.";
    layout = mkOption {
      type = types.enum [
        "scrolling"
        "master"
      ];
      default = "master";
      description = "Which layout to use by default in Hyprland.";
    };
  };

  imports = [
    ./scrolling.nix
    ./master.nix
  ];

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      wl-clipboard
      cliphist
      jq
      hypr-tools
      caelestia-live
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      xwayland.enable = true;

      settings = {
        config = {

          input = {
            kb_layout = "us";
            follow_mouse = 1;
            sensitivity = 0;
            touchpad.natural_scroll = false;
          };
        };

        monitor = [
          {
            output = "HDMI-A-1";
            mode = "2560x1080";
            position = "0x0";
            scale = "1.0";
          }
        ];
        curve = [
          {
            _args = [
              "myBezier"
              {
                type = "bezier";
                points = lua "{ {0.05, 0.9}, {0.1, 1.05} }";
              }
            ];
          }
        ];
        animation = [
          {
            leaf = "windows";
            enabled = true;
            speed = 7;
            bezier = "myBezier";
          }
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 7;
            bezier = "default";
            style = "popin 80%";
          }
          {
            leaf = "border";
            enabled = true;
            speed = 10;
            bezier = "default";
          }
          {
            leaf = "borderangle";
            enabled = true;
            speed = 8;
            bezier = "default";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 7;
            bezier = "default";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 6;
            bezier = "default";
          }
        ];

        window_rule = [
          {
            match = {
              class = "^(org.gnome.Nautilus)$";
            };
            float = true;
          }
        ];

        on = {
          _args = [
            "hyprland.start"
            (lua ''
              function()
                hl.exec_cmd("${getExe startupScript}")
              end
            '')
          ];
        };

        bind = [
          (bind "SUPER + Return" (dsp.exec variables.terminal))
          (bind "SUPER + Tab" (dsp.exec "hypr-switch-set next"))
          # Workspace set switching
          (bind "SUPER + Shift + Tab" (dsp.exec "hypr-switch-set prev"))

          # Dynamic workspace navigation (U/I/O adapts to current set)
          (bind "SUPER + U" (dsp.exec "hypr-workspace-set u"))
          (bind "SUPER + I" (dsp.exec "hypr-workspace-set i"))
          (bind "SUPER + O" (dsp.exec "hypr-workspace-set o"))

          (bind "SUPER + Shift + U" (dsp.exec "hypr-move-to-set u"))
          (bind "SUPER + Shift + I" (dsp.exec "hypr-move-to-set i"))
          (bind "SUPER + Shift + O" (dsp.exec "hypr-move-to-set o"))

          # Application launchers
          (bind "SUPER + P" (dsp.exec variables.launcher))
          (bind "SUPER + minus" (dsp.exec "hypr-screenshot full"))
          (bind "SUPER + Shift + minus" (dsp.exec "hypr-screenshot area"))

          # Window management
          (bind "SUPER + Shift + Q" dsp.close)
          (bind "SUPER + F" dsp.fullscreen)
          (bind "SUPER + Shift + F" dsp.float)

          # Focus movement
          (bind "SUPER + H" (dsp.focus "left"))
          (bind "SUPER + J" (dsp.focus "down"))
          (bind "SUPER + K" (dsp.focus "up"))
          (bind "SUPER + L" (dsp.focus "right"))

          # Window swap
          (bind "SUPER + Shift + H" (dsp.swap "left"))
          (bind "SUPER + Shift + J" (dsp.swap "down"))
          (bind "SUPER + Shift + K" (dsp.swap "up"))
          (bind "SUPER + Shift + L" (dsp.swap "right"))

          # Mouse bindings
          (bindOpts "SUPER + mouse:272" dsp.drag { mouse = true; })
          (bindOpts "SUPER + mouse:273" dsp.resize { mouse = true; })
        ];
      };
    };
  };
}
