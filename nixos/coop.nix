# coop.nix: for coop
{ config, pkgs, ...}:
{
  environment.systemPackages = with pkgs; [
    e2fsprogs
    squashfs-tools
  ];
}

