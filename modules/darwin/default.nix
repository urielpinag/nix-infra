{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  system.stateVersion = 6;

  ids.gids.nixbld = 350;

  # Install/update Homebrew itself declaratively; packages stay user-managed via `brew`.
  nix-homebrew = {
    enable = true;
    user = "ur";
  };

  users.users.ur = {
    name = "ur";
    uid = 501;
    gid = 20;
    home = "/Users/ur";
  };

  home-manager.backupFileExtension = "backup";

  home-manager.users.ur = {
    imports = [
      ./packages.nix
      ./fonts.nix
      ./dotfiles.nix
    ];

    _module.args.inputs = inputs;

    home.stateVersion = "24.11";
  };
}
