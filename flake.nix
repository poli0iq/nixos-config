{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-gnome-theme = {
      url = "github:rafaelmardojai/firefox-gnome-theme";
      flake = false;
    };

    betterfox = {
      url = "github:yokoffing/Betterfox";
      flake = false;
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    albumwm = {
      url = "github:poli0iq/albumwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nix-darwin,
      lanzaboote,
      nvf,
      nix-index-database,
      nur,
      ...
    }@inputs:
    {
      nixosConfigurations =
        let
          makeNixosConfiguration =
            name: modules:
            nixpkgs.lib.nixosSystem {
              system = "x86_64-linux";
              specialArgs = { inherit inputs; };
              modules = [
                (
                  { ... }:
                  {
                    networking.hostName = name;
                  }
                )

                ./system
              ]
              ++ modules;
            };
        in
        {
          fallback = makeNixosConfiguration "fallback-hostname" [ ];

          madoka = makeNixosConfiguration "madoka" [
            ./system/madoka
            lanzaboote.nixosModules.lanzaboote
          ];

          mami = makeNixosConfiguration "mami" [
            ./system/mami
            lanzaboote.nixosModules.lanzaboote
          ];
        };

      darwinConfigurations.sayaka = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { networking.hostName = "sayaka"; }

          ./darwin
        ];
      };

      homeConfigurations =
        let
          makeHomeConfiguration =
            system: username: modules:
            let
              pkgs = nixpkgs.legacyPackages.${system};
            in
            home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              extraSpecialArgs = { inherit inputs; };
              modules = [
                { home.username = username; }

                ./home
                nvf.homeManagerModules.default
                nix-index-database.homeModules.nix-index
                nur.modules.homeManager.default
              ]
              ++ (
                if pkgs.stdenv.hostPlatform.isLinux then
                  [
                    ./home/linux
                    ./home/gnome
                  ]
                else
                  [ ./home/darwin ]
              )
              ++ modules;
            };
        in
        {
          "poli" = makeHomeConfiguration "x86_64-linux" "poli" [ ];

          "poli@madoka" = makeHomeConfiguration "x86_64-linux" "poli" [ ];

          "poli@mami" = makeHomeConfiguration "x86_64-linux" "poli" [ ];

          "polina@madoka" = makeHomeConfiguration "x86_64-linux" "polina" [ { accountType = "work"; } ];

          "polina@sayaka" = makeHomeConfiguration "aarch64-darwin" "polina" [ { accountType = "work"; } ];
        };
    };
}
