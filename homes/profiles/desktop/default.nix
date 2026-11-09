{ ... }:
{
  imports = [
    ./window-manager.nix
    ./apps.nix
    ./appearance.nix
  ];
  local.variables.autostart = [
    "steam -silent &"
  ];
}
