{ pkgs, pkgsUnstable, rexia, ... }:

let
  habits = pkgs.callPackage ./custom/habits.nix { };
  dbcli = pkgs.callPackage ./custom/dbcli.nix { };
  typer = pkgs.callPackage ./custom/typer.nix { };
  pomodoro = pkgs.callPackage ./custom/pomodoro.nix { };
  apic = pkgs.callPackage ./custom/apic.nix { };
  deja = pkgs.callPackage ./custom/deja-vu.nix { };
  sesh = pkgs.callPackage ./custom/sesh.nix { };
  yt-dlp = pkgsUnstable.yt-dlp;

  mpv = pkgs.mpv.override {
    scripts = builtins.attrValues {
      inherit (pkgs.mpvScripts)
        mpris
        autoload
        mpv-cheatsheet-ng
        memo
        reload
        uosc
        thumbfast
        sponsorblock
      ;
    };
  };

  zathura-full = pkgs.zathura.override {
    plugins = builtins.attrValues {
      inherit (pkgs.zathuraPkgs)
        zathura_pdf_mupdf
      ;
    };
  };
in
{
  home.packages = builtins.attrValues ({
    inherit (pkgs)
      # CLI toolkit
      atuin
      aria2
      bat
      brotli
      btop
      lsof
      bitwarden-cli
      cloudflared
      curl
      dasel
      direnv
      fd
      fx
      fzf
      gawk
      git
      glow
      gnugrep
      gnused
      gopass
      inxi
      jq
      jujutsu
      ncdu
      nix-direnv
      pandoc
      pastel
      qpdf
      remind
      ripgrep
      rsync
      starship
      stow
      tabiew
      tmux
      tree
      unrar
      unzip
      vifm
      wget
      zip
      zoxide
      zrok
      poppler-utils
      zeal
      kubectl
      openssl
      # Linux development manual pages By default,
      # NixOS excludes Linux kernel system call and C library manuals (sections 2 and 3)
      # to keep the base system minimal
      man-pages

      # terminals / editors
      alacritty
      emacs
      neovim
      vim

      # system / productivity
      fastfetch
      helium
      keepassxc
      obs-studio
      onlyoffice-desktopeditors
      telegram-desktop
      tor-browser
      zed-editor
      ttyper
      xdg-utils
      file
      k9s

      # databases
      pgcli
      sqlite-interactive

      # media / screen
      brightnessctl
      ffmpeg-full
      grim
      libnotify
      mpc
      mpd
      mpd-mpris
      nsxiv
      playerctl
      quickshell
      satty
      slurp
      wf-recorder
      wireshark-cli
      wl-clipboard

      # keyboard remapping
      kanata
    ;
  } // {
    inherit
      # custom tools (packaged from aristidebm repos)
      apic
      sesh
      dbcli
      habits
      pomodoro
      typer
      deja

      # overridden builds
      mpv
      zathura-full

      # unstable packages
      yt-dlp
    ;

    # flake packages
    rexia = rexia.packages.${pkgs.system}.default;
  });
}
