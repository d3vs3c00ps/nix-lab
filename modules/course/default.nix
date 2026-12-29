# A practice machine for the Nix and NixOS course of d3vs3c00ps/docs. After its first
# boot it is an ordinary NixOS: configuration.nix in /etc/nixos, a channel, no flakes.
#   hostName  the machine's name
#   lab       more options, as Nix text: what this machine needs to run where it runs
#             (network, keys). It ends up in /etc/nixos/lab.nix, apart from the file
#             the learner edits.
{ hostName, lab ? "" }:
let
  labFile = builtins.toFile "lab.nix" ''
    # What this machine needs from the lab it runs in. Leave this file as it is.
    { lib, modulesPath, ... }:

    {
      networking.hostName = "${hostName}";
    ${builtins.replaceStrings [ "\n" ] [ "\n  " ] lab}
    }
  '';
in
{ lib, modulesPath, ... }:
{
  imports = [
    # The learner's file, without its imports: those files exist only on the machine.
    ({ config, pkgs, ... }@args: removeAttrs (import ./configuration.nix args) [ "imports" ])
    labFile
    # Puts the channel in place at first boot, from the nixpkgs this system is built with.
    "${modulesPath}/installer/cd-dvd/channel.nix"
  ];

  # As on a machine installed without a flake: <nixpkgs> is the channel.
  nixpkgs.flake.source = lib.mkForce null;

  systemd.services.course-init = {
    description = "Write the first /etc/nixos";
    wantedBy = [ "multi-user.target" ];
    before = [ "sshd.service" ];
    unitConfig.ConditionPathExists = "!/etc/nixos/configuration.nix";
    path = [ "/run/current-system/sw" ];
    serviceConfig.Type = "oneshot";
    # nixos-generate-config keeps an existing configuration.nix and writes only
    # hardware-configuration.nix.
    script = ''
      install -D -m 644 ${labFile} /etc/nixos/lab.nix
      install -D -m 644 ${./configuration.nix} /etc/nixos/configuration.nix
      nixos-generate-config
    '';
  };
}
