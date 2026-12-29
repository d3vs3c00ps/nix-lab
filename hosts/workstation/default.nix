# Test workstation with a GNOME desktop. lab.sh starts it with a vfkit window.
{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/server.nix
    ../../modules/disk-vm.nix
  ];

  networking.hostName = "workstation";
  lab.server.address = "192.168.64.30";

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  # GNOME turns NetworkManager on; it would fight networkd over the static IP.
  networking.networkmanager.enable = false;

  services.displayManager.autoLogin = { enable = true; user = "lab"; };
  # GDM autologin races the getty on tty1 (NixOS wiki).
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # GNOME suspends an idle machine, and SSH stops with it.
  systemd.targets = lib.genAttrs [ "sleep" "suspend" "hibernate" "hybrid-sleep" ] (_: { enable = false; });

  users.users.lab = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    # shortcut: known password in a public repo; fine for a throwaway VM on the
    # private vmnet (SSH has no password login). Move to sops if it holds anything real.
    initialPassword = "lab";
  };

  system.stateVersion = "26.05";
}
