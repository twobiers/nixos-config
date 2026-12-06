# Overlays applied to every host's pkgs (see lib/default.nix).
{ inputs }:
{
  # Own packages from pkgs/ as pkgs.<name>.
  additions = final: _prev: import ../pkgs final;

  # Patch or override upstream packages here.
  modifications = final: prev: {
    # Upstream's prebuilt package (see the vicinae input in flake.nix).
    vicinae = inputs.vicinae.packages.${final.stdenv.hostPlatform.system}.default;

    # The desktop file says StartupWMClass=Element but the window's class is
    # "element", so GNOME shows a generic icon for the running app.
    element-desktop = prev.element-desktop.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        substituteInPlace $out/share/applications/element-desktop.desktop \
          --replace-fail "StartupWMClass=Element" "StartupWMClass=element"
      '';
    });

    # Shell completions, which the package doesn't install.
    kubectl-view-secret = prev.kubectl-view-secret.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.installShellFiles ];
      postInstall = (old.postInstall or "") + ''
        installShellCompletion --bash --name kubectl-view_secret.bash \
          <($out/bin/kubectl-view_secret completion bash)
        installShellCompletion --zsh --name _kubectl-view_secret \
          <($out/bin/kubectl-view_secret completion zsh)
      '';
    });
  };

  # Newer versions when stable is too old: pkgs.unstable.<name>.
  unstable = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };
}
