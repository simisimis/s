# The Moirai (Fates)
#    Clotho (spins the thread of life)
#    Lachesis (measures it)
#    Atropos (cuts it)
{
  config,
  lib,
  pkgs,
  unstable,
  ...
}:
let
  keys = import ../../modules/keys.nix;
in
{
  imports = [
    ./hardware-configuration.nix
    ./disko-config.nix
  ];

  boot.initrd.kernelModules = [ "virtio_pci" ];

  # Unattended ZFS unlock with Tang on net1 and net2 (one server is enough).
  # The JWE is kept out of the repo and the Nix store; it is copied into the
  # initrd at switch time. Make it on this host as root (type the zroot
  # passphrase, then Enter; it is not echoed and not kept in shell history):
  #   read -rs p; printf %s "$p" | nix shell nixpkgs#clevis -c clevis encrypt sss \
  #     '{"t":1,"pins":{"tang":[{"url":"http://172.16.40.78:7654"},{"url":"http://172.16.40.79:7654"}]}}' \
  #     -y > /etc/secrets/initrd/zroot.jwe; unset p
  # If no Tang server answers, the passphrase prompt (SSH on port 2222) stays.
  boot.initrd.clevis = {
    enable = true;
    useTang = true;
    devices."zroot".secretFile = "/etc/secrets/initrd/zroot.jwe";
  };

  networking = {
    interfaces.ens18.useDHCP = true;

    firewall = {
      enable = true;

      allowedUDPPorts = [
        config.services.tailscale.port
        51820
      ];
      allowedTCPPorts = [ 1400 ];
    };

  };

  users.users."${config.settings.usr.name}".openssh.authorizedKeys.keys = [ keys.icarus ];
  services.syncthing = {
    enable = false;
  };

  # Virtualization
  virtualisation.docker.enable = true;
}
