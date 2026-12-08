{ pkgs, ... }:

{
  # Periodically pull Gmail into ~/mail/gmail.mbox for acme Mail (see
  # modules/packages.nix for the oama/fdm/plan9port setup this depends on).
  # fdm has no IMAP IDLE/push support, so this is a plain poll on a timer.
  systemd.user.services.fdm-fetch = {
    description = "Fetch mail via fdm";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.fdm}/bin/fdm -f %h/.fdm.conf fetch";
    };
  };

  systemd.user.timers.fdm-fetch = {
    description = "Periodically fetch mail via fdm";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "2min";
      OnUnitActiveSec = "5min";
    };
  };
}
