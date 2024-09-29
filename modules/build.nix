{ config, lib, pkgs, ... }: let
  cfg = config.build;
in {
  options.build = {
    artifacts = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = ''
        A package that contains the build outputs of the nixstrap configuration.
      '';
    };

    # Adapted from NixOS.
    installBootloader = lib.mkOption {
      default = pkgs.buildPackages.writeShellScript "no-bootloader" ''
        echo 'Warning: do not know how to make this configuration bootable; please enable a boot loader.' 1>&2; true
      '';
      description = ''
        A program that installs a bootloader to the image passed in the first command line argument.
      '';
      # FIXME: could we maybe support multiple bootloaders?
      type = lib.types.unique {
        message = ''
          Only one bootloader can be enabled at a time. Change your
          configuration to enable only one bootloader.
        '';
      } lib.types.package;
    };

    label = lib.mkOption {
      type = lib.types.str;
      description = ''
        The label used in the `build.artifacts` derivation.

        That derivation has the following name: `"nixstrap-${config.build.label}-artifacts"`.
      '';
    };
  };

  config = {
    # FIXME: assertations and warnings
    build.artifacts = pkgs.stdenvNoCC.mkDerivation {
      name = "nixstrap-${cfg.label}-artifacts";
      preferLocalBuild = true;
      allowSubstitutes = false;
      buildCommand = ''
        mkdir $out
        cd $out
        ${config._image.buildImages}

        # Install bootloader
        ${lib.concatStrings (lib.map (device: ''
          ${cfg.installBootloader} "$out/${device}"
        '') config.boot.loader.devices)}
      '';
    };
  };
}
