# VS Code: settings baseline + extensions.
#
# Settings: Home Manager only merges a baseline into the live config, so
# settings stay editable in VS Code (a Nix-managed read-only settings.json
# would break the settings UI). Settings and keybindings removed from the
# baseline are removed again (the last applied baseline is kept in
# $XDG_STATE_HOME). See vscode-sync.py for the merge rules.
#
# VS Code itself: from nixpkgs on NixOS. On other distros it comes from
# Microsoft's apt repo, because a Nix-built Electron app is blocked there by
# AppArmor's unprivileged-userns restriction (Ubuntu 24.04+), and only
# /usr/share/code has a profile that allows it.
#
# Extensions: installed from the marketplace by VS Code's own CLI on switch,
# so they auto-update and always match the editor version. Extensions removed
# from the list are uninstalled (the last managed list is kept in
# $XDG_STATE_HOME); extensions added by hand are left alone.
{
  config,
  lib,
  pkgs,
  host,
  ...
}:
let
  cfg = config.my.vscode;

  baseline = pkgs.runCommand "vscode-baseline" { } ''
    mkdir $out
    cp ${./settings.json} $out/settings.json
    cp ${./keybindings.json} $out/keybindings.json
  '';
  target = "${config.xdg.configHome}/Code/User";
  syncState = "${config.xdg.stateHome}/vscode-sync";

  # Same merge on demand: `vscode-sync --dry-run` shows what a switch would change.
  vscode-sync = pkgs.writeShellScriptBin "vscode-sync" ''
    exec ${lib.getExe pkgs.python3} ${./vscode-sync.py} ${baseline} ${target} ${syncState} "$@"
  '';

  stateFile = "${config.xdg.stateHome}/vscode-extensions-sync/managed";

  # `vscode-extensions-sync [--dry-run]` installs what in the list is missing and
  # uninstalls what an earlier run managed but the list no longer has.
  vscode-extensions-sync = pkgs.writeShellScriptBin "vscode-extensions-sync" ''
    set -u
    code=""
    for c in ${
      lib.escapeShellArgs (lib.optional (cfg.package != null) (lib.getExe cfg.package))
    } /usr/bin/code /snap/bin/code; do
      [ -x "$c" ] && { code=$c; break; }
    done
    if [ -z "$code" ]; then
      echo "vscode-extensions-sync: VS Code not found, skipping" >&2
      exit 0
    fi

    dry=0
    [ "''${1:-}" = "--dry-run" ] && dry=1

    # What the last run managed: dropped from the list since then => uninstall.
    state=${lib.escapeShellArg stateFile}
    wanted=$(printf '%s\n' ${
      lib.escapeShellArgs (cfg.extensions ++ cfg.extraExtensions)
    } | tr '[:upper:]' '[:lower:]' | sort -u)
    previous=$([ -f "$state" ] && sort -u "$state")
    installed=$("$code" --list-extensions | tr '[:upper:]' '[:lower:]' | sort -u)

    missing=$(comm -23 <(echo "$wanted") <(echo "$installed") | sed '/^$/d')
    dropped=$(comm -23 <(echo "$previous") <(echo "$wanted") | comm -12 - <(echo "$installed") | sed '/^$/d')

    if [ -z "$missing$dropped" ]; then
      echo "vscode-extensions-sync: extensions up to date"
    else
      [ -n "$missing" ] && echo "vscode-extensions-sync: install:" $missing
      [ -n "$dropped" ] && echo "vscode-extensions-sync: uninstall:" $dropped
    fi
    [ $dry -eq 1 ] && exit 0

    # One extension per call: VS Code aborts a whole batch on the first
    # incompatible extension. A failed install is retried on the next switch;
    # a failed uninstall stays in the state file so it is retried too.
    failed=()
    keep=()
    for ext in $missing; do
      "$code" --install-extension "$ext" >/dev/null 2>&1 || failed+=("install $ext")
    done
    for ext in $dropped; do
      "$code" --uninstall-extension "$ext" >/dev/null 2>&1 || { failed+=("uninstall $ext"); keep+=("$ext"); }
    done

    mkdir -p "$(dirname "$state")"
    { echo "$wanted"; [ ''${#keep[@]} -gt 0 ] && printf '%s\n' "''${keep[@]}"; } | sed '/^$/d' > "$state"

    if [ ''${#failed[@]} -gt 0 ]; then
      printf 'vscode-extensions-sync: failed: %s\n' "''${failed[@]}" >&2
      echo "vscode-extensions-sync: see \`$code --install-extension <id>\` for the reason" >&2
      exit 1
    fi
  '';
in
{
  options.my.vscode = {
    enable = lib.mkEnableOption "VS Code (settings baseline + extensions)";

    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = if host.nixos then pkgs.vscode else null;
      defaultText = lib.literalExpression "if host.nixos then pkgs.vscode else null";
      description = "VS Code package to install; null uses the one from the distro (/usr/bin/code).";
    };

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "Marketplace IDs (publisher.name) to install. Setting this replaces the list; use extraExtensions to add to it.";
      default = [
        # General
        "usernamehw.errorlens"
        "pflannery.vscode-versionlens"
        "yzhang.markdown-all-in-one"
        "timonwong.shellcheck"

        # Go
        "golang.go"

        # Java (the pack brings redhat.java, debug, test, maven, gradle, dependency)
        "vscjava.vscode-java-pack"
        "mnxn.jvm-bytecode-viewer"

        # Nix
        "jnoortheen.nix-ide"

        # Python
        "ms-python.python"
        "charliermarsh.ruff"

        # YAML / Kubernetes / Ansible
        "redhat.vscode-yaml"
        "ms-kubernetes-tools.vscode-kubernetes-tools"
        "redhat.ansible"

        # Containers / remote
        "docker.docker"
        "ms-azuretools.vscode-containers"
        "ms-vscode-remote.remote-containers"
        "ms-vscode-remote.remote-ssh"

        # just
        "nefrob.vscode-just-syntax"
      ];
    };

    extraExtensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "More marketplace IDs, added to `extensions` (for profiles and hosts).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      vscode-sync
      vscode-extensions-sync
      # settings.json uses these for Nix (nix-ide).
      pkgs.nixd
      pkgs.nixfmt
    ]
    ++ lib.optional (cfg.package != null) cfg.package;

    home.activation.vscodeSync = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${lib.getExe vscode-sync} || warnEcho "vscode-sync failed"
    '';

    # Keyring: VS Code picks its secret store from XDG_CURRENT_DESKTOP and
    # doesn't know niri, so it finds none and complains. Point it at the
    # Secret Service (gnome-keyring). argv.json is JSONC that VS Code also
    # writes to (crash-reporter-id), so the key is only added if missing.
    home.activation.vscodeArgv = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      argv="$HOME/.vscode/argv.json"
      if [ ! -s "$argv" ]; then
        run mkdir -p "$HOME/.vscode"
        run sh -c 'printf "{\n\t\"password-store\": \"gnome-libsecret\"\n}\n" > "$1"' _ "$argv"
      elif ! grep -q '"password-store"' "$argv"; then
        run ${lib.getExe pkgs.gnused} -i '0,/^{/s//{\n\t"password-store": "gnome-libsecret",/' "$argv"
      fi
    '';

    # Needs the network; a failure here must not abort the switch. Only in a
    # user session: on NixOS, Home Manager also activates at boot, before
    # login and possibly before the network is up.
    home.activation.vscodeExtensions = lib.hm.dag.entryAfter [ "vscodeSync" ] ''
      case "$(${config.systemd.user.systemctlPath} --user is-system-running 2>/dev/null || true)" in
        running | degraded)
          run ${lib.getExe vscode-extensions-sync} || warnEcho "vscode-extensions-sync failed"
          ;;
        *) verboseEcho "vscode-extensions-sync: no user session, skipped" ;;
      esac
    '';
  };
}
