{ config, lib, pkgs, ... }:
let 
  cfg = config.wayland.windowManager.sway.config;
  left = cfg.left;
  down = cfg.down;
  up = cfg.up;
  right = cfg.right;
  terminal = cfg.terminal;
  menu = cfg.menu;
  modifier = cfg.modifier;

  # El copy del pasto, because I'm lazy: https://www.reddit.com/r/unixporn/comments/g82f23/swayoc_my_screen_locking_setup_with_swayidle_and/
  lockCmd = ''
    swaylock --screenshots --clock --indicator-idle-visible \
	    --indicator-radius 100 \
	    --indicator-thickness 7 \
	    --ring-color 455a64 \
	    --key-hl-color be5046 \
	    --text-color ffc107 \
	    --line-color 00000000 \
	    --inside-color 00000088 \
	    --separator-color 00000000 \
	    --fade-in 0.1 \
	    --effect-scale 0.5 --effect-blur 7x3 --effect-scale 2 \
	    --effect-vignette 0.5:0.5 \
	    --effect-compose "0,1.5%;-1x10%;$HOME/.config/sway/lock.svg" \
	    "$@"
    '';

  launcherCmd = ''
    wofi \
      --show drun \
      --insensitive \
      --gtk-dark \
      --allow-images \
      --no-actions
  '';

  waybarPackage = (pkgs.waybar.override { withMediaPlayer = true; });
in
{
    home.keyboard.layout = "de";
    services.playerctld.enable = true;

    programs.waybar = {
        enable = true;
        systemd.enable = false; # Is started through Sway startup, otherwise it doubles the fun
        package = waybarPackage;
        settings = [{
            layer = "top";
            position = "top";
            height = 32;
            modules-left = ["sway/workspaces" "sway/mode" ];
            modules-center = ["sway/window"];
            modules-right = [ "custom/media" "tray" "pulseaudio" "network" "cpu" "memory" "temperature" "backlight" "battery" "clock"];
            modules = {
                "sway/workspaces" = {
                    disable-scroll = true;
                    disable-markup = false;
                    all-outputs = true;
                    format = "  {icon}  ";
                };
                "sway/mode" = {
                    format = "<span style=\"italic\">{}</span>";
                };
                "tray" = {
                    icon-size = 21;
                    spacing = 10;
                };
                "clock" = {
                    tooltip-format = "{:%Y-%m-%d | %H:%M}";
                    format-alt = "{:%Y-%m-%d}";
                };
                "cpu" = {
                    format = "{usage}% ";
                };
                "memory" = {
                    format = "{}% ";
                };
                "temperature" = {
                    critical-threshold = 80;
                    format = "{temperatureC}°C ";
                };
                "backlight" = {
                    format = "{percent}% {icon}";
                    states = [ 0 50 ];
                    format-icons = [ "" "" ];
                    on-click-right = "exec brightnessctl set +2%";
                    on-click-left = "exec brightnessctl set 2%-";
                };
                "network" = {
                    format-wifi = "{essid} ({signalStrength}%) ";
                    format-ethernet = "{ifname}: {ipaddr}/{cidr} ";
                    format-disconnected = "Disconnected ⚠";
                    interval = 7;
                    on-click = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor";
                };
                "pulseaudio" = {
                    format = "{volume}% {icon}";
                    format-bluetooth = "{volume}% {icon}";
                    format-source = "Mic ";
                    format-source-muted = "Mic ";
                    format-muted = " | {format_source}";
                    format-icons = {
                        headphone = "";
                        hands-free = "וֹ";
                        headset = "";
                        phone = "";
                        portable = "";
                        car = "";
                        default = ["" ""];
                    };
                    scroll-step = 1;
                    on-click = "pavucontrol";
                };
                "custom/media" = {
                    format = "{icon} {}";
                    return-type = "json";
                    max-length = 50;
                    format-icons = {
                        spotify = "";
                        default = "🎜";
                    };
                    # playerctl play-pause not working, so this hacky version
                    on-click = "playerctl play-pause";
                    on-scroll-up = "playerctl next";
                    on-scroll-down = "playerctl previous";
                    escape = true;
                    #interval = 1;
                    exec = "${waybarPackage}/bin/waybar-mediaplayer.py 2> /dev/null";
                };
                "battery" = {
                    bat = "BAT0";
                    adapter = "AC";
                    states = {
                        "good" = 95;
                        "warning" = 30;
                        "critical" = 15;
                    };
                    format = "{capacity}% {icon}";
                    format-icons = {
                        "default" = [ "" "" "" "" "" "" "" "" "" "" ];
                        "charging" = [ "" "" "" "" "" ""];
                        "plugged" = [ "ﮣ" ];
                    };
                };
            };
        }];
        style = (builtins.readFile ./waybar/style.css);
    };

    wayland.windowManager.sway = 
        let 
            ws1 = "🌎 WWW";
            ws2 = "💬 COM";
            ws3 = "👨‍💻 Code";
            ws4 = "4";
            ws5 = "5";
            ws6 = "6";
            ws7 = "7";
            ws8 = "8";
            ws9 = "9";
            ws10 = "10";
        in 
    {
        enable = true;
        wrapperFeatures.gtk = true;
        xwayland = true;
        systemdIntegration = true;
        config = {
            terminal = "alacritty";
            startup = [
                { command = "waybar"; }
            ];
            bars = []; # Remove dem default bar
            workspaceAutoBackAndForth = true;
            input = {
                "type:keyboard" = {
                    xkb_layout = "de";
                    accel_profile = "flat";
                };
                "type:touchpad" = {
                    tap = "enabled";
                };
            };
            modifier = "Mod4";
            keybindings = let mod = modifier; in {
                "${mod}+Return" = "exec ${terminal}";
                "${mod}+Shift+q" = "kill";
                "${mod}+d" = "exec ${launcherCmd}";
                "${mod}+l" = "exec ${lockCmd}";

                "${mod}+Left" = "focus left";
                "${mod}+Down" = "focus down";
                "${mod}+Up" = "focus up";
                "${mod}+Right" = "focus right";

                "${mod}+Shift+Left" = "move left";
                "${mod}+Shift+Down" = "move down";
                "${mod}+Shift+Up" = "move up";
                "${mod}+Shift+Right" = "move right";

                "${mod}+h" = "splith";
                "${mod}+v" = "splitv";
                "${mod}+f" = "fullscreen toggle";
                "${mod}+a" = "focus parent";

                "${mod}+s" = "layout stacking";
                "${mod}+w" = "layout tabbed";
                "${mod}+e" = "layout toggle split";

                "${mod}+Shift+space" = "floating toggle";
                "${mod}+space" = "focus mode_toggle";
                "${mod}+1" = "workspace $ws1";
                "${mod}+2" = "workspace $ws2";
                "${mod}+3" = "workspace $ws3";
                "${mod}+4" = "workspace $ws4";
                "${mod}+5" = "workspace $ws5";
                "${mod}+6" = "workspace $ws6";
                "${mod}+7" = "workspace $ws7";
                "${mod}+8" = "workspace $ws8";
                "${mod}+9" = "workspace $ws9";
                "${mod}+0" = "workspace $ws10";

                "${mod}+Shift+1" = "move container to workspace $ws1";
                "${mod}+Shift+2" = "move container to workspace $ws2";
                "${mod}+Shift+3" = "move container to workspace $ws3";
                "${mod}+Shift+4" = "move container to workspace $ws4";
                "${mod}+Shift+5" = "move container to workspace $ws5";
                "${mod}+Shift+6" = "move container to workspace $ws6";
                "${mod}+Shift+7" = "move container to workspace $ws7";
                "${mod}+Shift+8" = "move container to workspace $ws8";
                "${mod}+Shift+9" = "move container to workspace $ws9";
                "${mod}+Shift+0" = "move container to workspace $ws10";

                "${mod}+Shift+minus" = "move scratchpad";
                "${mod}+minus" = "scratchpad show";

                "${mod}+Shift+c" = "reload";
                "${mod}+Shift+e" = "exec swaynag -t warning -m 'You pressed the exit shortcut. Do you really want to exit sway? This will end your Wayland session.' -b 'Yes, exit sway' 'swaymsg exit'";

                "${mod}+r" = "mode resize";

                "XF86MonBrightnessDown" = "exec brightnessctl set 2%-";
                "XF86MonBrightnessUp" = "exec brightnessctl set +2%";

                "XF86AudioRaiseVolume" = "exec 'pactl set-sink-volume @DEFAULT_SINK@ +1%'";
                "XF86AudioLowerVolume" = "exec 'pactl set-sink-volume @DEFAULT_SINK@ -1%'";
                "XF86AudioMute" = "exec 'pactl set-sink-mute @DEFAULT_SINK@ toggle'";
                "XF86AudioMicMute" = "exec 'pactl set-source-mute @DEFAULT_SOURCE@ toggle'";
            };
            assigns = {
                "${ws1}" = [{ window_role = "browser"; }];
            };
        };
        extraConfig = ''
            set $ws1 ${ws1}
            set $ws2 ${ws2}
            set $ws3 ${ws3}
            set $ws4 ${ws4}
            set $ws5 ${ws5}
            set $ws6 ${ws6}
            set $ws7 ${ws7}
            set $ws8 ${ws8}
            set $ws9 ${ws9}
            set $ws10 ${ws10}
        '';
    };
    home.packages = with pkgs; [
        swaylock-effects
        swayidle
        wl-clipboard
        mako
        alacritty
        wofi
        slurp
        grim
    ];
}