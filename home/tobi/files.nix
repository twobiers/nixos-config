{ config, lib, ...}:

let 
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  home.file."Repositories/nixos-config".source = link "/etc/nixos";
}
