# The configuration of this machine. Edit it, then run: sudo nixos-rebuild switch
{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./lab.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  time.timeZone = "Europe/Paris";

  users.users.alice = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]; # may use sudo
    initialPassword = "alice";
  };

  services.openssh.enable = true;

  environment.systemPackages = [
    pkgs.vim
  ];

  # The release of the first install. Do not change it when you upgrade.
  system.stateVersion = "26.11";
}
