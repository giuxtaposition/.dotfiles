{
  description = "Giuxtaposition's NixOS Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    catppuccin.url = "github:catppuccin/nix/release-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-wayland.url = "github:nix-community/nixpkgs-wayland";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri.url = "github:niri-wm/niri";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nix-index-database,
    nixos-hardware,
    catppuccin,
    sops-nix,
    ...
  } @ inputs: let
    inherit (self) outputs;
    systems = ["x86_64-linux"];
    # This is a function that generates an attribute by calling a function you
    # pass to it, with each system as an argument
    forAllSystems = nixpkgs.lib.genAttrs systems;
    treefmtEval = forAllSystems (system:
      inputs.treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} {
        projectRootFile = "flake.nix";
        programs = {
          alejandra.enable = true;
          stylua.enable = true;
          prettier.enable = true;
          # treefmt-nix 26.11 changed the shfmt default to tabs; keep the two
          # spaces the scripts in this repo are already written with.
          shfmt = {
            enable = true;
            indent_size = 2;
          };
        };
      });
  in {
    # Your custom packages
    # Accessible through 'nix build', 'nix shell', etc
    packages = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in
      import ./pkgs {inherit pkgs inputs;});
    formatter = forAllSystems (system: treefmtEval.${system}.config.build.wrapper);

    # Your custom packages and modifications, exported as overlays
    overlays = import ./overlays {inherit inputs;};
    homeManagerModules = import ./modules/home-manager;
    nixosModules = import ./modules/nixos;

    nixosConfigurations = {
      # Personal Laptop
      asuka = nixpkgs.lib.nixosSystem {
        modules = [./hosts/asuka nixos-hardware.nixosModules.framework-13-7040-amd sops-nix.nixosModules.sops];
        specialArgs = {inherit inputs outputs;};
      };

      # Personal Desktop
      reina = nixpkgs.lib.nixosSystem {
        modules = [./hosts/reina sops-nix.nixosModules.sops];
        specialArgs = {inherit inputs outputs;};
      };

      # Home Server
      kumiko = nixpkgs.lib.nixosSystem {
        modules = [./hosts/kumiko sops-nix.nixosModules.sops];
        specialArgs = {inherit inputs outputs;};
      };
    };

    homeConfigurations = let
      commonModules = [
        nix-index-database.homeModules.nix-index
        catppuccin.homeModules.catppuccin
      ];
    in {
      "giu@asuka" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        extraSpecialArgs = {inherit inputs outputs;};
        modules = [./home-manager/asuka.nix] ++ commonModules;
      };
      "giu@reina" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        extraSpecialArgs = {inherit inputs outputs;};
        modules = [./home-manager/reina.nix] ++ commonModules;
      };
      "giu@kumiko" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        extraSpecialArgs = {inherit inputs outputs;};
        modules = [./home-manager/kumiko.nix] ++ commonModules;
      };
    };

    checks = forAllSystems (system: {
      git-hooks = inputs.git-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          treefmt = {
            enable = true;
            package = treefmtEval.${system}.config.build.wrapper;
          };
          statix.enable = true;
          deadnix.enable = true;
        };
      };

      # Formatting check
      formatting = treefmtEval.${system}.config.build.check self;

      # NixOS configuration checks
      nixos-asuka = self.nixosConfigurations.asuka.config.system.build.toplevel;
      nixos-reina = self.nixosConfigurations.reina.config.system.build.toplevel;
      nixos-kumiko = self.nixosConfigurations.kumiko.config.system.build.toplevel;

      # Home-manager configuration checks
      home-asuka = self.homeConfigurations."giu@asuka".activationPackage;
      home-reina = self.homeConfigurations."giu@reina".activationPackage;
      home-kumiko = self.homeConfigurations."giu@kumiko".activationPackage;
    });

    devShells = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.mkShell {
        packages = [pkgs.cachix pkgs.nodejs_24 pkgs.sops pkgs.age];
        inherit (self.checks.${system}.git-hooks) shellHook;
        buildInputs = self.checks.${system}.git-hooks.enabledPackages;
      };
    });
  };
}
