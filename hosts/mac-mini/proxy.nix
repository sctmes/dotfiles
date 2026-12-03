{
  config,
  pkgs,
  ...
}:

let
  proxy = "http://127.0.0.1:17890";
  rendered = config.sops.templates."eon-mihomo.yaml".path;
  start = pkgs.writeShellScript "eon-mihomo" ''
    test -s "$1" || exit 1
    umask 077
    mkdir -p /var/lib/eon-mihomo
    exec ${pkgs.mihomo}/bin/mihomo -d /var/lib/eon-mihomo -f "$1"
  '';
in
{
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  sops.gnupg.sshKeyPaths = [ ];
  sops.secrets.proxy-password.sopsFile = ../../secrets/hosts/mac-mini/mihomo.yaml;
  sops.templates."eon-mihomo.yaml" = {
    mode = "0400";
    content = ''
      mixed-port: 17890
      allow-lan: false
      bind-address: 127.0.0.1
      mode: rule
      log-level: warning
      proxies:
        - name: github-egress
          type: trojan
          server: bk.sctmes.com
          port: 443
          password: "${config.sops.placeholder.proxy-password}"
          alpn: [h2, http/1.1]
      rules:
        - DOMAIN-SUFFIX,github.com,github-egress
        - DOMAIN-SUFFIX,githubusercontent.com,github-egress
        - DOMAIN-SUFFIX,githubassets.com,github-egress
        - MATCH,DIRECT
    '';
  };

  launchd.daemons.eon-mihomo.serviceConfig = {
    ProgramArguments = [
      "${start}"
      rendered
    ];
    RunAtLoad = true;
    KeepAlive = true;
    ThrottleInterval = 5;
  };

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "eon-net" ''
      export https_proxy='${proxy}' http_proxy='${proxy}'
      export no_proxy='${config.nix.envVars.no_proxy}'
      exec "$@"
    '')
  ];

  nix.envVars = {
    https_proxy = proxy;
    http_proxy = proxy;
    no_proxy = "localhost,127.0.0.1,::1,.local,cache.nixos.org,.cachix.org";
  };
}
