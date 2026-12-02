{
  description = "Mikojs NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # FIXME: remove it after nixos upgrade > 26.05
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs:
    let
      mkSystem = import ./mkSystem.nix inputs;

      users = [
        {
          name = "miko";
          gitconfig = {
            user = {
              name = "Mikojs";
              email = "mikojs@gmail.com";
            };
          };
          ai = [
            { name = "antigravity"; }
            { name = "claude"; }
          ];
          languages = [
            { language = "nix"; }
            { language = "nodejs"; }
            { language = "rust"; }
            { language = "postgresql"; }
            { language = "sqlite"; }
          ];
        }
      ];
    in
    {
      inherit mkSystem;

      darwinConfigurations.mac = mkSystem {
        inherit users;

        system = "aarch64-darwin";
        isMac = true;
      };

      nixosConfigurations = {
        wsl = mkSystem {
          inherit users;

          system = "x86_64-linux";
          isWSL = true;
        };
      };
    };
}
