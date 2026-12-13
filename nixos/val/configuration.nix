{
  modulesPath,
  lib,
  pkgs,
  disks ? "",
  ...
}:
let
  configs = pkgs.fetchFromGitHub {
    owner = "joncinque";
    repo = "personal-configs";
    rev = "0e2cbb676d09f7f088d88c6af47f3aafa762cddd";
    hash = "sha256-XXVnSWjNDGZBJvOM3QyJl2OkApbXvj+M4I4LWNtQ2Ro=";
  };
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    (if (disks == "mid") then ./disk-config-mid.nix else ./disk-config.nix)
    ./alloy.nix
    ../git.nix
    ../fish.nix
    ../neovim.nix
    ../python.nix
    ../rust.nix
  ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    # Check this actually works
    "hugepagesz=2M"
    "hugepages=64"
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
    path = [ pkgs.bash ];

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
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE550woyUvCwjk+p8GPc5pdgEGorqqcbMJsd8j/gYbcn jon@lisan-al-coding"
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

  systemd.tmpfiles.rules = [
    # Copy files to users
    "C /home/val/scripts 0775 val shared - ${configs}/val"
    # Useful link for main user
    "L+ /home/jon/active-release  -  -  -  -  /home/val/active-release"
  ] ++ lib.optionals (disks == "all") [
    # Setup dir rules
    "z /other 2775 val shared -"
    "A+ /other - - - - d:g:shared:rwX,g:shared:rwX"
    "z /data 2775 val shared -"
    "A+ /data - - - - d:g:shared:rwX,g:shared:rwX"
    "z /data2 2775 val shared -"
    "A+ /data2 - - - - d:g:shared:rwX,g:shared:rwX"
    "z /ledger 2775 val shared -"
    "A+ /ledger - - - - d:g:shared:rwX,g:shared:rwX"
    "z /accounts 2775 val shared -"
    "A+ /accounts - - - - d:g:shared:rwX,g:shared:rwX"
  ] ++ lib.optionals (disks == "mid") [
    # Setup dir rules
    "z /data2 2775 val shared -"
    "A+ /data2 - - - - d:g:shared:rwX,g:shared:rwX"
    "z /ledger 2775 val shared -"
    "A+ /ledger - - - - d:g:shared:rwX,g:shared:rwX"
  ];

  networking = {
    hostName = "iggy-testnet-mid";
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
# * Add GCLOUD_RW_API_KEY to /var/lib/secrets/alloy.env and restart
# * Checkout this repo to do updates in the future
# * Checkout nixpkgs, build validator, link to `/home/val/active-release`
# * Link appropriate `jito-env.sh` and `service-env.sh` in `/home/val/scripts`
# * Make `identity-unstaked.json`
# * Copy `keys`, link `identity.json` and `identity-staked.json`
# * Update ssh key and password
}
