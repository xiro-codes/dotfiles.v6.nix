{
  pkgs,
  inputs,
  self,
  ...
}:
{
  local = {
    kitty.enable = true;
    nixvim.enable = true;
    yazi.enable = true;
    mpd.enable = true;
    caelestia-shell.enable = true;
    kdeconnect.enable = true;
  };

  home.packages =
    with pkgs;
    [
      proton-vpn
      unzip
      p7zip
    ];
}
