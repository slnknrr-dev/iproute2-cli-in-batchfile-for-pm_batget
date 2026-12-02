# iproute2

ip для Windows: устройства, адреса, маршруты и соседи.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | net |
| bin | `ip` |
| depends | [argp][] [ifname][] |
| license | MIT |

`ip` с объектами iproute2: `ip link`, `ip addr` (`a`), `ip route` (`r`), `ip neigh` (`n`), с `-4`, `-6`, `-br`, `-o` и `-c`; `ip addr add`, `ip route add` и `ip link set` меняют настройки.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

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
