{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "terraform" ];

  home.sessionPath = [
    "$HOME/.local/bin"
    "${config.home.homeDirectory}/.npm-global/bin"
  ];

  # Prefijo de usuario para `npm install -g` (el store de Nix es inmutable).
  home.sessionVariables.NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.npm-global";

  home.activation.installEuporie = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${lib.makeBinPath [ pkgs.uv ]}:$PATH"
    if ! uv tool list 2>/dev/null | grep -q 'euporie v2.10.4'; then
      $DRY_RUN_CMD uv tool install --force euporie@2.10.4 || true
    fi
  '';

  # Sourcea hm-session-vars.sh en ~/.zshrc (donde home.sessionPath exporta
  # ~/.local/bin al PATH) sin sobrescribir el archivo: solo hace append si falta.
  home.activation.euporiePath = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    zshrc="$HOME/.zshrc"
    if [ -f "$zshrc" ] && ! grep -qF "hm-session-vars.sh" "$zshrc"; then
      if [ -z "''${DRY_RUN_CMD:-}" ]; then
        printf '\n%s\n' '. "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"' >> "$zshrc"
      else
        echo "Dry-run: se añadiría el source de hm-session-vars.sh a $zshrc"
      fi
    fi
  '';

  home.packages = with pkgs; [
    amass
    awscli2
    cloudflared
    epy
    eza
    git-lfs
    git-xet
    mkpasswd
    nodejs
    uv
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.bookokrat.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
