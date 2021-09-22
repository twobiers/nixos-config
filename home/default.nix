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
#    "${fetchTarball "https://github.com/msteen/nixos-vscode-server/tarball/master"}/modules/vscode-server/home.nix"
  ];

  nixpkgs.config.allowUnfree = true;
  home-manager.useGlobalPkgs = true;
#  services.vscode-server.enable = true;
  
  home-manager.users.tobi = { ... }: {
    imports = lib.mapAttrsToList tobiToImport (lib.filterAttrs filterCaches (builtins.readDir tobiFolder));
  };
}
