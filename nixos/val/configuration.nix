{
  modulesPath,
  lib,
  pkgs,
  ...
} @ args:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    ./disk-config.nix
    ../git.nix
    ../fish.nix
    ../neovim.nix
    ../python.nix
    ../rust.nix
    #../alloy.nix
  ];
  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };
  boot.kernelParams = [
    # Check this actually works
    "hugepagesz=1G"
    "hugepages=4"
    "default_hugepagesz=2M"
    "transparent_hugepage=always" # or madvise / never
  ];

  boot.kernel.sysctl = {
    # Increase number of allowed open file descriptors
    "fs.nr_open" = 2000000;

    # Allow a group to use SysV shared-memory huge pages
    "vm.hugetlb_shm_group" = 1001; # gid of the group
    # Increase memory mapped files limit
    "vm.max_map_count" = 2000000;

    # Maximum buffer an application can request via SO_RCVBUF / SO_SNDBUF
    "net.core.rmem_max" = 134217728;
    "net.core.wmem_max" = 134217728;
  };

  # Allow locking memory (many apps need this)
  security.pam.loginLimits = [
    { domain = "*"; type = "soft"; item = "nofile"; value = "2000000"; }
    { domain = "*"; type = "hard"; item = "nofile"; value = "2000000"; }
    { domain = "*"; type = "soft"; item = "memlock"; value = "unlimited"; }
    { domain = "*"; type = "hard"; item = "memlock"; value = "unlimited"; }
  ];

  services.logrotate.settings = {
    "/data2/agave-validator.log" = {
      frequency = "daily"; # hourly, daily, weekly, monthly, yearly
      rotate = 7; # keep 7 old logs
      compress = true;
      delaycompress = true; # leave the newest rotated log uncompressed
      missingok = true;
      notifempty = true;
      su = "val val"; # user and group (needed if the dir isn't root-owned)
    };
  };

  systemd.services.val = {
    description = "Solana Validator";

    enable = true;
    after = [ "network.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    unitConfig.StartLimitIntervalSec = 0;

    serviceConfig = {
        Type = "simple";
        User = "val";
        Group = "val";
        Restart = "no";
        LimitNOFILE = 2000000;
        LimitNPROC = 2000000;
        LimitCORE = "infinity";
        LimitMEMLOCK = 2000000000;
        ExecStart = ''/home/val/scripts/validator.sh'';
        ExecStop = ''/home/val/active-release/bin/agave-validator exit --skip-health-check --max-delinquent-stake 5 --min-idle-time 15'';
        AmbientCapabilities = "CAP_NET_RAW CAP_NET_ADMIN CAP_BPF CAP_PERFMON";
        CapabilityBoundingSet = "CAP_NET_RAW CAP_NET_ADMIN CAP_BPF CAP_PERFMON";
    };
  };

  users.users.root.openssh.authorizedKeys.keys =
  [
    # change this to your ssh key
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMJDIKoCiMidRu/EBXGxvZPE3VLDxHMuaAbiwp8AQyQk jon@is-that-rye"
  ];

  users = {
    mutableUsers = true;
    users.jon = {
      isNormalUser = true;
      createHome = true;
      group = "users";
      extraGroups = [ "wheel" "val" ];
      shell = "/run/current-system/sw/bin/fish";
      initialHashedPassword = "$6$bduI6eg7lcAi7lzN$kSc2GbzsXbfN7JCSfNteGddhX/ZE1J.CXQZdEkQ5uO8BoCyDOrCGfAidByQlc2cFgJ2o4yKjPnBxXKMNtqN/F1";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMJDIKoCiMidRu/EBXGxvZPE3VLDxHMuaAbiwp8AQyQk jon@is-that-rye"
      ];
    };
    users.val = {
      isNormalUser = true;
      createHome = true;
      group = "users";
      shell = "/run/current-system/sw/bin/fish";
    };
  };

  networking = {
    hostName = "iggy-testnet";
    firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
      allowedUDPPorts = [ 22 ];
      allowedTCPPortRanges = [
        { from = 8000; to = 10000; }
      ];
      allowedUDPPortRanges = [
        { from = 8000; to = 10000; }
      ];
    };
  };

  environment.systemPackages = map lib.lowPrio [
    pkgs.curl
    pkgs.gitMinimal
    pkgs.at
    pkgs.grafana-alloy
  ];

  services.openssh.enable = true;

  system.stateVersion = "26.05";
}
