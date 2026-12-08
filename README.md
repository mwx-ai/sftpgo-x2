# Modified SFTPGo v2.7.6

This is the source of the changes made to [SFTPGo](https://github.com/drakkan/sftpgo) v2.7.6
(commit `62ae9ba3957e9ed52b44a4f885e805e2d7b35972`), modified on 2026-12-08. It is offered to users of the
service that runs this build, under the GNU AGPL v3.0 (see `LICENSE`).

- `pipeat-release-consumed.patch`: frees local data once it has been sent to object storage.
- `sftpgo-x2.patch`: upload slot limits, a shared quota across parallel uploads, a source notice at sign-in,
  and a 30 second sign-in limit.

Build: `docker build --platform linux/amd64 -t sftpgo-modified .`
