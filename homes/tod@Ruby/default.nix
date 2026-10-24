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

  ];
  home.packages = with pkgs; [

  ];

  home.stateVersion = "26.05";
}
