{
  config,
  pkgs,
  ...
}: let
  network = import ../network.nix;
  node = network.nodes.${config.wg-hoenn.nodeName};
  hub = network.nodes.${network.hub};
in {
  key = "wg-hoenn.nixosModules.client";
  imports = [./options.nix];
  assertions = [
    {
      assertion = config.wg-hoenn.nodeName != network.hub;
      message = "The Hoenn hub must import wg-hoenn.nixosModules.hub.";
    }
  ];
  networking.wireguard.interfaces.hoenn = {
    ips = ["${node.address}/${toString network.prefixLength}"];
    privateKeyFile = config.wg-hoenn.privateKeyFile;
    peers = [
      {
        allowedIPs = [network.subnet];
        inherit (network) endpoint;
        persistentKeepalive = 25;
        inherit (hub) publicKey;
      }
    ];
  };
  services.resolved.enable = true;
  systemd.services.wireguard-hoenn.after = ["systemd-resolved.service"];
  systemd.services.wireguard-hoenn-dns = {
    description = "Configure split DNS for the Hoenn WireGuard interface";
    after = ["wireguard-hoenn.service" "systemd-resolved.service"];
    bindsTo = ["wireguard-hoenn.service"];
    partOf = ["systemd-resolved.service"];
    wantedBy = ["wireguard-hoenn.service" "systemd-resolved.service"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = [
        "${pkgs.systemd}/bin/resolvectl dns hoenn ${hub.address}"
        "${pkgs.systemd}/bin/resolvectl domain hoenn ~${network.domain}"
        "${pkgs.systemd}/bin/resolvectl default-route hoenn false"
      ];
    };
  };
}
