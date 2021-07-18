{ pkgs, ... }:

{
  users.users.tobi = {
    isNormalUser = true;
    uid = 1000;
    home = "/home/tobi";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    createHome = true;
    initialHashedPassword = "$6$Kd3h2XBv$MBxvibpMGhH9Lq0ZbYawVV0Wp2Gt9Q/vTDhexZdoiZXH1F0Z4PugucW0qdooRFKYgGn5UeJ5hgqh6M5mLffnW/";
  };

  security.sudo.wheelNeedsPassword = false;
}
