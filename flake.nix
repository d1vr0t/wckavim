{
  description = "Standalone wkca neovim";

  inputs = {
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.05";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixvim,
    }:

    let
      system = "x86_64-linux";

      vimconfig = import ./wckavim.nix;
      vimconfig-ext = import ./comb.nix;
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

    in
    {

      packages."${system}" = {
        wckavim = nixvim.legacyPackages."${system}".makeNixvimWithModule {
          inherit pkgs;
          module = vimconfig;
        };
        wckavim-offline = pkgs.writeShellApplication {
          name = "nvim";
          runtimeInputs = [
            pkgs.bubblewrap
            self.packages."${system}".wckavim
            pkgs.bash
          ];
          text = ''
            bwrap --dev-bind / / --unshare-net ${nixpkgs.lib.getExe self.packages."${system}".wckavim} "$@"
          '';

        };
        wckavim-ai = nixvim.legacyPackages."${system}".makeNixvimWithModule {
          inherit pkgs;
          module = vimconfig-ext;
        };

        default = self.packages."${system}".wckavim;
      };

    };
}
