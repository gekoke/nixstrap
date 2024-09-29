{ lib, pkgs, ... }: {
  options.file = lib.mkOption {
    type = import lib/file-type.nix {
      inherit lib pkgs;
    } "file";
    default = {};
    description = "Files that will be copied into the images.";
  };
}
