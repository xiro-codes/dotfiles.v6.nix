# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./disko.nix
    ./hardware-configuration.nix
    ../profiles/base.nix
    ../profiles/limine.nix
    ../profiles/workstation
    ../profiles/client.nix
  ];
  local.security.enable = true;
  local.secrets.keys = [
    "ssh_pub_ruby/master"
    "ssh_pub_slate/master"
    "ssh_pub_sapphire/master"
  ];
  local.userManager.extraGroups = [
    "input"
    "uinput"
  ];
  programs.xi-forever-offline = {
    enable = true;
    dataDir = "$HOME/.xicore/XI Forever Offline/";
  };
  programs.tack.enable = true;
  networking.networkmanager.enable = true;

  environment.systemPackages = with pkgs; [
    neovim
    git
    nvtopPackages.amd
  ];

  system.stateVersion = "26.05"; # Did you read the comment?
}
