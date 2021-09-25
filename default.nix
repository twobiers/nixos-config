
{ pkgs, config, lib, ... }:
let
  # Import all modules
  modulesFolder = ./module;
  modulesToImport = name: value: modulesFolder + ("/" + name);
  filterCaches = key: value: value == "regular" && lib.hasSuffix ".nix" key;
  modules = lib.mapAttrsToList modulesToImport (lib.filterAttrs filterCaches (builtins.readDir modulesFolder));

  # Add hardcoded
  imports = modules ++ [
    ./home
  ];
in
{
  inherit imports;

  config = {
    module = {
      kde.enable = false;
      barrier.enable = true;
      samba.enable = true;
      vscode.enable = true;
      yubikey.enable = true;
    };
  };
}