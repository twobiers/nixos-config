{ pkgs, ... }:
{
  imports = [
    "${fetchTarball "https://github.com/msteen/nixos-vscode-server/tarball/master"}/modules/vscode-server/home.nix"
  ];

  services.vscode-server.enable = true;
  programs.vscode = {
      enable = true;
      extensions = pkgs.vscode-utils.extensionsFromVscodeMarketplace [
          {
            name = "nix-ide";
            publisher = "jnoortheen";
            version = "0.1.16";
            sha256 = "04ky1mzyjjr1mrwv3sxz4mgjcq5ylh6n01lvhb19h3fmwafkdxbp";
        }
      ];
  };
}