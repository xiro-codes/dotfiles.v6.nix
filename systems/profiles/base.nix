{
	pkgs,
		lib,
		self,
		...
}: {
	imports = [
		self.nixosModules."networking/network-hosts"
	];
	local = {
		userManager.enable = true;
		disks.enable = true;
		localization.enable = true;
		nix-core-settings.enable = true;
	};
	zramSwap = {
		enable = true;
		memoryPercent = 25;
	};
	users.users.tod = {
		shell = pkgs.fish;
		initialPassword = "rockman";
	};
	users.users.root.shell = pkgs.fish;

	environment.systemPackages = with pkgs; [
		cliphist
	];

	programs = {
		git = {
			enable = true;
			config = {
				safe.directory = "/etc/nixos";
			};
		};
	};
}
