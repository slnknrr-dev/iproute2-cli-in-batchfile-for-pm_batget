# iproute2

ip for Windows: devices, addresses, routes and neighbours.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.1 |
| category | net |
| bin | `ip` |
| depends | [argp][] [ifname][] |
| license | MIT |

`ip` with the objects of iproute2: `ip link`, `ip addr` (`a`), `ip route` (`r`), `ip neigh` (`n`), with `-4`, `-6`, `-br`, `-o` and `-c`; `ip addr add`, `ip route add` and `ip link set` change the configuration.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install iproute2
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ifname]: https://github.com/slnknrr-dev/ifname-lib-in-batchfile-for-pm_batget
