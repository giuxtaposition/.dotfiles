{pkgs, ...}: {
  imports = [./common.nix ./desktop.nix];

  media.enable = true;
  work.enable = true;
  gaming.enable = true;

  niri.extraConfig = ''
    output "DP-2" {
        mode "1920x1080@144.0"
        scale 1.0
        position x=2560 y=0
        variable-refresh-rate
    }

    output "DP-3" {
        mode "3840x2160@160.0"
        scale 1.5
        position x=4480 y=0
        variable-refresh-rate
    }

    workspace "work" {
        open-on-output "DP-2"
    }

    workspace "personal" {
        open-on-output "DP-3"
    }

    window-rule {
        match at-startup=true app-id="^slack$"
        match at-startup=true app-id="^chromium-browser$"
        open-on-workspace "work"
    }

    window-rule {
        match at-startup=true app-id="^discord$"
        match at-startup=true app-id="^firefox$"
        open-on-workspace "personal"
    }

    spawn-at-startup "slack"
    spawn-at-startup "chromium"
    spawn-at-startup "discord"
    spawn-at-startup "firefox"
  '';

  programs = {
    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "kumiko" = {
          HostName = "kumiko"; # Tailscale MagicDNS — .local mDNS not reachable across subnet
          User = "giu";
        };
      };
    };

    fish.shellAbbrs = {
      home-update = "cd /home/giu/.dotfiles && home-manager switch --flake .#giu@reina";
      nixos-update = "cd /home/giu/.dotfiles && sudo nixos-rebuild switch --flake .#reina";

      # kumiko holds the libraries, so the GUI runs there and waypipe puts it on
      # this screen. calibre-session stops calibre-server first — the server
      # writes metadata.db too, and two writers lose each other's changes.
      calibre-gui = "waypipe ssh -t kumiko calibre-session";

      # Uploads a book over the content server instead, leaving it running.
      # LIBRARY_ID comes from the id list the server returns for the special
      # library id `-`:
      #   calibredb --with-library "http://kumiko:8080/#-" --username giu --password '<stdin>' list
      calibre-add = "calibredb --with-library \"http://kumiko:8080/#LIBRARY_ID\" --username giu --password '<stdin>' add";
    };
  };

  home.packages = with pkgs; [
    aseprite # Pixel Art Editor
    inkscape-with-extensions
    discord # Messaging App

    qmk
    qmk-udev-rules
    wvkbd

    calibre # Library Management
    waypipe # Wayland forwarding — runs kumiko's calibre GUI on this screen
    ns-usbloader
    openrgb-with-all-plugins
    kdePackages.konversation
  ];

  coding = {
    enable = true;
    typescript.enable = true;
    lua.enable = true;
    nix.enable = true;
    bash.enable = true;
    markdown.enable = true;
    astro.enable = true;
    svelte.enable = true;
  };
}
