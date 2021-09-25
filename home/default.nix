{ config, lib, pkgs, ... }:
let
  home-manager = builtins.fetchGit {
    url = "https://github.com/rycee/home-manager.git";
    ref = "release-21.05";    
  };

  tobiFolder = ./tobi;
  tobiToImport = name: value: tobiFolder + ("/" + name);
  filterCaches = key: value: value == "regular" && lib.hasSuffix ".nix" key;
in
{
  imports = [
    "${home-manager}/nixos"
  ];

  config = {
    nixpkgs.config = import ./nixpkgs-config.nix;
    home-manager.useGlobalPkgs = true;
    
    home-manager.users.tobi = { ... }: {
      imports = lib.mapAttrsToList tobiToImport (lib.filterAttrs filterCaches (builtins.readDir tobiFolder));
      config = {
        xdg.configFile."nixpkgs/config.nix".source = ./nixpkgs-config.nix;
      };
    };
  };
}
