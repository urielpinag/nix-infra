{
  config,
  lib,
  pkgs,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  cfg = config.shared.cli.tmux;

  # tmux 3.8 no reconoce la forma CSI-u sin modificador que kitty emite para
  # Escape (CSI 27u) al usar el kitty keyboard protocol, y la vuelca como texto.
  # El parche hace que el parser CSI-u acepte esa forma; ver el fichero.
  patchedTmux = pkgs.tmux.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../../../pkgs/tmux/kitty-csiu-escape.patch ];
  });

  tmuxConf = ''
    set -g prefix M-a
    unbind C-b
    bind M-a send-prefix

    bind s choose-tree -s -O name

    set -g mouse on
    set -g history-limit 50000
    set -s escape-time 0
    set -g focus-events on
    set -g allow-passthrough on

    set -g extended-keys on
    set -g extended-keys-format csi-u

    set -g base-index 1
    setw -g pane-base-index 1
    set -g renumber-windows on

    set -g mode-keys vi
    bind -T copy-mode-vi v send -X begin-selection
    bind -T copy-mode-vi y send -X copy-selection
    bind -T copy-mode-vi y send -X copy-pipe-and-cancel "${cfg.copyCommand}"

    bind | split-window -h -c "#{pane_current_path}"
    bind - split-window -v -c "#{pane_current_path}"

    bind r source-file ${cfg.reloadPath} \;

    set -g default-terminal "tmux-256color"
    set -as terminal-features "${cfg.terminal}:RGB:extkeys"

    set -as terminal-overrides "${cfg.terminal}:Eneks=\e[=1u:Dseks=\e[=0u"

    # tmux 3.8 pinta los estilos que no sobrescribimos (mode-style, menús,
    # popups) con su paleta de tema. "terminal" usa la paleta ANSI de la
    # terminal en vez de los colores que tmux adivina.
    set -s theme terminal

    MORADO="#AE90EE"
    OSCURO="#0f0f14"

    set -g status-position bottom
    set -g status-style "bg=default,fg=''${MORADO}"
    set -g status-left-length 30
    set -g status-right-length 60

    set -g status-left "#[fg=''${MORADO},bg=default]#[fg=''${OSCURO},bg=''${MORADO},bold] #S #[fg=''${MORADO},bg=default,nobold] "
    set -g status-right "#[fg=''${MORADO},bg=default]#[fg=''${OSCURO},bg=''${MORADO},bold] #(whoami)@#H #[fg=''${MORADO},bg=default,nobold]"

    set -g window-status-current-format "#[fg=''${MORADO},bg=default]#[fg=''${OSCURO},bg=''${MORADO},bold] #I #W #[fg=''${MORADO},bg=default,nobold]"
    set -g window-status-format        "#[fg=''${MORADO},bg=default] #I #W "
    set -g window-status-current-style default
    set -g window-status-separator     " "

    set -g pane-border-style        "fg=''${OSCURO}"
    set -g pane-active-border-style "fg=''${MORADO}"

    set -g message-style "bg=''${MORADO},fg=''${OSCURO},bold"
    set -g message-command-style "bg=''${MORADO},fg=''${OSCURO},bold"

    set -g mode-style "bg=''${MORADO},fg=''${OSCURO},bold"
  '';
in
{
  options.shared.cli.tmux = {
    enable = lib.mkEnableOption "Config de Tmux compartida";

    copyCommand = lib.mkOption {
      type = lib.types.str;
      default = if isDarwin then "pbcopy" else "wl-copy";
      description = "Comando usado al copiar en copy-mode (pbcopy en macOS, wl-copy en Wayland).";
    };

    terminal = lib.mkOption {
      type = lib.types.str;
      default = if isDarwin then "xterm-kitty" else "alacritty";
      description = "Terminal para la feature RGB (kitty en macOS, alacritty en Linux).";
    };

    reloadPath = lib.mkOption {
      type = lib.types.str;
      default = if isDarwin then "~/.config/tmux/tmux.conf" else "/etc/tmux.conf";
      description = "Ruta de la config de tmux que recarga el bind 'prefix + r'.";
    };

    config = lib.mkOption {
      type = lib.types.str;
      description = "Contenido de la conf de tmux.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = patchedTmux;
      description = "Paquete de tmux (parcheado para aceptar CSI-u sin modificador de kitty).";
    };

    packages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      description = "Paquetes de tmux.";
    };
  };

  config = lib.mkIf cfg.enable {
    shared.cli.tmux = {
      config = tmuxConf;
      packages = [ cfg.package ];
    };
  };
}
