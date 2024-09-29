{ lib, ... }: {
  imports = [
    ./entry.nix
    ./loader.nix
  ];

  options.boot = {
    # FIXME: detect automatically (through partition types)
    efiSysMountPoint = lib.mkOption {
      type = lib.types.str;
      default = "boot";
      example = "boot/efi";
      description = "Where the EFI System Partition is mounted.";
    };
  };
}
