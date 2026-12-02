# shadow

useradd и passwd для Windows, с опциями shadow-utils.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | users |
| bin | `passwd` `useradd` |
| depends | [acct][] [argp][] [bdb][] |
| license | MIT |

`useradd` создаёт локальную учётную запись с опциями shadow-utils (`-c`, `-d`, `-g`, `-G`, `-m`, `-s`, `-u`, `-D` для значений по умолчанию). `passwd` меняет пароль, блокирует и разблокирует запись, задаёт срок действия. Обеим нужны права администратора для всего, кроме `--help`; `BANIX_DRYRUN=1` печатает, что они сделали бы.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install shadow
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
