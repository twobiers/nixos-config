# Overlays applied to every host's pkgs (see lib/default.nix).
{ inputs }:
{
  # Own packages from pkgs/ as pkgs.<name>.
  additions = final: _prev: import ../pkgs final;

  # Patch or override upstream packages here.
  modifications = _final: _prev: { };

  # Newer versions when stable is too old: pkgs.unstable.<name>.
  unstable = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };
}
