# A course machine as a lab VM: static address, and root SSH for lab/lab.sh only.
{ hostName, address }:
{ ... }:
{
  imports = [
    ../disk-vm.nix
    (import ./. {
      inherit hostName;
      # Same network as modules/server.nix.
      lab = ''

        networking.useDHCP = false;
        networking.useNetworkd = true;
        systemd.network.networks."10-lab" = {
          matchConfig.Type = "ether";
          address = [ "${address}/24" ];
          gateway = [ "192.168.64.1" ];
        };
        networking.nameservers = [ "1.1.1.1" "9.9.9.9" ];
        networking.hosts = {
          "192.168.64.40" = [ "course-01" ];
          "192.168.64.41" = [ "course-02" ];
        };

        # lab.sh starts and stops this VM as root, with this key.
        users.users.root.openssh.authorizedKeys.keys = [
          "${builtins.replaceStrings [ "\n" ] [ "" ] (builtins.readFile ../../keys/id_nix_lab.pub)}"
        ];
      '';
    })
  ];
}
