{ inputs, lib, ... }:

{
  nixpkgs.hostPlatform = "aarch64-darwin";

  imports = [
    ./llm.nix
    ./lucca.nix
    ./proxy.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.settings.trusted-users = lib.mkAfter [
    "lucca"
  ];

  nix.settings.trusted-substituters = lib.mkAfter [
    "https://eon-yazelix.cachix.org"
  ];
  nix.settings.extra-trusted-public-keys = lib.mkAfter [
    "eon-yazelix.cachix.org-1:kPIp7u0Gjoz0GNzmRqeaqs798vU2raSOUpK+3xi7oK0="
  ];

  system.primaryUser = "ysun";
  system.stateVersion = 6;
  system.configurationRevision = inputs.self.rev or null;

  users.users.ysun.home = "/Users/ysun";
  users.users.ysun.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPRzq7CIHxYsrrUIW5TFFdea1MbYfkWZx6fQQM6ZBiAd ysun@116-github"
  ];
  programs.zsh.enable = true;

  security.sudo.extraConfig = ''
    ysun ALL=(root) NOPASSWD: ALL
  '';

  power.sleep = {
    computer = "never";
    display = "never";
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.ysun = import ./home.nix;
  };
}
