{
  description = "NixOS home lab on a Mac (vfkit)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # shortcut: only for Kubernetes 1.36 (modules/k8s.nix). No stable Cilium supports
    # 1.37, the version in 26.11. Drop this input with Cilium 1.21.
    nixpkgs-k8s.url = "github:NixOS/nixpkgs/nixos-26.05";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Pinned by flake.lock; lab/lab.sh runs it with `nix run --inputs-from . nixos-anywhere`.
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.disko.follows = "disko";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, disko, ... }@inputs:
    let
      # Every installed host gets the same base modules, so none can forget them.
      mkHost = name: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          ./modules/common.nix
          ./modules/lab-hosts.nix
          ./hosts/${name}
          # Shown by nixos-rebuild list-generations: which commit runs here.
          { system.configurationRevision = self.rev or self.dirtyRev or null; }
        ];
      };

      # Practice machines for the course: none of the lab's modules, so they are as
      # plain as a manual install.
      mkCourse = name: nixpkgs.lib.nixosSystem {
        modules = [
          disko.nixosModules.disko
          ./hosts/${name}
          { nixpkgs.hostPlatform = nixpkgs.lib.mkDefault "aarch64-linux"; }
        ];
      };
    in
    {
      # The course machine without the VM part, for the containers of d3vs3c00ps/docs.
      nixosModules.course = import ./modules/course { hostName = "course"; };

      nixosConfigurations = {
        gitea = mkHost "gitea";
        woodpecker = mkHost "woodpecker";
        k8s-01 = mkHost "k8s-01";
        k8s-02 = mkHost "k8s-02";
        k8s-03 = mkHost "k8s-03";
        workstation = mkHost "workstation";

        course-01 = mkCourse "course-01";
        course-02 = mkCourse "course-02";

        # Boot medium only: not installed, so it skips the common modules.
        installer = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ ./hosts/installer ];
        };
      };
    };
}
