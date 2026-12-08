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
      plan9port = prev.plan9port.overrideAttrs (old: {
        version = "0-unstable-2026-10-20";
        src = prev.fetchFromGitHub {
          owner = "9fans";
          repo = "plan9port";
          rev = "1f1396913fb5372408f442ed26933f5ae4b399cd";
          hash = "sha256-rvPFa5tBdHht+0kCweO9/TtY0IpJGN+9j3jTRSEdLSY=";
        };

        # Upstream's top-level build skips src/cmd/upas entirely (see
        # src/cmd/mkfile's $BUGGERED list), so acme's Mail has nothing to
        # mount. It also fails to link on GCC >=10: dat.h declares a few
        # globals (msgfreed, msgallocd, debug) without `extern`, relying on
        # pre-GCC10 "common symbol" linking that -fno-common (GCC's modern
        # default) rejects as multiple-definition errors. Bake -fcommon
        # into the already-generated build config and build it by hand.
        #
        # upas/fs always posts itself under the namespace name "upasfs"
        # (hardcoded, not configurable), so use `Mail -n upasfs` to match.
        postInstall = (old.postInstall or "") + ''
          export PLAN9=$out/plan9
          PFS=$PLAN9/src/cmd/upas/fs

          # plan9mbox (the backend for a plain local mbox file, used by
          # `-f`/the default /mail/box/$user/mbox) never sets mb->ctl, unlike
          # imap4mbox/pop3mbox. mbox.c's newmbox() only exposes a per-mailbox
          # "ctl" file when mb->ctl is set, so local mbox mailboxes never get
          # one - and acme's Mail unconditionally opens <mboxname>/ctl at
          # startup (mail.c), failing hard with "can't open mbox/ctl" for
          # every local-mbox setup. Add a trivial ctl handler and wire it in.
          sed -i '/#include "dat.h"/a char*\tplan9ctl(Mailbox*, int, char**);' $PFS/plan9.c
          sed -i '/mb->sync = plan9syncmbox;/a\\tmb->ctl = plan9ctl;' $PFS/plan9.c
          cat >> $PFS/plan9.c <<'CTLEOF'

char*
plan9ctl(Mailbox *mb, int argc, char **argv)
{
	if(argc < 1)
		return "bad control message";
	return nil;
}
CTLEOF

          # Patch CFLAGS with the normal sandbox PATH still in effect (GNU
          # sed, which supports -i); plan9port ships its own `sed` with no
          # -i support, so this must run before bin/ is prepended to PATH.
          sed -i "s/^CFLAGS='/CFLAGS='-fcommon /" $PLAN9/config
          # Prepend bin/ only for the duration of the mk calls below, then
          # restore PATH: plan9port also ships its own `date` (no `+%s`
          # support), and leaking bin/ onto PATH breaks stdenv's own
          # phase-timing bookkeeping (`date +%s`) that runs right after
          # this hook returns.
          __oldPath="$PATH"
          export PATH=$PLAN9/bin:$PATH
          ( cd $PLAN9/src/cmd/upas/common && mk install )
          ( cd $PFS && mk install )
          export PATH="$__oldPath"
        '';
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

    # mail: fetch Gmail/Outlook via IMAP into a local mbox for acme Mail,
    # authenticating with OAuth2 (see modules/packages.nix history / chat
    # for the oama+fdm setup)
    fdm
    oama
    libsecret # provides `secret-tool`, which oama's KEYRING backend shells out to

    # surf browser build deps (see ~/Workspace/surf/config.mk)
    # .dev outputs are needed too: systemPackages only installs the
    # default "out" output, but headers/.pc files live in "dev"
    pkg-config
    libx11
    libx11.dev
    gtk3
    gtk3.dev
    gcr_3
    gcr_3.dev
    webkitgtk_4_1
    webkitgtk_4_1.dev
    glib
    glib.dev
  ];
}
