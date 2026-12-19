# Legacy password-injection profile. New field deployments import hardware.nix
# and choose their maintenance account policy at the site composition boundary.
{ disk }:
{ lib, ... }:
{
  imports = [ (import ./hardware.nix { inherit disk; }) ];
  users.mutableUsers = false;
  users.users.root.hashedPasswordFile = "/etc/kun-deployment/root.hash";
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "yes";
      PermitEmptyPasswords = false;
    };
  };

  services.journald.storage = "persistent";
  nix.settings = {
    substituters = lib.mkOverride 90 [ ];
    require-sigs = true;
  };
}
