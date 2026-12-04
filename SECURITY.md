# Security policy

Seashell publishes bootable container images that people run on their own
machines, so a report about something an image ships is as important as a report
about the recipes in this repository.

## Supported versions

Only the newest build of each image is supported. Images are rebuilt daily from
their recipe, and the `latest` tag always moves to the newest build, so an older
image is never patched in place: rebase to the current one with
`bootc upgrade`.

## Reporting a vulnerability

Report anything that affects a published image or this repository through
[GitHub's private vulnerability reporting](https://github.com/floatingskies/seashell/security/advisories/new),
not in a public issue. Include the image name and digest
(`bootc status` prints both), what you did, and what happened.

Do not send credentials, keys or private data. The build key is a repository
secret and is never part of the repository; `cosign.pub` only holds its public
half.

There is no bounty and no response-time promise: this is a personal project, so
reports are handled as time allows, and a fix ships in the next daily build.

## Verifying a download

Every image is signed with [Sigstore](https://www.sigstore.dev/)'s
[cosign](https://github.com/sigstore/cosign). Check an image before it runs:

```bash
cosign verify --key cosign.pub ghcr.io/floatingskies/seashell:latest
```

Live ISOs are built on demand from those images, so the same key covers them;
each release also carries a `sha256sum` checksum next to the file.

## What this repository does to stay safe

- Actions are pinned to commit SHAs, and the workflow token is read-only by
  default, so a compromised tag cannot change what a workflow runs.
- Dependabot watches the pinned actions and opens a pull request for each
  update; security updates are enabled, and secret scanning with push
  protection blocks a key from being committed.
- `main` requires the validation check and linear history, so a recipe that does
  not validate cannot land.
