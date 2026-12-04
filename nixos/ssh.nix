# ssh.nix: configure (I think installation happens elsewhere)
{ ... }:
{
  programs.ssh = {
    extraConfig = ''
ServerAliveInterval 30
ServerAliveCountMax 3
Host github.com
    Hostname github.com
    User git
    IdentityFile ~/.ssh/github_id_ed25519_sk
    '';
  };
  # Put the key file into ~/.ssh
}

