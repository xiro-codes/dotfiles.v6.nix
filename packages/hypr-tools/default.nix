{ pkgs, ... }:
let
  deps = with pkgs; [
    hyprland
    jq
    bash
    procps
  ];

  hypr-workspace-set = pkgs.writeShellApplication {
    name = "hypr-workspace-set";
    runtimeInputs = deps;
    text = ''
      current=$(hyprctl activeworkspace -j | jq -r '.id')

      if [ "$current" -ge 1 ] && [ "$current" -le 3 ]; then
        current_set=0
      elif [ "$current" -ge 4 ] && [ "$current" -le 6 ]; then
        current_set=3
      elif [ "$current" -ge 7 ] && [ "$current" -le 9 ]; then
        current_set=6
      else
        current_set=0
      fi

      case "''${1:-}" in
        u) offset=1 ;;
        i) offset=2 ;;
        o) offset=3 ;;
        *) exit 1 ;;
      esac

      target=$((current_set + offset))
      hyprctl dispatch "hl.dsp.focus({ workspace = $target })"
    '';
  };

  hypr-move-to-set = pkgs.writeShellApplication {
    name = "hypr-move-to-set";
    runtimeInputs = deps;
    text = ''
      current=$(hyprctl activeworkspace -j | jq -r '.id')

      if [ "$current" -ge 1 ] && [ "$current" -le 3 ]; then
        current_set=0
      elif [ "$current" -ge 4 ] && [ "$current" -le 6 ]; then
        current_set=3
      elif [ "$current" -ge 7 ] && [ "$current" -le 9 ]; then
        current_set=6
      else
        current_set=0
      fi

      case "''${1:-}" in
        u) offset=1 ;;
        i) offset=2 ;;
        o) offset=3 ;;
        *) exit 1 ;;
      esac

      target=$((current_set + offset))
      hyprctl dispatch "hl.dsp.window.move({ workspace = $target })"
    '';
  };

  hypr-switch-set = pkgs.writeShellApplication {
    name = "hypr-switch-set";
    runtimeInputs = deps;
    text = ''
      current=$(hyprctl activeworkspace -j | jq -r '.id')

      if [ "$current" -ge 1 ] && [ "$current" -le 3 ]; then
        case "''${1:-}" in
          next) target=$((current + 3)) ;;
          prev) target=$((current + 6)) ;;
          *) exit 1 ;;
        esac
      elif [ "$current" -ge 4 ] && [ "$current" -le 6 ]; then
        case "''${1:-}" in
          next) target=$((current + 3)) ;;
          prev) target=$((current - 3)) ;;
          *) exit 1 ;;
        esac
      elif [ "$current" -ge 7 ] && [ "$current" -le 9 ]; then
        case "''${1:-}" in
          next) target=$((current - 6)) ;;
          prev) target=$((current - 3)) ;;
          *) exit 1 ;;
        esac
      else
        target=1
      fi

      hyprctl dispatch "hl.dsp.focus({ workspace = $target })"
    '';
  };

  hypr-gaming-mode = pkgs.writeShellApplication {
    name = "hypr-gaming-mode";
    runtimeInputs = deps;
    text = ''
      if hyprctl monitors -j | jq -e '.[] | select(.name == "DP-3")' > /dev/null; then
        hyprctl eval 'hl.monitor({ output = "DP-3", disabled = true }); hl.monitor({ output = "HDMI-A-1", disabled = false, mode = "2560x1080@60", position = "0x0", scale = 1 })'
      else
        hyprctl eval 'hl.monitor({ output = "DP-3", disabled = false, mode = "1920x1080@60", position = "0x0", scale = 1 }); hl.monitor({ output = "HDMI-A-1", disabled = true })'
      fi
    '';
  };

  hypr-layout-toggle = pkgs.writeShellApplication {
    name = "hypr-layout-toggle";
    runtimeInputs = deps;
    text = ''
      current_layout=$(hyprctl getoption general:layout -j | jq -r '.str')

      if [ "$current_layout" = "scrolling" ]; then
        hyprctl eval 'hl.config({ general = { layout = "master" } })'
      else
        hyprctl eval 'hl.config({ general = { layout = "scrolling" } })'
      fi
    '';
  };

  hypr-show-desktop = pkgs.writeShellApplication {
    name = "hypr-show-desktop";
    runtimeInputs = deps;
    text = ''
      workspace_id=$(hyprctl activeworkspace -j | jq -r '.id')
      monitor_info=$(hyprctl monitors -j | jq -r '.[] | select(.focused == true)')
      mon_width=$(echo "$monitor_info" | jq -r '.width')
      mon_height=$(echo "$monitor_info" | jq -r '.height')
      mon_x=$(echo "$monitor_info" | jq -r '.x')
      mon_y=$(echo "$monitor_info" | jq -r '.y')

      target_w=$((mon_width * 25 / 100))
      target_h=$((mon_height * 40 / 100))

      base_x=$((mon_x + mon_width - target_w - 40))
      base_y=$((mon_y + 40))

      clients_json=$(hyprctl clients -j)
      client_addresses=$(echo "$clients_json" | jq -r ".[] | select(.workspace.id == $workspace_id) | .address")

      offset=0
      offset_step=40

      for addr in $client_addresses; do
        is_floating=$(echo "$clients_json" | jq -r ".[] | select(.address == \"$addr\") | .floating")
        if [ "$is_floating" != "true" ]; then
          hyprctl dispatch "hl.dsp.window.float({ action = 'toggle', window = 'address:$addr' })"
        fi

        pos_x=$((base_x - offset))
        pos_y=$((base_y + offset))

        hyprctl dispatch "hl.dsp.window.resize({ x = $target_w, y = $target_h, relative = false, window = 'address:$addr' })"
        hyprctl dispatch "hl.dsp.window.move({ x = $pos_x, y = $pos_y, relative = false, window = 'address:$addr' })"

        offset=$((offset + offset_step))
      done
    '';
  };

  hypr-summon = pkgs.writeShellApplication {
    name = "hypr-summon";
    runtimeInputs = deps;
    text = ''
      CLASS=$1
      shift
      if hyprctl clients -j | jq -e ".[] | select(.class == \"$CLASS\")" > /dev/null; then
        WORKSPACE=$(hyprctl activeworkspace -j | jq -r '.id')
        hyprctl dispatch "hl.dsp.window.move({ workspace = $WORKSPACE, silent = true, window = 'class:^($CLASS)$' })"
        hyprctl dispatch "hl.dsp.focus({ window = 'class:^($CLASS)$' })"
      else
        "$@" &
      fi
    '';
  };

  hypr-screenshot = import ../hypr-screenshot { inherit pkgs; };
  tgpt-auth = import ../tgpt-auth { inherit pkgs; };
in
pkgs.symlinkJoin {
  name = "hypr-tools";
  paths = [
    hypr-workspace-set
    hypr-move-to-set
    hypr-switch-set
    hypr-gaming-mode
    hypr-layout-toggle
    hypr-show-desktop
    hypr-summon
    hypr-screenshot
    tgpt-auth
  ];
}
