# iproute2

ip и ss для Windows: устройства, адреса, маршруты, соседи и сокеты.

| field | value |
|---|---|
| kind | cli |
| version | 0.2.0 |
| category | net |
| bin | `ip` `ss` |
| depends | [argp][] [ifname][] |
| license | MIT |

`ip` с объектами iproute2: `ip link`, `ip addr` (`a`), `ip route` (`r`), `ip neigh` (`n`), с `-4`, `-6`, `-br`, `-o` и `-c`; `ip addr add`, `ip route add` и `ip link set` меняют настройки.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

`ss` показывает сокеты из `netstat -ano` в формате iproute2: `-t -u -l -a -p -4 -6 -H -n` и `-s` для сводки; `-p` называет процесс (`users:(("svchost.exe",pid=1668,fd=0))`). Recv-Q и Send-Q всегда 0: Windows их не сообщает.

## Установка

```bat
batget install iproute2
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ifname]: https://github.com/slnknrr-dev/ifname-lib-in-batchfile-for-pm_batget
