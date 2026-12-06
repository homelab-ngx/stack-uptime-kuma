{ pkgs, ... }:

# Uptime Kuma from nixpkgs' module, with its SQLite database.
#
# The module runs it with DynamicUser, so its data is in
# /var/lib/private/uptime-kuma (/var/lib/uptime-kuma is a link to it).
# Monitors, users and notifications are made in its own pages and live in
# kuma.db there.

let
  dataDir = "/var/lib/private/uptime-kuma";
  dumpDir = "/var/backup/uptime-kuma";

  # A copy of the running database made with SQLite's backup API, so a
  # backup never holds a database caught halfway through a write.
  dumpDb = pkgs.writeShellScript "uptime-kuma-dump" ''
    set -eu
    install -d -m 0700 ${dumpDir}
    if [ ! -e ${dataDir}/kuma.db ]; then
      echo "no database yet"
      exit 0
    fi
    ${pkgs.sqlite}/bin/sqlite3 ${dataDir}/kuma.db ".backup '${dumpDir}/kuma.db.tmp'"
    mv ${dumpDir}/kuma.db.tmp ${dumpDir}/kuma.db
  '';
in
{
  services.uptime-kuma = {
    enable = true;
    settings = {
      # Caddy and the health probe reach it on the stack's address.
      HOST = "0.0.0.0";
      PORT = "3001";
    };
  };

  systemd.services.uptime-kuma-dump = {
    description = "Copy Uptime Kuma's database for a backup";
    path = [ pkgs.coreutils ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = dumpDb;
    };
  };

  environment.systemPackages = [ pkgs.sqlite ];
}
