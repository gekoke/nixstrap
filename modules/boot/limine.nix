{ config, lib, pkgs, ... }: let
  cfg = config.boot.loader.limine;
in {
  options.boot.loader.limine = {
    enable = lib.mkEnableOption "the limine bootloader";

    efiDirectory = lib.mkOption {
      type = lib.types.str;
      default = "${config.boot.efiSysMountPoint}/EFI/BOOT";
      description = ''
        The directory where Limine's EFI executables will be installed.
      '';
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.buildPackages.limine.override {
        targets = lib.singleton pkgs.stdenv.hostPlatform.parsed.cpu.name;
      };
      description = "The limine package to use.";
    };

    config = lib.mkOption {
      type = lib.types.path;
      description = ''
        Path to the `limine.conf` source file. If unset, it is generated
        automatically from `config.boot.entry`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # FIXME: support building for bios
    build.installBootloader = pkgs.buildPackages.writeShellScript "install-limine" "true";

    boot.loader.limine.config = lib.mkDefault (pkgs.writeTextFile {
      name = "limine.conf";
      text = ''
        timeout: ${if config.boot.loader.timeout != null then
          toString config.boot.loader.timeout
        else "no"}
        ${lib.concatStrings (map (entry: entry.limineConfig) (lib.attrValues config.boot.entry))}
      '';
    });

    file = let
      platform = pkgs.stdenv.hostPlatform;
      efiExecutable =
        if platform.isx86_64 then "BOOTX64.EFI" else
        if platform.isAarch64 then "BOOTAA64.EFI" else
        if platform.isRiscV64 then "BOOTRISCV64.EFI" else null;
    in lib.mkIf (efiExecutable != null) {
      "${cfg.efiDirectory}/${efiExecutable}".source = cfg.package + "/share/limine/${efiExecutable}";
      "${config.boot.efiSysMountPoint}/limine.conf".source = cfg.config;
    };
  };
}
