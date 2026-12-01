{ pkgs, ... }:

{
  users.knownUsers = [ "lucca" ];

  users.users.lucca = {
    uid = 502;
    gid = 20; # staff
    description = "Lucca Huguet";
    home = "/Users/lucca";
    createHome = true;
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA5DPu1EWf0T1qP3CBNRlabgsD+mnM6Ys4TyKucJqwei lucca-yu"
    ];
  };

  services.openssh = {
    enable = true;
    extraConfig = ''
      Match User lucca
        AuthenticationMethods publickey
        PubkeyAuthentication yes
        PasswordAuthentication no
        KbdInteractiveAuthentication no
        AuthorizedKeysFile /etc/ssh/nix_authorized_keys.d/%u
        DisableForwarding yes
      Match all
    '';
  };

  # Add only this membership; do not let nix-darwin replace the built-in
  # admin group's membership or enroll the existing owner as a managed user.
  system.activationScripts.postActivation.text = ''
    if [ "$(/usr/bin/id -u lucca)" != 502 ]; then
      echo "lucca has an unexpected UID, refusing to grant admin membership" >&2
      exit 1
    fi
    if [ "$(/usr/bin/id -gn lucca)" != staff ]; then
      echo "lucca has an unexpected primary group, refusing to grant admin membership" >&2
      exit 1
    fi
    /usr/sbin/dseditgroup -o edit -n /Local/Default -a lucca -t user admin || exit 1
  '';
}
