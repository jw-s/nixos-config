{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  # nixpkgs' plan9port is pinned to a commit from 2025-11-10; override it
  # (globally, so modules/shell.nix's `pkgs.plan9port` stays in sync too) to
  # the latest upstream source. Check https://github.com/9fans/plan9port for
  # new revisions, then refresh the hash with:
  #   nix-prefetch-url --unpack https://github.com/9fans/plan9port/archive/<rev>.tar.gz
  nixpkgs.overlays = [
    (_final: prev: {
      plan9port = prev.plan9port.overrideAttrs (_old: {
        version = "0-unstable-2026-10-20";
        src = prev.fetchFromGitHub {
          owner = "9fans";
          repo = "plan9port";
          rev = "1f1396913fb5372408f442ed26933f5ae4b399cd";
          hash = "sha256-rvPFa5tBdHht+0kCweO9/TtY0IpJGN+9j3jTRSEdLSY=";
        };
      });
    })
  ];

  services.flatpak.enable = true;

  environment.systemPackages = with pkgs; [
    obsidian
    vscode
    claude-code
    lshw
    dmidecode
    alacritty
    piper
    libreoffice
    jq
    gnumake
    containerlab # run via `sudo containerlab`/`sudo clab`, needs netns/veth privileges
    libnotify
    plan9port
    go
    gcc

    # surf browser build deps (see ~/Workspace/surf/config.mk)
    # .dev outputs are needed too: systemPackages only installs the
    # default "out" output, but headers/.pc files live in "dev"
    pkg-config
    libx11
    libx11.dev
    gtk3
    gtk3.dev
    gcr
    gcr.dev
    webkitgtk_4_1
    webkitgtk_4_1.dev
    glib
    glib.dev
  ];
}
