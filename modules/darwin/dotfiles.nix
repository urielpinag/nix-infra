{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../shared/cli/helix.nix
    ../shared/cli/tmux.nix
    ../shared/cli/starship.nix
    ../shared/cli/tools.nix
    ../shared/languages.nix
  ];

  shared.cli.helix.enable = true;
  shared.cli.tmux.enable = true;
  shared.cli.starship.enable = true;
  shared.cli.tools.enable = true;
  shared.languages.enable = true;

  home.packages =
    config.shared.cli.helix.packages
    ++ config.shared.cli.tmux.packages
    ++ config.shared.cli.starship.packages
    ++ config.shared.cli.tools.packages
    ++ config.shared.languages.packages;

  home.file.".config/helix/config.toml".text = config.shared.cli.helix.configToml;
  home.file.".config/helix/languages.toml".text = config.shared.cli.helix.languagesToml;

  programs.tmux = {
    enable = true;
    package = config.shared.cli.tmux.package;
    extraConfig = config.shared.cli.tmux.config;
  };

  xdg.configFile."starship.toml".text = config.shared.cli.starship.config;

  xdg.configFile."ghostty/config".text = ''
    # Tema: Base2Tone Lavender Dark (High Contrast Monochrome)

    # --- TEMA Y COLORES ---
    background = #201d2a
    foreground = #ded9ee
    selection-background = #3d3559
    selection-foreground = #f5f2ff
    cursor-color = #9e86ff
    cursor-text = #201d2a

    # black
    palette = 0=#201d2a
    palette = 8=#8a81a8
    # red (vivid orchid-violet)
    palette = 1=#b37aff
    palette = 9=#c99cff
    # green (bright warm lilac)
    palette = 2=#e2a8ff
    palette = 10=#ecc2ff
    # yellow (pale luminous lilac)
    palette = 3=#f0d9ff
    palette = 11=#f6e8ff
    # blue (deep cool violet-lavender)
    palette = 4=#9485ff
    palette = 12=#b0a3ff
    # magenta (saturated royal purple)
    palette = 5=#c782ff
    palette = 13=#dca8ff
    # cyan (cool silver-lavender)
    palette = 6=#b9b0ff
    palette = 14=#d4ceff
    # white
    palette = 7=#ded9ee
    palette = 15=#f5f2ff

    # --- FUENTE ---
    font-family = JetBrains Mono
    font-size = 11
    font-thicken = true
    alpha-blending = linear-corrected

    # --- CURSOR ---
    cursor-style = bar
    cursor-style-blink = false

    # --- VENTANA Y RELLENO ---
    window-padding-x = 8
    window-padding-y = 8
    window-colorspace = display-p3
    window-decoration = auto
    confirm-close-surface = false

    # --- INTEGRACIÓN Y COMPORTAMIENTO ---
    copy-on-select = clipboard
    mouse-scroll-multiplier = 1
    shell-integration = detect
    bell-features = no-audio

    # --- ATAJOS ---
    # Envía M-a (ESC + a) a tmux al pulsar Cmd + a (sobrescribe select_all)
    keybind = super+a=text:\x1ba
  '';
}
