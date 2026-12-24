{
  description = "NixOS from scratch";

  inputs = {
    # Used only to constrain transitive flake inputs (see handy/bun2nix below).
    systems.url = "github:nix-systems/x86_64-linux";
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs?ref=nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-secrets = {
      url = "git+ssh://git@gitlab.com/aristidebm/nix-secrets.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    handy = {
      url = "github:cjpais/Handy";
      inputs.nixpkgs.follows = "nixpkgs";
      # Handy's bun2nix input probes every system in bun2nix's `systems` input
      # (nix-systems/default includes x86_64-darwin). Nixpkgs 26.11 dropped
      # x86_64-darwin, so that probe makes eval fail even on Linux. Constrain
      # bun2nix to this host's system via the root `systems` input above.
      inputs.bun2nix.inputs.systems.follows = "systems";
    };
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rexia = {
      url = "github:hackrdotsh/rexia";
      # No inputs.nixpkgs.follows: a different nixpkgs makes a different
      # build, which the Rexia binary cache doesn't have.
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    home-manager,
    mangowm,
    nix-secrets,
    neovim-nightly-overlay,
    handy,
    helium,
    rex,
    rexia,
    ...
  }:

  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    pkgsUnstable = import nixpkgs-unstable {
      inherit system;
      config.allowUnfree = true;
    };
    homeExtraSpecialArgs = {
      inherit neovim-nightly-overlay pkgsUnstable helium rexia;
    };
    homeModules = {
      default = ./home;
      mango = mangowm.hmModules.mango;
      handy = handy.homeManagerModules.default;
      rex = rex.homeManagerModules.default;
      standalone = {
        imports = [
          ./home
          ./home/standalone.nix
        ];
      };
    };
  in
  {
    # Portable, standalone home-manager configuration for non-NixOS systems.
    # Shares ./home with the NixOS module below.
    homeConfigurations."aristide@x86_64-linux" = home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = homeExtraSpecialArgs;
      modules = [
        homeModules.mango
        homeModules.handy
        homeModules.rex
        homeModules.standalone
      ];
    };

    nixosConfigurations.workstation = nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        ./configuration.nix
        ./hosts/workstation.nix
        nix-secrets.nixosModules.default
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            # Build home-manager's own pkgs so overlays declared in
            # home/modules/nixpkgs.nix are honored.
            useGlobalPkgs = false;
            # Keep the user environment under ~/.nix-profile, which the
            # stowed scripts (vifm-service.py, ...) already reference.
            useUserPackages = true;
            sharedModules = [
              homeModules.mango
              homeModules.handy
              homeModules.rex
            ];
            backupFileExtension = "backup";
            extraSpecialArgs = homeExtraSpecialArgs;
            users.aristide = homeModules.default;
          };
        }
      ];
    };
    formatter.x86_64-linux = nixpkgs.legacyPackages.${system}.nixpkgs-fmt;
  };
}
