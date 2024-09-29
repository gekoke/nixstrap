{
  configuration,
  pkgs,
  lib ? pkgs.lib,
  extraSpecialArgs ? {},
  _nixstrapInputs ? {},
}: pkgs.lib.evalModules {
  modules = [
    ({ config, ... }: {
      config = {
        _module.args.pkgsPath = lib.mkDefault pkgs.path;
        nixpkgs.crossSystem = lib.mkDefault pkgs.stdenv.hostPlatform;
        nixpkgs.system = lib.mkDefault pkgs.stdenv.hostPlatform.system;
      };
    })
    configuration
    ./boot
    ./build.nix
    ./files.nix
    ./images.nix
    ./nixpkgs.nix
  ];
  specialArgs = {
    inherit _nixstrapInputs;
    modulesPath = builtins.toString ./.;
  } // extraSpecialArgs;
}
