# Audio: PipeWire/WirePlumber user drop-ins (on top of the system config, so
# they work with Ubuntu's PipeWire as well as NixOS') and easyeffects.
#
# Devices are described once in `devices` (the shared ones, FiiO, Jabra, C920,
# are predefined below); a host then only orders them in `priority` and adds
# its own built-in devices. Every rule matches by node name, so a device that
# is not plugged in costs nothing.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.audio;
  json = pkgs.formats.json { };

  enabledDevices = lib.filterAttrs (_: d: d.enable) cfg.devices;
  noiseSuppressed = lib.filterAttrs (_: d: d.noiseSuppression.enable) enabledDevices;

  # Highest priority first. WirePlumber picks the available node with the
  # highest priority.session as the default. ALSA gives built-in devices
  # around 1000-2000 on its own, so listed devices start above that.
  priorityOf =
    base: list: name:
    let
      i = lib.lists.findFirstIndex (n: n == name) null list;
    in
    if i == null then null else base - i;
  outputPriority = priorityOf 3000 cfg.priority.outputs;
  inputPriority = priorityOf 3000 cfg.priority.inputs;
  # The raw mic behind a noise-suppressed source: below every other source,
  # so the filtered one wins, but in list order among themselves (an untargeted
  # filter falls back to the best raw source).
  rawInputPriority =
    name:
    let
      p = priorityOf 100 cfg.priority.inputs name;
    in
    if p == null then 50 else p;

  match = pattern: [ { "node.name" = "~${pattern}"; } ];

  # A virtual "Noise Suppressed ..." source: RNNoise (LADSPA) in a filter
  # chain. Without a target it records from the current default source.
  noiseSource = name: d: {
    name = "libpipewire-module-filter-chain";
    args = {
      # One link group for all of them: WirePlumber never links nodes of the
      # same group, so one filtered source can't record from another.
      "node.link-group" = "rnnoise-sources";
      "node.description" = d.noiseSuppression.description;
      "media.name" = d.noiseSuppression.description;
      "filter.graph".nodes = [
        {
          name = "rnnoise";
          type = "ladspa";
          plugin = "${pkgs.rnnoise-plugin.ladspa}/lib/ladspa/librnnoise_ladspa.so";
          label = "noise_suppressor_mono";
        }
      ];
      "capture.props" = {
        "node.name" = "capture.rnnoise.${name}";
        "node.passive" = true;
      }
      // lib.optionalAttrs (d.noiseSuppression.target != null) {
        "target.object" = d.noiseSuppression.target;
      };
      "playback.props" = {
        "node.name" = "rnnoise_source.${name}";
        "media.class" = "Audio/Source";
      }
      // lib.optionalAttrs (inputPriority name != null) {
        "priority.session" = inputPriority name;
      };
    };
  };

  alsaRules =
    lib.flatten (
      lib.mapAttrsToList (
        name: d:
        lib.optional (d.output != null && (d.outputProps != { } || outputPriority name != null)) {
          matches = match d.output;
          actions.update-props =
            d.outputProps
            // lib.optionalAttrs (outputPriority name != null) { "priority.session" = outputPriority name; };
        }
        ++ lib.optional (d.input != null && !d.noiseSuppression.enable && inputPriority name != null) {
          matches = match d.input;
          actions.update-props."priority.session" = inputPriority name;
        }
        # A noise-suppressed device is preferred through its filter source.
        ++ lib.optional (d.input != null && d.noiseSuppression.enable) {
          matches = match d.input;
          actions.update-props."priority.session" = rawInputPriority name;
        }
      ) enabledDevices
    )
    ++ lib.optional (cfg.hiddenNodes != [ ]) {
      matches = map (n: { "node.name" = n; }) cfg.hiddenNodes;
      actions.update-props."node.disabled" = true;
    };

  usesPriority = cfg.priority.outputs != [ ] || cfg.priority.inputs != [ ];

  deviceType = lib.types.submodule (
    { name, ... }:
    {
      options = {
        enable = lib.mkEnableOption "this device's rules" // {
          default = true;
        };
        output = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Regex for the node.name of its output (sink).";
        };
        input = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Regex for the node.name of its input (source).";
        };
        outputProps = lib.mkOption {
          type = json.type;
          default = { };
          example = {
            "audio.format" = "S32LE";
          };
          description = "Properties set on its output node, e.g. sample format.";
        };
        noiseSuppression = {
          enable = lib.mkEnableOption "an RNNoise noise-suppressed source for this device (NixOS only)";
          description = lib.mkOption {
            type = lib.types.str;
            default = "Noise Suppressed ${name}";
            description = "Name shown in audio selectors.";
          };
          target = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Exact node.name of this device's mic (see `wpctl status` /
              `pw-dump`). null records from whatever the default source is,
              which is rarely this device.
            '';
          };
        };
      };
    }
  );
in
{
  options.my.desktop.audio = {
    enable = lib.mkEnableOption "audio tweaks and easyeffects";

    devices = lib.mkOption {
      type = lib.types.attrsOf deviceType;
      default = { };
      description = "Audio devices, by a short name used in `priority`.";
    };

    priority = {
      outputs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [
          "jabra"
          "fiio-k5-pro"
        ];
        description = "Device names, preferred default output first.";
      };
      inputs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Device names, preferred default input first. A noise-suppressed device counts with its filter source.";
      };
    };

    hiddenNodes = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Exact node names to disable, so they don't clutter audio selectors.";
    };

    wireplumber.extraConfig = lib.mkOption {
      type = lib.types.attrsOf json.type;
      default = { };
      description = "Extra WirePlumber drop-ins (name without .conf -> content), for host-specific rules.";
    };
  };

  config = lib.mkIf cfg.enable {
    warnings = lib.mapAttrsToList (
      name: _:
      "my.desktop.audio.devices.${name}.noiseSuppression.target is not set: its noise-suppressed source records from the default source, not from ${name}."
    ) (lib.filterAttrs (_: d: d.noiseSuppression.target == null) noiseSuppressed);

    assertions = [
      {
        # The LADSPA plugin is loaded into the system's PipeWire process; on
        # other distros that mixes Nix' and the distro's C libraries.
        assertion = noiseSuppressed == { } || host.nixos;
        message = "my.desktop.audio: noiseSuppression only works on NixOS hosts.";
      }
      {
        assertion = lib.all (n: cfg.devices ? ${n}) (cfg.priority.outputs ++ cfg.priority.inputs);
        message = "my.desktop.audio.priority names a device not in my.desktop.audio.devices.";
      }
    ];

    my.desktop.audio.devices = {
      fiio-k5-pro = {
        output = lib.mkDefault "alsa_output.usb-GuangZhou_FiiO_Electronics_Co._Ltd_FiiO_K5_Pro-00.*";
        # S/PDIF out: 32-bit at 48 kHz.
        outputProps = lib.mkDefault {
          "audio.format" = "S32LE";
          "audio.rate" = 48000;
        };
      };
      jabra = {
        output = lib.mkDefault "alsa_output.*Jabra.*";
        input = lib.mkDefault "alsa_input.*Jabra.*";
      };
      c920 = {
        input = lib.mkDefault "alsa_input.*C920.*";
        noiseSuppression.description = lib.mkDefault "Noise Suppressed C920 Webcam Mic";
      };
    };

    xdg.configFile = {
      "pipewire/pipewire.conf.d/10-clock.conf".source = ./10-clock.conf;
      "wireplumber/wireplumber.conf.d/51-disable-suspension.conf".source = ./51-disable-suspension.conf;
    }
    // lib.optionalAttrs (alsaRules != [ ]) {
      "wireplumber/wireplumber.conf.d/52-devices.conf".source = json.generate "52-devices.conf" {
        "monitor.alsa.rules" = alsaRules;
      };
    }
    // lib.optionalAttrs usesPriority {
      # Priority only decides while nothing else does: don't let a default
      # picked by hand (GNOME settings, wpctl set-default) be restored.
      "wireplumber/wireplumber.conf.d/53-no-default-restore.conf".source =
        json.generate "53-no-default-restore.conf"
          {
            "wireplumber.settings" = {
              "node.restore-default-targets" = false;
              "node.stream.restore-target" = false;
            };
          };
    }
    // lib.optionalAttrs (noiseSuppressed != { }) {
      "pipewire/pipewire.conf.d/60-noise-suppression.conf".source =
        json.generate "60-noise-suppression.conf"
          {
            "context.modules" = lib.mapAttrsToList noiseSource noiseSuppressed;
          };
    }
    // lib.mapAttrs' (
      name: value:
      lib.nameValuePair "wireplumber/wireplumber.conf.d/${name}.conf" {
        source = json.generate "${name}.conf" value;
      }
    ) cfg.wireplumber.extraConfig;

    # Presets, IRs and rnnoise models in ~/.config/easyeffects stay user-managed.
    services.easyeffects.enable = true;
  };
}
