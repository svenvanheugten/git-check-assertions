{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    git-temp-commit = {
      url = "git+https://codeberg.org/svenvanheugten/git-temp-commit.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      git-temp-commit,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages.default = pkgs.callPackage ./default.nix { };
        devShells.default = pkgs.mkShell {
          packages = [
            (pkgs.bats.withLibraries (p: [
              p.bats-assert
              p.bats-support
              p.bats-file
            ]))
            pkgs.perl
            pkgs.shfmt
            pkgs.coreutils
            pkgs.python3
            git-temp-commit.packages.${system}.default
          ];
        };
      }
    );
}
