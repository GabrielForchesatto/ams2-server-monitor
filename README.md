# AMS2 Server Monitor

[Português](README.pt-BR.md) · Part of [AMS2 ideas for Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza)

Records CPU, memory, upload and ping of the Automobilista 2 dedicated server during a race, once per second, to find out what causes a stutter. Two PowerShell scripts, with nothing to install.

## What it solves

When a race stutters, the cause may be the server, the PC or the internet. The monitor records the numbers of each one during the race.

This is the summary it gives after a race: two nights side by side, with the server's CPU, the upload, the ping, the busiest core and the free memory. It was made with the simulated files in [`amostras`](amostras); texts are in Brazilian Portuguese.

```text
Métrica (segundos com carga)                18/12 20:00  19/12 20:00
CPU do servidor, média (% de 1 núcleo)              8.4         11.6
Upload com carga, média (kbps)                   2560.8       3041.7
Ping internet com carga, p95 (ms)                    29           30
Núcleo mais carregado, média (%)                   75.8         76.1
RAM livre, média (MB)                              4098       4095.3
```

## Features

| Feature | Description |
|---|---|
| **One line per second** | Server's CPU and heaviest thread, busiest core, free memory, upload and internet ping |
| **Automatic start and stop** | Starts when the server opens and stops when it closes |
| **Comparison between races** | Two races side by side, to assess the effect of a setting such as `sleepActive` |

Measurement on a home PC (Ryzen 5 5600G, 17 drivers): about 9% of **one** processor core and 2.7 Mbps of upload. With `sleepActive` at 20 instead of 50, about 11%. In those races, neither the server nor the internet explained the stutters.

## Suggestions for the base game

1. These numbers on the server's own screen and in its API: CPU, upload, tick time and ping per driver.
2. A note in the documentation on how much CPU and upload to expect per driver, and what `sleepActive` and the other timing options change.
3. A warning in the log when a tick takes too long, with the addon responsible.

## Download

[Source code (zip)](https://github.com/GabrielForchesatto/ams2-server-monitor/releases/latest) in Releases is the whole project. There is no .exe: they are readable PowerShell scripts. For a version with charts, use [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## How to use

The monitor follows the **Automobilista 2 - Dedicated Server**, a separate application from the game. To install it: in Steam, open the **Library**, switch **Games** to **Tools** in the list filter and search for it.

1. Before the race, open `iniciar.bat`. It waits for the server, records to `dados` and stops when the server closes.
2. Afterwards, open `resumo.bat`.
3. To stop earlier, open `parar.bat`.

If the server is not in the default Steam folder: `.\monitor.ps1 -Servidor "<folder>"`.

With the samples:

```powershell
.\resumo.ps1 -Arquivo .\amostras\2026-12-19_2000_sleep20.csv -Comparar .\amostras\2026-12-18_2000_sleep50.csv
```

## Licence

[MIT](LICENSE). Community project, not affiliated with Reiza Studios. Automobilista 2 and its trademarks belong to their owners.
