# Adapted from NixOS.
{ lib, ... }: {
  imports = [
    ./limine.nix
  ];

  options.boot.loader = {
    devices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      example = [ "disk" ];
      default = [];
      description = "The devices on which the boot loader will be installed.";
    };

    timeout = lib.mkOption {
      default = 5;
      type = lib.types.nullOr lib.types.int;
      description = ''
        Timeout (in seconds) until loader boots the default menu item. Use null if the loader menu should be displayed indefinitely.
      '';
    };
  };
}
