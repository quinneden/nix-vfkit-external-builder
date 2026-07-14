{
  description = "vfkit-based external builder for linux packages on darwin";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = import nixpkgs { inherit system; };
      system = "aarch64-darwin";
    in
    {
      packages.${system} = {
        external-builder = pkgs.callPackage ./external-builder { };
      };
    };
}
