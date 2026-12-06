{
  description = "tobi's NixOS + Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Non-flake sources: pinned in flake.lock, updated with `nix flake update`.
    nano-syntax-highlighting = {
      url = "github:galenguyer/nano-syntax-highlighting";
      flake = false;
    };

    ls-colors = {
      url = "github:trapd00r/LS_COLORS";
      flake = false;
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # niri from git (overlays/default.nix): the release after 26.04 brings
    # binds on a modifier tap (Super alone opens the launcher). Built locally,
    # against our nixpkgs so niri's mesa matches the system's. Ubuntu uses the
    # PPA's niri-git (ubuntu/apt-packages.txt); keep both near the same commit.
    # Back to nixpkgs' niri once it has a release with that.
    niri = {
      url = "github:niri-wm/niri";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DMS plugins (modules/home/desktop/dms.nix), e.g. Quick Capture.
    dms-plugins = {
      url = "github:hthienloc/dms-plugins";
      flake = false;
    };

    # vicinae launcher from upstream: nixpkgs lags behind. No `follows`: built
    # against its own nixpkgs, so its binary cache (below) has it.
    vicinae.url = "github:vicinaehq/vicinae";
  };

  # Used only when the user is trusted (NixOS hosts set it system-wide in
  # modules/nixos/core.nix). Ubuntu: add both to /etc/nix/nix.conf as
  # extra-substituters / extra-trusted-public-keys, or vicinae builds locally.
  nixConfig = {
    extra-substituters = [ "https://vicinae.cachix.org" ];
    extra-trusted-public-keys = [
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
    ];
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      myLib = import ./lib { inherit inputs; };
      hosts = import ./hosts;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (myLib.mkPkgs system));
    in
    {
      # `home-manager switch --flake .` / `nh home switch .` pick "$USER@$HOST" automatically.
      homeConfigurations = myLib.mkHomeConfigurations hosts;
      # `nixos-rebuild switch --flake .` / `nh os switch .` pick "$HOST" automatically.
      nixosConfigurations = myLib.mkNixosConfigurations hosts;

      overlays = import ./overlays { inherit inputs; };
      packages = forAllSystems (pkgs: import ./pkgs pkgs);
      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            age
            just
            nh
            nixd
            nixfmt-tree
            sops
            ssh-to-age
          ];
        };
      });

      # `nix flake check` builds every host that matches the current system.
      checks = forAllSystems (pkgs: myLib.mkChecks pkgs.stdenv.hostPlatform.system self);
    };
}
