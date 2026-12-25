# web-app: running it for real

This guide is read in Phase 2, to choose where the product will run, and in
Phase 5, to put it into real use. It lists the ways a `web-app` product can
run, with their trade-offs, then the backup and update procedures that apply
to all of them. The option chosen, and its exact procedures, are written into
the project's `docs/engineering/operations.md`.

Where the product runs, what it costs and where the data lives are
boundary decisions for the Product Owner. Setting it up is the agent's own
work, done with the care of delicate work (see `docs/process/agent-modes.md`):
the Product Owner is guided only through accounts, payments and passwords.

## Option A: on the owner's own computer

The application runs in the background on the Product Owner's computer,
listening only on `127.0.0.1`, and starts when they log in. They open it
from a browser bookmark.

- **Good for**: one person, sensitive data that should not leave their
  computer, no running costs.
- **Limits**: usable only from that computer; if the computer is lost, only
  the backups remain.
- **Setup**: production never runs from the folder where the product is
  developed, where branches change and builds are rebuilt. It runs from a
  separate clone, checked out at a release tag, in the user's
  application-data folder (`~/Library/Application Support/<project>/` on
  macOS, `%LOCALAPPDATA%\<project>\` on Windows, `~/.local/share/<project>/`
  on Linux), with its own `.env` whose `DATABASE_PATH` points to a `data/`
  folder there. A background service runs `npm start` in that clone: a
  launchd agent on macOS (`~/Library/LaunchAgents/`), a Task Scheduler task
  at log-on on Windows, a systemd user service on Linux.
- **Never in a synchronised folder**: the clone and its data stay out of
  folders that a cloud service synchronises (such as iCloud Drive or
  OneDrive), unless the Product Owner decided otherwise; that would move
  the data online, a boundary decision.
- **Security**: the computer's disk encryption must be on (FileVault,
  BitLocker or LUKS), and the user account has a password.

## Option B: on a machine in the office network

The same as option A, on one office machine, reachable by the other
computers of the office network.

- **Good for**: a small team in one place.
- **Limits**: the machine must stay on; access from outside the office
  needs a VPN.
- **Extra requirements**: authentication becomes mandatory, the server
  listens on the office network (delicate work), and HTTPS is set up with a
  certificate the office computers trust.

## Option C: on a small private server

The application runs on a rented server, behind a reverse proxy that
provides HTTPS (Caddy is the simplest), with the SQLite file on persistent
storage.

- **Good for**: access from anywhere and from several devices.
- **Limits**: a monthly cost, and the responsibility for an internet-facing
  service.
- **Extra requirements**: authentication is mandatory; the provider and the
  data centre location must fit the law that governs the data (for
  personal data of people in the EU, an EU location and a data processing
  agreement with the provider); continuous backups with Litestream to object
  storage in the same jurisdiction; automatic security updates of the
  operating system; an uptime check on `/health`.

## Backups (every option)

- Back up with SQLite's online backup (better-sqlite3's `backup()`, or
  `VACUUM INTO`), never by copying the file while the application runs.
- Keep daily copies for a week, weekly copies for a month and monthly
  copies for a year, in a place other than the machine that runs the
  product: an external disk, a second machine, or object storage. Storing
  backups online is a boundary decision when the data is personal.
- Encrypt backups that contain personal data.
- **Restore drill**: restore the latest backup into a separate folder,
  start a second copy of the application on it with a different `PORT` and
  `DATABASE_PATH`, and check that the latest data is there. Do it at the
  first release, then every three months, and record the date in
  `docs/engineering/operations.md`.

## Updating to a new version

1. Merge the changes into `main` and tag the release (`v1.4.0`).
2. On the machine that runs the product: take a backup.
3. In the production clone (never the development folder): fetch the tag,
   check it out, run `npm ci`, then `npm run build`.
4. Restart the background service. Pending migrations run at start-up,
   after an automatic pre-migration copy.
5. Check `/health`, and open the product to check the changed features.
6. **Going back**: stop the service, check out the previous tag, run
   `npm ci` and `npm run build`, restore the pre-migration copy as the
   database, and start the service again.

## Monitoring

- Option A: nothing beyond `/health`; the Product Owner reports problems to
  the agent.
- Options B and C: an uptime check on `/health`, and the server logs kept
  for thirty days. Logs never contain personal data.
