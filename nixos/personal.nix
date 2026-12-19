# personal.nix: top-level nixos config for personal machine

{ pkgs, ... }:
{
  imports = [
    /etc/nixos/hardware-configuration.nix # Auto-generated for full nixos machines
    (import ./laptop.nix { inherit pkgs; hostName = "lets-go-nix"; })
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
    ./gaming.nix
  ];

  # TODO: key files for ssh: IdentityFile ~/.ssh/github_id_rsa
  # TODO: hyprland config
  # TODO: waybar config
  # TODO: alacritty config
}
