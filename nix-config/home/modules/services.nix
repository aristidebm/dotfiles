{ pkgs, ... }:

# User services as raw systemd units. Candidate migration: nixpkgs "modular
# services" under home.services (https://nix-community.github.io/home-manager/
# usage/modular-services.html) -- it maps the same schema and would auto-restart
# mpd/kanata when their config files change.
#
# Blocked by an upstream nixpkgs bug at the current pin: lib/services/service.nix
# computes `process.reloadCommand` as `(lib.mkIf ... != null)` (misplaced paren),
# so ANY home.services entry fails evaluation with "attempt to call something
# which is not a function but a Boolean: true".
#   Introduced in: https://github.com/NixOS/nixpkgs/pull/535695
#   Fixed in:      https://github.com/NixOS/nixpkgs/pull/540857
#                  (commit ae9994806ca939447a8a6adc4f94d12cbdf06e01)
# Revisit once the nixpkgs input is bumped past that fix, then migrate
# mpd-mpris and kanata first (smallest surface).

{
  systemd.user.services = {
    mpd = {
      Unit = {
        Description = "Music Player Daemon";
        Documentation = [ "man:mpd(1)" "man:mpd.conf(5)" ];
        After = [ "network.target" "sound.target" ];
      };
      Service = {
        Type = "notify";
        ExecStart = "${pkgs.mpd}/bin/mpd --systemd %h/.config/mpd/mpd.conf";
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };

    # mpd-mpris is intentionally absent here: the package itself ships both a
    # systemd unit (lib/systemd/user) and an XDG autostart entry which
    # systemd-xdg-autostart-generator starts. Adding another unit here used to
    # create a second instance (org.mpris.MediaPlayer2.mpd.instance<pid>) and
    # made MPD appear twice in MPRIS clients.

    emacs = {
      Unit = {
        Description = "Emacs: the extensible, self-documenting text editor";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Type = "exec";
        ExecStart = "${pkgs.emacs}/bin/emacs --fg-daemon";
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };

    kanata = {
      Unit = {
        Description = "Kanata keyboard remapper";
        Documentation = [ "https://github.com/jtroo/kanata" ];
      };
      Service = {
        Environment = "PATH=${pkgs.coreutils}/bin:${pkgs.util-linux}/bin:/usr/bin:/bin";
        Type = "simple";
        ExecStart = "${pkgs.kanata}/bin/kanata --cfg %h/.config/kanata/keymaps.kbd";
        Restart = "on-failure";
        RestartSec = 3;
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };

  services.ollama = {
    enable = true;
    acceleration = "vulkan";
    host = "127.0.0.1";
    port = 11434;
  };
}
