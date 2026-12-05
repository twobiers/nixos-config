# Helpers that turn the host registry (hosts/default.nix) into flake outputs.
{ inputs }:
let
  inherit (inputs.nixpkgs) lib;

  mkPkgs =
    system:
    import inputs.nixpkgs {
      inherit system;
      overlays = builtins.attrValues (import ../overlays { inherit inputs; });
      config.allowUnfree = true;
    };

  # Every host gets the common profile, its context profile (personal/work)
  # and form-factor profile (desktop/laptop/headless), plus any extraProfiles.
  profilesOf =
    host:
    [
      "common"
      host.context
      host.formFactor
    ]
    ++ (host.extraProfiles or [ ]);

  # Collect profiles/<name>/<kind>.nix for each profile, skipping missing ones.
  profileModules =
    kind: host:
    lib.pipe (profilesOf host) [
      (map (p: ../profiles/${p}/${kind}.nix))
      (builtins.filter builtins.pathExists)
    ];

  # Everything Home Manager needs for a host, shared by standalone and NixOS setups.
  homeModules =
    host:
    [
      inputs.sops-nix.homeManagerModules.sops
      ../modules/home
      ../hosts/${host.name}/home.nix
    ]
    ++ profileModules "home" host;

  withName = lib.mapAttrs (name: host: host // { inherit name; });

  specialArgsFor = host: {
    inherit inputs host;
  };

  mkHome =
    host:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = mkPkgs host.system;
      extraSpecialArgs = specialArgsFor host;
      modules = homeModules host;
    };

  mkNixos =
    host:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = specialArgsFor host;
      modules = [
        { nixpkgs.pkgs = mkPkgs host.system; }
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        ../modules/nixos
        ../hosts/${host.name}
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "hm-backup";
            extraSpecialArgs = specialArgsFor host;
            users.${host.user}.imports = homeModules host;
          };
        }
      ]
      ++ profileModules "nixos" host;
    };
in
{
  inherit mkPkgs;

  mkHomeConfigurations =
    hosts:
    lib.mapAttrs' (_: host: lib.nameValuePair "${host.user}@${host.name}" (mkHome host)) (
      lib.filterAttrs (_: h: !h.nixos) (withName hosts)
    );

  mkNixosConfigurations =
    hosts: lib.mapAttrs (_: mkNixos) (lib.filterAttrs (_: h: h.nixos) (withName hosts));

  mkChecks =
    system: self:
    let
      onSystem = lib.filterAttrs (_: c: c.pkgs.stdenv.hostPlatform.system == system);
    in
    lib.mapAttrs' (n: c: lib.nameValuePair "home-${n}" c.activationPackage) (
      onSystem self.homeConfigurations
    )
    // lib.mapAttrs' (n: c: lib.nameValuePair "nixos-${n}" c.config.system.build.toplevel) (
      onSystem self.nixosConfigurations
    );
}
