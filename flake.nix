{
  description = "A place to share Nushell scripts with each other";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    {
      homeModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.nushell.nu_scripts;
          nu_scripts = ./.;
        in
        {
          options.programs.nushell.nu_scripts = {
            enable = lib.mkEnableOption "nu_scripts";
            # package = lib.mkPackageOption pkgs "nu_scripts" {};
            # TODO: submodule to enable/disable auto-generated completions
            completions = lib.mkEnableOption "custom-completions";
            aliases = lib.mkEnableOption "aliases";
            themes = lib.mkEnableOption "themes";
            hooks = lib.mkOption "hooks" {
              type = lib.types.nullOr lib.types.string;
              default = null;
            };
            menus = lib.mkOption "menus" {
              type = lib.types.nullOr lib.types.string;
              default = null;
            };
          };

          config = lib.mkIf cfg.enable {
            # "${nu_scripts}/aliases/{git,bat}/*.nu"
            # programs.nushell.shellAliases = lib.mkIf cfg.aliases

            # Example usage
            # programs.nushell.nu_scripts.aliases = [
            #   "git"
            #   "docker"
            #   "bat"
            # ];
          };
        };
    };
}
