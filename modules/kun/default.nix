# The site composer supplies disko, the hardware and network, and the disk identifier.
{ disk }:
{ lib, ... }:
{
  assertions = [
    {
      assertion =
        builtins.isString disk && builtins.match "/dev/disk/by-id/[^/]+" disk != null;
      message = "KUN's install disk must be an explicit /dev/disk/by-id identifier.";
    }
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;

  # UEFI/GPT and ext4 follow disko's standard layout. No disk is selected by default.
  disko.devices.disk.system = {
    type = "disk";
    device = disk;
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "512M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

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

  networking.firewall.enable = true;
  networking.useDHCP = lib.mkDefault false;
  services.journald.storage = "persistent";
  nix.settings = {
    substituters = lib.mkOverride 90 [ ];
    require-sigs = true;
  };
}
