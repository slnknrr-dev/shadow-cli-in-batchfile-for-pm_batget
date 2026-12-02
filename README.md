# shadow

useradd and passwd for Windows, with shadow-utils options.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | users |
| bin | `passwd` `useradd` |
| depends | [acct][] [argp][] [bdb][] |
| license | MIT |

`useradd` creates a local account with the options of shadow-utils (`-c`, `-d`, `-g`, `-G`, `-m`, `-s`, `-u`, `-D` for the defaults). `passwd` changes a password, locks and unlocks an account, and sets expiry. Both need administrator rights for anything but `--help`; `BANIX_DRYRUN=1` prints what they would do.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install shadow
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
