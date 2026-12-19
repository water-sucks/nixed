{modulesPath, ...}: {
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"
  ];

  boot = {
    loader = {
      efi.efiSysMountPoint = "/boot/efi";
      grub = {
        enable = true;
        device = "/dev/vda";
      };
      timeout = 1;
    };

    initrd = {
      availableKernelModules = [
        "ahci"
        "xhci_pci"
        "sr_mod"
      ];
      kernelModules = [];
    };
    kernelModules = [
      "tcp_bbr"
      "sch_fq"
      "nf_conntrack"
    ];
    extraModulePackages = [];

    kernel.sysctl = {
      # High swappiness is ideal with zram
      # since RAM-to-RAM compression is fast
      "vm.swappiness" = 100;
      # Disable swap read-ahead (zram is
      # non-rotational, so reading 1 page
      # is comparatively faster)
      "vm.page-cluster" = 0;

      # Flush dirty filesystem pages early
      # to prevent sudden RAM spikes during
      # writes
      "vm.dirty_background_ratio" = 5;
      "vm.dirty_ratio" = 10;

      # Prefer keeping directory/inode caches
      # slightly longer than default (100) for
      # Docker/Traefik
      "vm.vfs_cache_pressure" = 75;

      # Reserve ~32 MB of free RAM so kernel
      # network interrupts (WireGuard) never
      # starve
      "vm.min_free_kbytes" = 32768;

      # Allow packet forwarding
      "net.ipv4.ip_forward" = 1;
      "net.ipv6.conf.all.forwarding" = 1;

      # Smarter congestion control + latency scheduling
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";

      # Prevents video streaming chunks from bloating send
      # buffers & starving OTLP/web requests
      "net.ipv4.tcp_notsent_lowat" = 16 * 1024;

      # Memory-Bounded Socket Buffers, tuned for 2 GB RAM
      # 4 MB max per socket is plenty for ~300+ Mbps at
      # 100ms RTT without risking OOM
      "net.core.rmem_max" = 4 * 1024 * 1024;
      "net.core.wmem_max" = 4 * 1024 * 1024;
      "net.ipv4.tcp_rmem" = "4096 87380 4194304";
      "net.ipv4.tcp_wmem" = "4096 65536 4194304";
      # Hard global cap on total TCP memory (in 4 KB
      # pages: ~192/~256/~384 MB low/pressure/max)
      "net.ipv4.tcp_mem" = "49152 65536 98304";

      # UDP Buffers for WireGuard tunnels + HTTP/3 QUIC
      "net.core.rmem_default" = 256 * 1024;
      "net.core.wmem_default" = 256 * 1024;
      "net.ipv4.udp_rmem_min" = 16 * 1024;
      "net.ipv4.udp_wmem_min" = 16 * 1024;

      # Connection tracking + handling burst traffic
      # 65536 entries uses ~20 MB RAM; prevents drops
      # during telemetry spikes
      "net.netfilter.nf_conntrack_max" = 65536;
      # Reclaim idle connections faster (2h vs 5d default)
      "net.netfilter.nf_conntrack_tcp_timeout_established" = 7200;
      "net.core.somaxconn" = 2048;
      "net.core.netdev_max_backlog" = 4096;
      "net.ipv4.tcp_max_syn_backlog" = 4096;
      "net.ipv4.tcp_tw_reuse" = 1;
      "net.ipv4.tcp_fin_timeout" = 15;

      # Prevents blackholed Jellyfin/OTLP packets
      # over WireGuard's 1420 MTU
      "net.ipv4.tcp_mtu_probing" = 1;
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  disko.devices = {
    disk.main = {
      device = "/dev/vda";
      type = "disk";
      content = {
        type = "table";
        format = "gpt";
        partitions = [
          # BIOS boot partition
          {
            size = "1M";
            type = "EF02";
            attributes = [0];
          }
          {
            name = "NixOS";
            start = "1M";
            end = "100%";
            bootable = true;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          }
        ];
      };
    };
  };

  systemd.services.traefik.serviceConfig = {
    Environment = ["GOMEMLIMIT=400MiB"];
    MemoryHigh = "450M";
    MemoryMax = "550M";
  };

  systemd.services.gerbil.serviceConfig = {
    Environment = ["GOMEMLIMIT=150MiB"];
    MemoryHigh = "180M";
    MemoryMax = "250M";
  };

  systemd.services.pangolin.serviceConfig = {
    Environment = ["NODE_OPTIONS=--max-old-space-size=384"];
    MemoryHigh = "450M";
    MemoryMax = "550M";
  };
}
