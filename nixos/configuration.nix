# configuration.nix: top-level nixos config

{ pkgs, ... }:

{
  imports = [
    /etc/nixos/hardware-configuration.nix # Auto-generated for full nixos machines
    ./alacritty.nix
    ./browser.nix
    ./docker.nix
    ./git.nix
    ./fish.nix
    ./hyprland.nix
    ./neovim.nix
    ./python.nix
    ./rust.nix
    ./ssh.nix
    ./tmux.nix
    ./users.nix
    ./udev.nix
  ];

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Bootloader
  boot.loader.limine.enable = true;
  boot.loader.limine.secureBoot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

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

    # Enable ip forwarding
    "net.ipv4.ip_forward" = 1;
  };

  networking.hostName = "lisan-al-coding";
  networking.networkmanager.enable = true;

  # Select internationalisation properties.
  console.font = "Lat2-Terminus16";
  console.keyMap = "us";
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    # fcitx5.addons = [ pkgs.fcitx5-mozc ]; # whatever you need
  };
  time.timeZone = "Europe/Paris";

  fonts = {
    packages = with pkgs; [
      font-awesome
    ];
  };

  environment.systemPackages = with pkgs; [
    curl
    gcc
    lld
    bluetui
    bluetuith
    jq
    sbctl
  ];

  #networking.firewall = {
  #  enable = true;
  #  allowPing = true;
  #};
  services.openssh.enable = true;
  services.openvpn.servers = {
    guccio = {
      config = '' config /home/jon/new.ovpn '';
      updateResolvConf = true;
      autoStart = false;
    };
  };
  services.xserver = {
    enable = true;
    # Keymap
    xkb = {
      layout = "us";
      variant = "altgr-intl";
    };
  };
  # GNOME desktop
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # basic laptop config, power management, etc
  services.power-profiles-daemon.enable = true;
  #services.tlp.enable = true;
  services.fwupd.enable = true;

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
  # TODO: key files for ssh: IdentityFile ~/.ssh/github_id_rsa
  # TODO: hyprland config
  # TODO: waybar config
  # TODO: alacritty config

  # Get the current configuration at /run/current-system/configuration.nix
  system.copySystemConfiguration = true;
}
