{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  getSystem = p: p.stdenv.hostPlatform.system;
  unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs) system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    ../profiles/workstation
  ];
  programs.neoforge.enable = true;
  home.packages = with pkgs; [
    unstable.antigravity-fhs
    unstable.crush
    unstable.yubioath-flutter
    unstable.telegram-desktop
    (symlinkJoin {
      name = "xivlauncher-wrapped";
      paths = [ xivlauncher ];
      buildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/XIVLauncher.Core --set XL_SECRET_PROVIDER FILE
      '';
    })
  ];
  local.secrets.enable = true;
  home.stateVersion = "26.05";
}
