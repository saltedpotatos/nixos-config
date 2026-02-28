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

  };

  outputs = { self, nixpkgs, home-manager, nixvim, ... }@inputs: {
    nixosConfigurations = {
      jfsmb-nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          # Host-specific configuration
          ./hosts/jfsmb-nixos

          # Core modules
          ./modules/core/nix.nix
          ./modules/core/boot.nix
          # ./modules/core/networking.nix
          ./modules/core/locale.nix
          ./modules/core/cli.nix
          ./modules/core/services.nix

          # Hardware modules
          ./modules/hardware/amd_gpu.nix
          ./modules/hardware/audio.nix
          ./modules/hardware/opengl.nix
          # ./modules/hardware/peripherals.nix

          # Desktop modules
          ./modules/desktop/desktop.nix
          # ./modules/desktop/hyprland.nix
          # ./modules/desktop/xdg-portals.nix
          # ./modules/desktop/screenshare.nix

          # Services
          # ./modules/services/avahi.nix
          # ./modules/services/flatpak.nix

          # Virtualization
          ./modules/virtualization/virtualization.nix
          ./modules/virtualization/vfio.nix

          # Gaming
          # ./modules/gaming/gaming.nix

          # Development
          ./modules/development/development.nix
          ./modules/development/shell.nix

          # AI
          # ./modules/ai/ollama.nix

          # Applications
          # ./modules/applications/applications.nix
          # ./modules/applications/multimedia.nix

          # Home Manager
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.backupFileExtension = "backup";
            home-manager.users.michael = {
	    	imports = [ 
	    	nixvim.homeManagerModules.nixvim
	    	./home-manager/profiles/michael
	    	];
	    };
          }
        ];
      };
    };
  };
}
