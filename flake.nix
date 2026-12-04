{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    waybar = {
      url = "git+https://github.com/Alexays/Waybar?ref=master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kanata-layer-observer = {
      url = "github:Kainoa-h/kanata-layer-observer";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ghostty = {
        url = "github:ghostty-org/ghostty";
      };

    yazi-relative-motions = {
      url = "github:dedukun/relative-motions.yazi";
      flake = false;
    };
    yazi-starship = {
      url = "github:Rolv-Apneseth/starship.yazi";
      flake = false;
    };

    elephant.url = "github:abenz1267/elephant";
    walker = {
      url = "github:abenz1267/walker";
      inputs.elephant.follows = "elephant";
    };

    awww.url = "git+https://codeberg.org/LGFae/awww";

    llm-agents.url = "github:numtide/llm-agents.nix";

    wrappers = {
      url = "github:BirdeeHub/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plugins-lze = {
      url = "github:BirdeeHub/lze";
      flake = false;
    };

    plugins-lzextras = {
      url = "github:BirdeeHub/lzextras";
      flake = false;
    };

    plugins-vague-nvim = {
      url = "github:vague-theme/vague.nvim";
      flake = false;
    };

   nixos-wsl.url = "github:nix-community/NixOS-WSL/main";

  };

  outputs = { self, nixpkgs, nix-darwin, nixos-wsl, wrappers, ... }@inputs:
  let
    supportedSystems = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    neovimModule = nixpkgs.lib.modules.importApply ./packages/neovim/module.nix inputs;
    neovimWrapper = wrappers.lib.evalModule neovimModule;
    rexServer = hostName: {
      users.users.kai.linger = true;

      home-manager.users.kai = {
        imports = [ inputs.rex.homeManagerModules.default ];

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
        };

        services.rex = {
          enable = true;
          tailscale = {
            enable = true;
            hostname = "${hostName}-rex";
          };
        };
      };
    };
  in {
    packages = forAllSystems (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.permittedInsecurePackages = [
            "pnpm-10.34.0"
          ];
        };
      in {
        nvim = neovimWrapper.config.wrap { inherit pkgs; };
      });

    apps = forAllSystems (system: {
      nvim = {
        type = "app";
        program = "${self.packages.${system}.nvim}/bin/nvim";
      };
    });

    nixosConfigurations = {
      # Main desktop
      nix-muffin = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ ./hosts/nix-muffin (rexServer "nix-muffin") ];
      };

      wsl-host = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          nixos-wsl.nixosModules.default
          ./hosts/wsl-host
          (rexServer "wsl-host")
        ];
      };

      muffin-lite = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ ./hosts/muffin-lite ];
      };

      # Example: Future laptop configuration
      # my-laptop = nixpkgs.lib.nixosSystem {
      #   specialArgs = { inherit inputs; };
      #   modules = [ ./hosts/my-laptop ];
      # };
    };

    darwinConfigurations = {
      # MacBook
      muffin-oven = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/muffin-oven
          inputs.home-manager.darwinModules.default
        ];
      };
    };
  };
}
