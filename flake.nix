{
  description = "Operating system & distribution bootstrapper";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.disko = {
    url = "sourcehut:~asya/nixstrap-disko";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, disko } @ _nixstrapInputs: {
    lib.nixstrapConfiguration = {
      modules ? [],
      # this will be replaced by the nixpkgs module anyway
      pkgs ? nixpkgs.legacyPackages.x86_64-linux,
      lib ? pkgs.lib,
      extraSpecialArgs ? {}
    }: import ./modules {
      inherit pkgs lib extraSpecialArgs _nixstrapInputs;
      configuration = { ... }: {
        imports = modules;
        nixpkgs = {
          config = nixpkgs.lib.mkDefault pkgs.config;
          inherit (pkgs) overlays;
        };
      };
    };
  };
}
