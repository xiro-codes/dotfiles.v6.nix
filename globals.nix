{
  inputs,
  selfPath ? ./.,
  ...
}:
{
  globalNixosModules = [
    { _module.args.flake-inputs = inputs; }
    {
      imports = [
        (selfPath + "/modules/system/core/bootloader/module.nix")
        (selfPath + "/modules/system/core/disks/module.nix")
        (selfPath + "/modules/system/core/nix-core-settings/module.nix")
        (selfPath + "/modules/system/core/localization/module.nix")
        (selfPath + "/modules/system/core/secrets/module.nix")
        (selfPath + "/modules/system/networking/network-interfaces/module.nix")
        (selfPath + "/modules/system/admin/user-manager/module.nix")
        inputs.home-manager.nixosModules.home-manager
        inputs.disko.nixosModules.disko
        inputs.silentsddm.nixosModules.default
        inputs.sops-nix.nixosModules.sops
        inputs.determinate.nixosModules.default
        inputs.nix-topology.nixosModules.default
        inputs.xi-forever-offline.nixosModules.default
      ];
    }
  ];
  globalHomeModules = [
    {
      imports = with inputs; [
        nixvim.homeModules.nixvim
        stylix.homeModules.stylix
        caelestia-shell.homeManagerModules.default
        fuchsia-nix.homeModules.default
        zen-browser.homeModules.beta
        sops-nix.homeModules.sops
        neoforge.homeModules.default
      ];
    }
  ];
}
