# Server Health Monitoring Script

A lightweight Bash script that prints a quick health snapshot of a Linux host in a single run: CPU usage, memory, disk utilization, and the top processes consuming resources.

It is meant for fast, human-readable triage over SSH or in a terminal — the kind of first look you take when a machine feels slow or a service is misbehaving.

## What it reports

| Check | Details |
| --- | --- |
| CPU usage | Summary line from `top` in batch mode |
| Memory usage | Total, used, and free in MB, with used/free percentages |
| Disk usage | Total, used, and available space on the root filesystem (`/`), with percentages |
| Top 5 processes by CPU | PID, user, and CPU percentage |
| Top 5 processes by memory | PID, user, memory percentage, and resident set size (RSS) |

## Requirements

- Linux with `bash`
- `top`, `ps`, `free`, `df` (procps + coreutils)
- `awk`

Tested on Ubuntu, including WSL2.

## Usage

```bash
git clone https://github.com/ArianAkb/monitoring-script.git
cd monitoring-script
chmod +x server-stats.sh
./server-stats.sh
```

The script takes no arguments and only reads system state — it does not modify anything on the host.

## Example output

```text
%Cpu(s):  0.0 us,  0.0 sy,  0.0 ni,100.0 id,  0.0 wa,  0.0 hi,  0.0 si,  0.0 st
Total: 7639MB | Used: 712MB (9.32%) | Free: 6319MB (82.72%)
Root (/) -> Total: 1031019MB | Used: 4937MB (0.5%) | Free/Avail: 973638MB (94.4%)
    PID USER     %CPU
      1 root      6.0
    311 root      5.4
     87 root      2.2
    171 root      2.1
    167 root      2.0
    PID USER     %MEM   RSS
    311 root      1.2 99320
    287 root      0.6 47260
    171 root      0.5 46492
    275 root      0.4 32676
    167 root      0.3 29648
```

## How it works

1. **CPU** — `top -bn1` runs `top` in batch mode, so it produces a single non-interactive sample that is safe to use from scripts, cron, or a remote SSH session. The `%Cpu(s)` summary line is extracted with `grep`.
2. **Memory** — `free -m` reports in megabytes. `awk` reads the `Mem:` row (`NR==2`), takes total/used/free, and computes percentages with `printf`.
3. **Disk** — `df -m /` limits the check to the root filesystem. `awk` again computes used and available percentages, so the output is readable at a glance instead of requiring mental math.
4. **Processes** — `ps -eo pid,user,%cpu --sort=-%cpu` and `ps -eo pid,user,%mem,rss --sort=-%mem` sort descending; `head -n 6` keeps the header plus the top five.

Keeping the formatting work in `awk` means the script has no dependencies beyond standard Linux userland.

## Scheduling with cron

The script works well as a periodic health log:

```cron
*/5 * * * * /home/arian/monitoring-script/server-stats.sh >> /var/log/server-stats.log 2>&1
```

Use absolute paths inside cron, since its environment does not load your shell profile.

## Limitations and next steps

- **Human-readable only.** There are no thresholds, exit codes, or history, so it is a spot-check tool rather than a monitoring system.
- **Root filesystem only.** Separate mounts (`/var`, `/home`) are not reported yet.
- **Possible additions:** load average, swap usage, network counters, a `--json` output mode, and threshold-based non-zero exit codes so an external check can act on the result.
- **Production path:** for continuous monitoring, the same metrics are better collected by `node_exporter` and scraped by Prometheus, then visualized in Grafana. This script is the quick manual equivalent.

## License

MIT
