# Contributing

Bug reports and small, focused pull requests are welcome. For anything larger, open an issue first.

Install Blood 0.0.19 and, for the window, Rust, as in [Build](README.md#build). `blood guide` explains
the language. Before you open a pull request, run what CI runs:

```
blood pkg fetch && blood check && blood test
blood build transfusion.main -o transfuse
blood build e2e.main -o transfuse-e2e
./transfuse-e2e run ./transfuse
cd app && cargo test --locked -- --include-ignored
```

Run the two `blood build` commands one after the other. The end-to-end tests need 10 GB of free disk;
`--only WORD` runs those with that word in their name. A change to the cryptography or the protocol
should come with a test against the reference client (`--wormhole PATH`).

## Releasing

Pushing a tag such as `v0.1.0` makes [release.yml](.github/workflows/release.yml) build the downloads
and put them in a draft release. The Mac one is then signed on a Mac that has a Developer ID
certificate and a `notarytool` profile, before the draft is published:

```
gh release download v0.1.0 --dir dist
IDENTITY="Developer ID Application: ..." PROFILE=... sh app/notarize.sh dist
gh release upload v0.1.0 dist/* --clobber
gh release edit v0.1.0 --draft=false
```
