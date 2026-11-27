{
  description = "NixOS Dotfiles (v6)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
  };

  outputs =
    {
      self,
      ...
    }@args:
    let
      inputs =
        (import ./.tack) {
          overrides = args.tackOverrides or { };
        }
        // {
          inherit self;
        };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        inputs.nix-topology.flakeModule
        # (import ./schemas.nix self.outPath)
        (import ./discovery (
          import ./globals.nix {
            inherit inputs;
            selfPath = ./.;
          }
        ))
      ];
      perSystem =
        {
          pkgs,
          system,
          ...
        }:
        {
          formatter = pkgs.nixfmt-tree;
          topology.modules = [
            ./topology.nix
          ];
        };
    };
}
