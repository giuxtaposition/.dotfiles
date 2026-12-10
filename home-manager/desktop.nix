{
  config,
  pkgs,
  ...
}: {
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    # Keep the pre-26.05 behaviour of exporting XDG_*_DIR into the session.
    setSessionVariables = true;
    documents = "${config.home.homeDirectory}/Documents";
    pictures = "${config.home.homeDirectory}/Pictures";
  };

  kitty.enable = true;
  wayland.enable = true;
  niri.enable = true;
  mpv.enable = true;
  noctalia-shell.enable = true;

  fonts.fontconfig.enable = true;

  programs.zathura = {
    enable = true;
    options = {
      recolor = false;
    };
  };

  home.packages = with pkgs; [
    cbonsai

    (pkgs.wrapFirefox
      (pkgs.firefox-unwrapped.override {withPipewire = true;}) {})

    qalculate-gtk
    onlyoffice-desktopeditors
    pavucontrol
    kdePackages.gwenview

    # Fonts
    merriweather
    nerd-fonts.jetbrains-mono
    inter
    rclone
  ];

  # GTK CONFIG
  gtk = {
    enable = true;
    theme = {
      name = "Sweet-Dark";
      package = pkgs.sweet;
    };
    gtk4.theme = null;
    font = {name = "JetBrains Mono";};
    iconTheme = {
      name = "candy-icons";
      package = pkgs.candy-icons;
    };
  };

  # Cursor theme
  home.pointerCursor = {
    enable = true;
    name = "Dracula-cursors";
    package = pkgs.dracula-theme;
    size = 16;
  };

  systemd.user = {
    # Nicely reload system units when changing configs
    startServices = "sd-switch";
  };
}
