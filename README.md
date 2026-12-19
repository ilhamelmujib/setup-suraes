# setup-suraes

A GitHub Action that installs the [suraes](https://github.com/ilhamelmujib/suraes)
compiler on a Linux or macOS runner (x86-64 or AArch64) and adds it to `PATH`.

```yaml
steps:
  - uses: actions/checkout@v7
  - uses: ilhamelmujib/setup-suraes@v1
  - run: suraes test
```

A project made with `suraes new` already has this workflow in `.github/workflows/ci.yml`.

## Inputs

| Input | Default | Meaning |
|---|---|---|
| `version` | `latest` | The release to install, such as `0.5.0` |

## Outputs

| Output | Meaning |
|---|---|
| `version` | The version that was installed |

## What it does

It downloads `suraes-<version>-<target>.tar.gz` and `SHA256SUMS` from the
[release](https://github.com/ilhamelmujib/suraes/releases), checks the archive's SHA-256
sum, unpacks it into the runner's tool cache, and adds its `bin/` to `PATH`. `suraes`
links with the system C compiler (`cc`), which GitHub's Ubuntu and macOS runners have.

Intel macOS runners (`macos-15-intel`) need a release newer than 0.6.0: earlier
x86-64 macOS releases make AArch64 programs there.

Windows runners are not supported: suraes has no Windows release yet (it can build
Windows programs from Linux or macOS with `--target x86_64-windows`).
