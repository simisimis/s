{
  config,
  pkgs,
  lib,
  ...
}:
{
  config = lib.mkIf config.services.k3s.enable {
    services.etcd = with config.settings.services.etcd; {
      enable = true;
      listenClientUrls = [ "http://${hosts.${config.settings.hw.hostName}}:2379" ];
      listenPeerUrls = [ "http://${hosts.${config.settings.hw.hostName}}:2380" ];
      initialAdvertisePeerUrls = [ "http://${hosts.${config.settings.hw.hostName}}:2380" ];
      initialCluster = lib.mapAttrsToList (name: value: "${name}=http://${value}:2380") hosts;
      initialClusterState = "existing";
      initialClusterToken = "${config.settings.services.k3s.token}";
    };
    services.k3s = with config.settings.services.k3s; {
      role = "server";
      token = token;
      serverAddr = lib.mkIf (serverAddr != "") serverAddr;
      extraFlags = [
        "--node-ip=${nodeIP}"
        "--node-external-ip=${nodeIP}"
        "--advertise-address=${nodeIP}"
        "--tls-san=${nodeIP}"
        "--write-kubeconfig-mode=0644"
        "--disable=local-storage"
        "--disable=servicelb" # Disable built-in Klipper LoadBalancer
        "--disable=traefik" # Disable built-in ingress controller
        "--disable=metrics-server" # If you use a different metrics solution
        "--flannel-backend=none" # Disable k3s default CNI (Flannel)
        "--disable-network-policy" # Let Cilium handle network policies
        "--disable-cloud-controller"
        "--disable-kube-proxy" # Let Cilium handle kube-proxy duties with eBPF
        #"--disable=coredns"
        "--disable-helm-controller" # manage helm charts differently
        (
          "--datastore-endpoint="
          + (lib.concatStringsSep "," (
            lib.mapAttrsToList (_: v: "http://${v}:2379") config.settings.services.etcd.hosts
          ))
        )

      ];
      clusterInit = (config.settings.hw.hostName == "clotho");
    };
    # Host firewall openings required by k3s + Cilium (kube-proxy replacement,
    # VXLAN tunnel, Gateway API).
    networking.firewall = {
      # Pod and overlay traffic that terminates on the host: kube-apiserver,
      # kubelet, node-exporter, Hubble, Cilium metrics.
      trustedInterfaces = [
        "cilium_host"
        "cilium_net"
        "cilium_vxlan"
        "lxc+"
      ];
      allowedTCPPorts = [
        6443 # kube-apiserver
        10250 # kubelet
        4240 # cilium health checks
        4244 # hubble server
      ];
      allowedUDPPorts = [ 8472 ]; # cilium vxlan
      extraCommands = lib.concatMapStringsSep "\n" (
        ip: "iptables -A nixos-fw -p tcp -s ${ip} --dport 9100 -j nixos-fw-accept"
      ) config.settings.services.k3s.peerIPs;
      extraStopCommands = lib.concatMapStringsSep "\n" (
        ip: "iptables -D nixos-fw -p tcp -s ${ip} --dport 9100 -j nixos-fw-accept 2>/dev/null || true"
      ) config.settings.services.k3s.peerIPs;
      # Must be off, not "loose": NixOS's rpfilter rule uses --validmark, so the
      # lookup for Cilium's 0x200-marked proxy replies lands in Cilium's
      # "local default dev lo" table and gets dropped (Gateway API 503s).
      # Cilium already disables rp_filter on its own interfaces.
      checkReversePath = false;
    };
    systemd.tmpfiles.rules = [
      "L+ /sbin/zfs - - - - ${pkgs.zfs}/bin/zfs"
      "L+ /sbin/zpool - - - - ${pkgs.zfs}/bin/zpool"
    ];
  };
}
