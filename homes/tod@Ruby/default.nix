{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  getSystem = p: p.stdenv.hostPlatform.system;
in
{
  imports = [
    ../profiles/workstation
  ];
  home.packages = with pkgs; [
    antigravity-fhs
    (symlinkJoin {
      name = "xivlauncher-wrapped";
      paths = [ xivlauncher ];
      buildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/XIVLauncher.Core --set XL_SECRET_PROVIDER FILE
      '';
    })
  ];

  home.stateVersion = "26.05";
}
