# Containers and VMs: Podman, Docker (the real daemon) and libvirt/virt-manager.
# Podman and Docker can run side by side; `docker` is then the real Docker CLI.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.virtualisation;
in
{
  options.my.virtualisation = {
    podman = {
      enable = lib.mkEnableOption "rootful Podman";
      dockerCompat = lib.mkEnableOption "a `docker` alias for podman (only without my.virtualisation.docker)";
    };
    docker.enable = lib.mkEnableOption "the Docker daemon";
    libvirt.enable = lib.mkEnableOption "libvirt + virt-manager (with software TPM and SPICE USB)";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.podman.enable {
      assertions = [
        {
          assertion = !(cfg.podman.dockerCompat && cfg.docker.enable);
          message = "my.virtualisation.podman.dockerCompat conflicts with my.virtualisation.docker.";
        }
      ];

      virtualisation.containers.enable = true;
      virtualisation.podman = {
        enable = true;
        inherit (cfg.podman) dockerCompat;
        defaultNetwork.settings.dns_enabled = true;
      };

      virtualisation.containers.containersConf.settings = {
        containers.pids_limit = 16384; # some (work) container workloads need many PIDs
        engine.helper_binaries_dir = [
          "${pkgs.netavark}/bin"
          "${pkgs.aardvark-dns}/bin"
          "${pkgs.gvproxy}/bin"
          "${pkgs.podman}/libexec/podman"
        ];
      };

      environment.systemPackages = with pkgs; [
        dive
        docker-compose
        podman-tui
        # podman machine
        aardvark-dns
        gvproxy
        netavark
        passt
        qemu
        virtiofsd
      ];
    })

    (lib.mkIf cfg.docker.enable {
      virtualisation.docker = {
        enable = true;
        autoPrune.enable = true;
        extraOptions = lib.mkIf config.networking.nftables.enable "--iptables=false --firewall-backend=nftables";
      };
      users.users.${host.user}.extraGroups = [ "docker" ];
      environment.systemPackages = with pkgs; [
        dive
        docker-compose
      ];
    })

    (lib.mkIf cfg.libvirt.enable {
      programs.virt-manager.enable = true;
      virtualisation.libvirtd = {
        enable = true;
        qemu.swtpm.enable = true;
      };
      virtualisation.spiceUSBRedirection.enable = true;
      boot.kernelModules = [
        "9p"
        "9pnet_virtio"
      ];
      environment.systemPackages = [ pkgs.swtpm ];

      # swtpm_setup runs as tss and keeps its local CA state here.
      systemd.tmpfiles.settings."10-swtpm-localca"."/var/lib/swtpm-localca".d = {
        user = "tss";
        group = "tss";
        mode = "0750";
      };

      users.users.${host.user}.extraGroups = [ "libvirtd" ];
    })
  ];
}
