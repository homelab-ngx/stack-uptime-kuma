# stack-uptime-kuma

[Uptime Kuma](https://uptime.kuma.pet), a monitor that checks websites,
ports and hosts and notifies you when one goes down, as a stack for
[homelab-ngx](https://github.com/homelab-ngx/homelab-ngx). It is built from
nixpkgs and keeps its data in SQLite.

## Getting started

1. Add the stack: `homelab stacks add github:homelab-ngx/stack-uptime-kuma`,
   or Add stack on the dashboard's Stacks page.
2. Approve the grants and start the stack.
3. Open `https://uptime.<your domain>` and make the admin account. Uptime
   Kuma has its own login.
4. Under Settings, Reverse Proxy, set Trust Proxy to Yes, so it logs the
   addresses of the people who sign in rather than the host's.

To move an existing install, stop the stack and copy its `data/` folder into
`/var/lib/private/uptime-kuma` in the stack, then start it.

## What it can check

The stack reaches the internet. Other stacks and the devices on your
network are closed to it until you open them:

- **Another stack:** link the two, with
  `homelab stacks link add uptime-kuma <stack>` or Other stacks on the
  stack's Access page. The linked stack then answers at its installed name,
  such as `http://immich:2283`, on the ports its firewall opens.
- **A device on your network:** add the address and port with
  `homelab stacks egress add uptime-kuma <address> <port>/tcp` or Added
  egress on the stack's Access page.

Neither needs a new commit or a restart. Ping monitors need the same opening
as any other check.

## Backup and restore

A backup run first starts `uptime-kuma-dump.service`, which copies the
database with SQLite's backup command to `/var/backup/uptime-kuma/kuma.db`.
The copy is what a backup should hold; the live `kuma.db` is left out.

To restore, stop `uptime-kuma.service`, put the backed-up `kuma.db` in
`/var/lib/private/uptime-kuma`, delete `kuma.db-wal` and `kuma.db-shm` there
if they exist, and start the service.

<!-- manifest:start -->
<!-- Made from homelab-stack.json. Change the manifest, not these lines. -->

## Grants

You approve each of these before the stack starts.

- Route: `uptime.<your domain>` to port 3001 in the stack.

## Backup

The stack recommends these folders. None is backed up until you add it to a backup.

- Database copy: `/var/backup/uptime-kuma` in the stack.
- Uptime Kuma data: `/var/lib/private/uptime-kuma` in the stack.
  - Without `/kuma.db*`. The live database. The database copy covers it.

A backup run starts `uptime-kuma-dump.service` in the stack and waits for it before it copies.

## Health

An update is kept when all of this holds, and rolled back when it does not.

- `uptime-kuma.service` is active.
- Port 3001 answers at `/api/entry-page`.

Manifest version 9, built with nixpkgs `nixos-unstable`. Runs on [homelab-ngx](https://github.com/homelab-ngx/homelab-ngx).

<!-- manifest:end -->

## License

MIT, see [LICENSE](LICENSE).
