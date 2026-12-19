# gaming.nix
{ pkgs, ... }:
{
  hardware.graphics.enable32Bit = true;
  # Optional, but recommended for gaming performance:
  programs.gamemode.enable = true;
  environment.systemPackages = with pkgs; [
    (lutris.override {
      steamSupport = false;
    })
    wineWow64Packages.staging
    winetricks
  ];
}
