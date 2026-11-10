{
  pkgs,
  inputs,
  ...
}:
pkgs.mkShell {
  name = "dotfiles-shell";
  nativeBuildInputs = with pkgs; [
    home-manager
    git
    just
    nh
    nix-output-monitor
    inputs.deploy-rs.packages.x86_64-linux.deploy-rs
    nvd
    gitlogue
    nixfmt-tree
    gource
  ];
  packages = with pkgs; [
    caligula
  ];
  shellHook = ''
    echo "❄️ Welcome to your NixOS Flake DevShell"
  '';
}
