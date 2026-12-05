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
  services = {
    emacs = {
      enable = true;
    };
    ollama = {
      enable = true;
      acceleration = "vulkan";
      host = "127.0.0.1";
      port = 11434;
    };
    handy = {
      enable = true;
      # Handy's own flake package omits sqlite from buildInputs, so linking
      # fails with "cannot find -lsqlite3". The nixpkgs package includes it.
      package = pkgs.handy;
    };
  };
}
