{ lib, config, pkgs, ...}:

{
  config = {
    networking.firewall.allowedTCPPorts = [ 445 139 ];
    networking.firewall.allowedUDPPorts = [ 137 138 ];

    environment.systemPackages = with pkgs; [
      cifs-utils
    ];

    services.samba-wsdd = {
      enable = true;
      discovery = true;
    };
    services.samba = {
      enable = true;
      securityType = "user";
      extraConfig = ''
        workgroup = WORKGROUP
        server string = nixos
        netbios name = nixos
        smb encrypt = required
        allow insecure wide links = yes 
      '';
      shares = {
        homes = {
          browsable = "no";
          "read only" = "no";
          "guest ok" = "no";
          comment = "Home Shares";
          "follow symlinks" = "yes";
          "wide links" = "yes";
        };
      };
    };    
  };
}
