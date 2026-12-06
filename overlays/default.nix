# Overlays applied to every host's pkgs (see lib/default.nix).
{ inputs }:
{
  # Own packages from pkgs/ as pkgs.<name>.
  additions = final: _prev: import ../pkgs final;

  # Patch or override upstream packages here.
  modifications = final: prev: {
    # Upstream's prebuilt package (see the vicinae input in flake.nix).
    vicinae = inputs.vicinae.packages.${final.stdenv.hostPlatform.system}.default;

    # niri from git (see the niri input in flake.nix). Its git dependencies
    # are fetched with fixed hashes instead of upstream's builtins.fetchGit,
    # which goes through the user's git config (its https -> ssh rewrite
    # fails without an SSH agent). After `nix flake update niri`, a changed
    # Smithay rev fails the build with the new hash to put here.
    niri = (inputs.niri.overlays.default final prev).niri.overrideAttrs {
      cargoDeps = final.rustPlatform.importCargoLock {
        lockFile = "${inputs.niri}/Cargo.lock";
        outputHashes."smithay-0.7.0" = "sha256-Yn7oLcMYLdve2COfYBKyr9zYMvGZBdgPeED2oWM4Vpg=";
      };
    };

    # The desktop file says StartupWMClass=Element but the window's class is
    # "element", so GNOME shows a generic icon for the running app. Only the
    # desktop file is replaced, so Element itself still comes from the cache.
    element-desktop = final.symlinkJoin {
      inherit (prev.element-desktop) name meta passthru;
      paths = [ prev.element-desktop ];
      postBuild = ''
        f=share/applications/element-desktop.desktop
        rm $out/$f
        substitute ${prev.element-desktop}/$f $out/$f \
          --replace-fail "StartupWMClass=Element" "StartupWMClass=element"
      '';
    };
  };

  # Newer versions when stable is too old: pkgs.unstable.<name>.
  unstable = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };
}
