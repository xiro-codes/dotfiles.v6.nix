{
  self,
  ...
}:
{
  imports = with self.nixosModules; [
    self.nixosModules."desktop/pipewire-audio"
    self.nixosModules."desktop/gaming"
    self.nixosModules."desktop/desktops"
    self.nixosModules."networking/bluetooth"
    self.nixosModules."admin/assets"
  ];
  local = {
    bluetooth.enable = true;
    pipewire-audio.enable = true;
    gaming.enable = true;
    assets.enableExternal = true;
    desktops = {
      enable = true;
      enableEnv = true;
      hyprland = true;
    };
  };
  programs = {
    kdeconnect.enable = true;
    firefox.enable = true;
    gpu-screen-recorder.enable = true;
  };

}
