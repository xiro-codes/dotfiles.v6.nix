{
  description = "NixOS Dotfiles (v6)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager = {
    	url = "github:nix-community/home-manager/release-26.05";
	inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
    	url = "github:nix-community/disko/latest";
	inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
    	url = "github:nix-community/nixvim/nixos-26.05";
	inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
  	self,
	nixpkgs,
	flake-parts,
	...
  }@inputs : flake-parts.lib.mkFlake { inherit inputs; }{
  	systems = [ "x86_64-linux"];
	imports = [
		(import ./discovery (
			import ./globals.nix {
				inherit inputs;
				selfPath = ./.;
			}
		))	
	];
	perSystem ={
		pkgs, system, ...
	}: {
		formatter = pkgs.nixfmt-tree;
	};
  };
}
