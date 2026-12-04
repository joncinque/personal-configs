{ config, pkgs, lib, ... }:

{
  imports = [
    #<nixos-hardware/raspberry-pi/4>
    ./git.nix
    ./fish.nix
    ./immich.nix
    ./jellyfin.nix
    ./neovim.nix
    ./nginx.nix
    ./postfix.nix
    ./python.nix
    ./rust.nix
    #./spi.nix
    ./ssh.nix
    ./sys.nix
    ./tmux.nix
    ./users.nix
    ./wireless.nix
  ];

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  boot = {
    # Use the mainline kernel for now
    #kernelPackages = pkgs.linuxPackages_rpi4;
    #kernelParams = [
      #"iomem=relaxed"
      #"strict-devmem=0"
    #];
    #initrd.availableKernelModules = [ "xhci_pci" "usbhid" "usb_storage" ];
    loader = {
      grub.enable = false;
    };
    supportedFilesystems.zfs = lib.mkForce false;
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/NIXOS_SD";
      fsType = "ext4";
      options = [ "noatime" ];
    };
  };

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 8*1024; # 8 GB
  }];

  networking = {
    hostName = "creem-pi";
    firewall = {
      enable = true;
      allowedTCPPorts = [
        22 # ssh
        25 # smtp
        80 # http
        443 # https
        465 # smtps
        587 # smtps too
      ];
      allowedUDPPorts = [ 22 ];
    };
  };

  environment.systemPackages = with pkgs; [
    curl
    gcc
  ];

  services.openssh.enable = true;

  hardware.enableRedistributableFirmware = true;
  system.stateVersion = "25.11";
  system.copySystemConfiguration = true;
}
