{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      academic-templates = pkgs.callPackage ./package/package.nix { };
    in
    {
      packages.${system} = {
        default = academic-templates;
        inherit academic-templates;
      };
    };
}
