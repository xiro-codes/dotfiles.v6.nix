{
	inputs,
	selfPath ? ./.,
	...
}:{
	globalNixosModules = [
		{ _module.args.flake-inputs = inputs;}
		{
			imports = [
				(selfPath + "/modules/system/core/bootloader/module.nix")
				(selfPath + "/modules/system/core/disks/module.nix")
				(selfPath + "/modules/system/core/nix-core-settings/module.nix")
				(selfPath + "/modules/system/admin/user-manager/module.nix")
				inputs.home-manager.nixosModules.home-manager
				inputs.disko.nixosModules.disko
			];
		}
	];
	globalHomeModules = [
		{ 
			imports = [
				inputs.nixvim.homeModules.nixvim
			];
		}
	];
}
