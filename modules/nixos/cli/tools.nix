{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.cli.tools;
  sharedCfg = config.shared.cli.tools;
in
{
  imports = [ ../../shared/cli/tools.nix ];

  options.cli.tools = {
    enable = lib.mkEnableOption "Herramientas CLI del workstation (gh, lazygit, opencode2, lazydocker, mdcat, terraform)";
  };

  config = lib.mkIf cfg.enable {
    shared.cli.tools.enable = true;
    environment.systemPackages = sharedCfg.packages;
  };
}
