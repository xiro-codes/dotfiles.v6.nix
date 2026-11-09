{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) types;

  cfg = config.local.desktops;
  inherit (lib) mkOption mkIf mkForce;
  inherit (types) bool enum;
in
{
  options.local.desktops = {
    enable = mkOption {
      type = bool;
      default = false;
      description = "Enable desktop environment support";
    };
    enableEnv = mkOption {
      type = bool;
      default = true;
      description = "Enable Wayland environment variables";
    };
    displayManager = mkOption {
      type = enum [
        "sddm"
      ];
      default = "sddm";
      description = "The display manager to use";
    };
    windowManger = mkOption {
      type = enum [
        "hyprland"
      ];
    };
    hyprland = mkOption {
      type = bool;
      default = false;
      description = "Enable Hyprland compositor";
    };
  };

  config = mkIf cfg.enable {
    # Core Desktop Requirements
    xdg.portal.enable = true;

    environment.systemPackages = with pkgs; [
      xdg-user-dirs
      xdg-utils
    ];

    # Modern Wayland Environment Variables
    environment.variables = mkIf cfg.enableEnv {
      NIXOS_OZONE_WL = "1";
      CLUTTER_BACKEND = "wayland";
      GDK_BACKEND = "wayland";
      GDK_DPI_SCALE = "1";
      MOZ_ENABLE_WAYLAND = "1";
      QT_QPA_PLATFORM = "wayland";
      QT_QPA_PLATFORMTHEME = "qt5ct";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
      _JAVA_AWT_WM_NONREPARENTING = "1";
      _JAVA_OPTIONS = "-Dawt.useSystemAAFontSettings=on";
      WARP_ENABLE_WAYLAND = "1";
    };

    programs.silentSDDM = mkIf (cfg.displayManager == "sddm") {
      enable = true;
      theme = "rei";
    };

    programs.hyprland = mkIf cfg.hyprland {
      enable = true;
      withUWSM = false;
    };


    # Plasma 6 Support
  };
}
