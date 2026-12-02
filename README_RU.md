# shadow

useradd и passwd для Windows, с опциями shadow-utils.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | users |
| bin | `useradd` `passwd` |
| depends | [argp][] [acct][] [bdb][] |
| license | MIT |

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install shadow
```

## Состояние

Код переносится сюда из banix. Релиза пока нет.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
