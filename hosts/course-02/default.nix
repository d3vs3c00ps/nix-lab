{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    (import ../../modules/course/vm.nix { hostName = "course-02"; address = "192.168.64.41"; })
  ];
}
