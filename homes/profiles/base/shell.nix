{ ... }:
{
  local = {
    ssh.enable = true;
    fish.enable = true;
    starship.enable = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;
    config = {
      global.load_dotenv = true;
    };
  };
  xdg.configFile."direnv/direnvrc".text = ''
    : "''${DIRENV_DIR:=''${XDG_CACHE_HOME:-$HOME/.cache}/direnv/''${PWD//\//_}}"
    export DIRENV_DIR
  '';
}
