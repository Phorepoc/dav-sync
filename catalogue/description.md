> A small C library that syncs contacts and calendars with any standard CalDAV or CardDAV server.
>
> — [dav-sync](https://github.com/Phorepoc/dav-sync)

phedav keeps the phone's address book and calendar in step with a server you run yourself, such as Radicale,
Nextcloud or Stalwart. It finds your address books and calendars from the server's address, syncs in both directions,
and sends only what changed. The connection uses TLS 1.2 or 1.3, and the server's certificate is checked against a CA
bundle or pinned.

This is a first version without an app of its own: phedav is a command-line program. You give it the server, user and
an app password (on the command line, or in a text file with `--args`), and it syncs once. It refuses to delete more
than a few items in one run unless you allow it, and `--dry-run` shows what it would do without changing anything.

Use an app password and https, never your main password over plain http. Please keep a backup of your contacts before the
first sync: this is an early release, and so far it has been run on a PC image of Phorepoc OS against a Radicale server.
