{
  description = "Michael's NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-code.url = "github:sadjow/claude-code-nix";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tsnsrv = {
      url = "github:boinkor-net/tsnsrv";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { self, nixpkgs, home-manager, nixvim, claude-code, disko, nixflix, sops-nix, tsnsrv, ... }@inputs: {
    nixosConfigurations = {
      zimaboard2 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          sops-nix.nixosModules.sops
          tsnsrv.nixosModules.default
          ./modules/system/locale.nix
          ./modules/system/nix.nix
          ./modules/system/smb.nix
          ./hosts/zimaboard2
        ];
      };

      jfsmb-nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          # Host-specific configuration
          ./hosts/jfsmb-nixos

          # Virtualization - imported early to ensure correct initrd module load order
          ./modules/virtualization/virtualization.nix

          # System modules
          ./modules/system/smb.nix
          ./modules/system/audio.nix
          ./modules/system/boot.nix
          ./modules/system/cli.nix
          ./modules/system/locale.nix
          ./modules/system/nix.nix
          ./modules/system/services.nix
          ./modules/system/peripherals.nix

          # Desktop modules
          ./modules/desktop/desktop.nix

          # Applications
          ./modules/applications/appcompat.nix
          ./modules/applications/development.nix
          ./modules/applications/shell.nix
          ./modules/applications/gaming.nix
          ./modules/applications/vpn.nix

          # Home Manager
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {inherit inputs; };
            home-manager.users.michael = import ./home-manager/profiles/jfsmb-nixos.nix;
          }
        ];
      };
    };
  };
}
