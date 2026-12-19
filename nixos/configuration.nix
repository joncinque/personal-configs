# configuration.nix: top-level nixos config

{ pkgs, ... }:
{
  imports = [
    /etc/nixos/hardware-configuration.nix # Auto-generated for full nixos machines
    (import ./laptop.nix { hostName = "lisan-al-coding" })
    ./alacritty.nix
    ./browser.nix
    ./coop.nix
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

  # TODO: key files for ssh: IdentityFile ~/.ssh/github_id_rsa
  # TODO: hyprland config
  # TODO: waybar config
  # TODO: alacritty config
}
