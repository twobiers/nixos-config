{ pkgs, ... }:

{
  config = {
    users.users.tobi = {
      isNormalUser = true;
      uid = 1000;
      home = "/home/tobi";
      extraGroups = [
        "wheel"
        "networkmanager"
        "docker"
        "audio"
        "video"
      ];
      createHome = true;
      description = "Tobias Hund";
      initialHashedPassword = "$6$Kd3h2XBv$MBxvibpMGhH9Lq0ZbYawVV0Wp2Gt9Q/vTDhexZdoiZXH1F0Z4PugucW0qdooRFKYgGn5UeJ5hgqh6M5mLffnW/";
      openssh.authorizedKeys.keys = [ "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCm+1wXQOnTt9u9r7aYr0V569U1uIap2DDnJZBSiwqDGdFiN9MPAubBVEwWC6y7B7MVVFhWKYpxwJ9oiVRCrsabEtKOZms7T9gkr2fFMTLByPDSzaZ0wNwiBiDgCUV13uWGTeMjnG0BiBNg6NTvTF5d39rjyyzQxdewnP7YLawnWvJH7vxEL2Q/3Zar1tEmOorlMfg5yhX3ABFhQ6RJObIbjjmSUfxl6Xwl5eLL05LLgjhh/3u+SWtEVWuq9Ktu/bJafZBXtn+cz3V4/9Su6JbTDeVI6tUgM1F5eCu1yvPld8dgx3UYUupMuZFa4qShUk8ycRKMU6I8LeDx4+E22/wvt5g6WKUfu1It8P26Vk3VKgZ5sIbip0ayi/fIvoud4DzeVCe14pGVIvwuwNrbQdW7eVey2NIuSuK/porOMjwV+1jRIp2/wTQ6IoTrlRySyCHOo9Y/lpC0UGMXlGT475pHoft3t4gbvO+bNlEPh7wOcSz9f3n4jno2kW5iIdP4OpG2YHhy5FMhDyPieqoB2YD+rBgJz3w5xvcdNKZ/LEFpYrz6H8g2r7fTAbjPewfeVUbmxu2MMKhld815L8Knqans5dp2yoM/j53n7e1XtxlQBbS/jkWiPaBkdyoa59lTPekQgLwbv6KayblnKVdlc1cQQbXqVUB1Oyeg4BrDDyHS4w== openpgp:0xD865EE79" ];
      shell = pkgs.zsh;
    };

    security.sudo.wheelNeedsPassword = false;
  };
}
