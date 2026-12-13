{
  description = "NixOS config with stable + unstable + HM";

  inputs = {
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    # Latest Ollama with ROCm support
    nixpkgs-ollama.url = "github:NixOS/nixpkgs/master";

    # screen locker
    qylock = {
      url = "github:Darkkal44/qylock";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs-stable,
      nixpkgs-unstable,
      home-manager,
      nixpkgs-ollama,
      qylock,
      ...
    }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs-stable {
        inherit system;
        config.allowUnfree = true;
      };

      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      pkgs-ollama = import nixpkgs-ollama {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      # ----------------------------------------------------------
      # THINKPAD
      # ----------------------------------------------------------

      nixosConfigurations.thinkpad = nixpkgs-stable.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit pkgs-unstable;
          inherit qylock;
        };

        modules = [
          ./nixos/configuration.nix
          ./nixos/hardware-thinkpad.nix

          home-manager.nixosModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.extraSpecialArgs = {
              inherit pkgs-unstable;
            };
          }
        ];
      };

      # ----------------------------------------------------------
      # PC
      # ----------------------------------------------------------

      nixosConfigurations.PC = nixpkgs-stable.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit pkgs-unstable;
          inherit qylock;
        };

        modules = [
          ./nixos/configuration.nix
          ./nixos/hardware-PC.nix

          home-manager.nixosModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
          }
        ];
      };

      # ----------------------------------------------------------
      # AI SERVER
      # ----------------------------------------------------------

      nixosConfigurations.ai = nixpkgs-stable.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit pkgs-unstable;
          inherit pkgs-ollama;
        };

        modules = [
          ./nixos/hardware-ai.nix
          ./nixos/configuration-ai.nix

          home-manager.nixosModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
          }
        ];
      };
    };
}
