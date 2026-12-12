{
  modulesPath,
  lib,
  pkgs,
  extraDisks ? false,
  ...
}:
let
  configs = pkgs.fetchFromGitHub {
    owner = "joncinque";
    repo = "personal-configs";
    rev = "ede699a6e1857b99b18e927fdfcda6e67bddee43";
    hash = "sha256-xj/k1tx0cLIdQUQEUp3kqMKl7E+Ht7551EdfDqwKpbE=";
  };
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    ./disk-config.nix
    ./alloy.nix
    ../git.nix
    ../fish.nix
    ../neovim.nix
    ../python.nix
    ../rust.nix
  ];
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    devices = lib.mkForce [ ]; # needed for --vm-test
    mirroredBoots = [
      { path = "/boot";  devices = [ "nodev" ]; }
    ] ++ lib.optional extraDisks { path = "/boot2"; devices = [ "nodev" ]; };
  };
  boot.loader.efi.canTouchEfiVariables = true;
  # Raid was causing issues
  #boot.swraid = {
    #enable = true;
    #mdadmConf = "MAILADDR root";
  #};
  boot.kernelParams = [
    # Check this actually works
    "hugepagesz=1G"
    "hugepages=1024"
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
    "vm.nr_hugepages" = 1024;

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
      su = "val shared"; # user and group (needed if the dir isn't root-owned)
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
        Group = "shared";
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
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMJDIKoCiMidRu/EBXGxvZPE3VLDxHMuaAbiwp8AQyQk jon@is-that-rye"
  ];

  users = {
    mutableUsers = true;
    users.jon = {
      isNormalUser = true;
      createHome = true;
      group = "users";
      extraGroups = [ "wheel" "shared" ];
      shell = "/run/current-system/sw/bin/fish";
      initialHashedPassword = "$6$bduI6eg7lcAi7lzN$kSc2GbzsXbfN7JCSfNteGddhX/ZE1J.CXQZdEkQ5uO8BoCyDOrCGfAidByQlc2cFgJ2o4yKjPnBxXKMNtqN/F1";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMJDIKoCiMidRu/EBXGxvZPE3VLDxHMuaAbiwp8AQyQk jon@is-that-rye"
      ];
    };
    users.val = {
      isNormalUser = true;
      createHome = true;
      group = "shared";
      shell = "/run/current-system/sw/bin/fish";
      homeMode = "2770"; # writable by shared members
    };
    groups.shared.gid = 1001;
  };

  # Copy files to users
  systemd.tmpfiles.rules = [
    "C /home/val/scripts 0755 val shared - ${configs}/val"
  ];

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

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "jon" ];
    };
  };

  system.stateVersion = "26.11";
# TODO AFTER
# * Add GCLOUD_RW_API_KEY to /var/lib/secrets/alloy.env
# * Build validator from nixpkgs, link to `/home/val/active-release`
# * Copy and link keys
}
