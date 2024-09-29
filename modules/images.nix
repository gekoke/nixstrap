{ _nixstrapInputs, config, lib, pkgs, ... }: let
  diskoLib = _nixstrapInputs.disko.lib;

  # Adapted from disko
  evalImages = images: (lib.evalModules {
    modules = lib.singleton {
      imports = lib.singleton { devices.disk = images; };
      options = {
        devices = lib.mkOption {
          type = diskoLib.toplevel;
        };
      };
    };
  }).config.devices.disk;

  modifyImages = images: lib.filterAttrsRecursive (n: _: !lib.hasPrefix "_" n)
    (builtins.mapAttrs (name: value: value // {
      device = "/dummy-path/${name}";
      content = value.content // {
        device = "/dummy-path/${name}";
        partitions = builtins.mapAttrs (_: partValue: partValue // {
          device = "/dummy-path/${partValue.label}";
          content = partValue.content // {
            device = "/dummy-path/${partValue.label}";
          };
        }) value.content.partitions;
      };
    }) images);

  undummyPath = builtins.replaceStrings ["/dummy-path/"] ["./"];
in {
  options = {
    image = lib.mkOption {
      type = lib.types.attrsOf diskoLib.types.disk;
      default = {};
    };

    _image.format = lib.mkOption {
      internal = true;
      default = diskoLib.format {
        disko.devices.disk = modifyImages config.image;
      };
    };

    _image.clean = lib.mkOption {
      internal = true;
      default = diskoLib.clean {
        disko.devices.disk = modifyImages config.image;
      };
    };

    _image.write_files = lib.mkOption {
      internal = true;
      default = diskoLib.write_files {
        disko.devices.disk = modifyImages config.image;
      } (lib.attrValues config.file);
    };

    _image.mount = lib.mkOption {
      internal = true;
      default = diskoLib.mount {
        disko.devices.disk = modifyImages config.image;
      };
    };

    _image.packages = lib.mkOption {
      internal = true;
      default = diskoLib.packages {
        disko.devices.disk = modifyImages config.image;
      } pkgs.buildPackages.buildPackages;
    };

    _image.buildImages = lib.mkOption {
      internal = true;
      default = pkgs.buildPackages.writeShellScript "nixstrap-build-images" ''
        export PATH=${lib.makeBinPath config._image.packages}:$PATH
        ${lib.concatMapStringsSep "\n" (image: "truncate -s ${image.imageSize} ${undummyPath image.device}") (lib.attrValues (modifyImages (evalImages config.image)))}
        ${undummyPath config._image.format}
        ${undummyPath config._image.clean}
        ${undummyPath config._image.write_files}
      '';
    };
  };
}
