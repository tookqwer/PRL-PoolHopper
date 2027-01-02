# PRL-PoolHopper — Yield-Boost Add-On Proxy for Pearl (PRL) Miners

English | [简体中文](README.zh-CN.md)

> [!IMPORTANT]
> **Not a standalone miner — requires your own compatible PRL miner!**  
> PRL-PoolHopper cannot mine on its own; it is a lightweight **companion Stratum proxy** that must run alongside one of the compatible PRL miners below (**SRBMiner-Multi / BZMiner / KRig / SpinelMiner / redPeaRL / PeakMiner / OneZeroMiner**).  
> Simply point your miner's pool URL to `127.0.0.1:3333` — **no miner swap, no OC/GPU changes, zero restarts** — to automatically route hashrate between **Kryptex (PPS+, default) / Peryn (PPS+, 1% fee)** and **LuckyPool (PROP)** and target an estimated **~5%–15% extra PRL yield** *(dynamic estimate, not fixed or guaranteed; actual uplift varies with pool luck, competing hopping hashrate, effective pool fees, and payout rule changes)*. All balances shown on the dashboard (`http://127.0.0.1:13380/`) are strictly queried from **your own connected miner wallet**.

```text
[Your Existing PRL Miner]  ──(127.0.0.1:3333)──▶  [PRL-PoolHopper]  ──(0-Downtime Hot-Switch)──▶  Kryptex / Peryn (PPS+) ⇄ LuckyPool (PROP)
  (Unchanged · Same OC)                             (Just add this)                                 (Extra Yield Automatically)
```

![PRL-PoolHopper Daily Yield Estimate Preview](docs/assets/yield-estimate-preview.png)
*Illustrative preview of the built-in Web Dashboard yield panel (`http://127.0.0.1:13380/`); actual session uplift varies continuously with network conditions, pool luck, and fees.*

Native single-file Rust executables for **Windows x64** and **static Linux x64 (`musl`, zero glibc dependency — HiveOS / RaveOS / mmpOS ready)**.

---

## Why Use PRL-PoolHopper?

- **True Zero-Downtime Hot-Switching & 0 Stale Protection**: Pre-connects and receives the target pool's first job before switching your miner seamlessly. The previous pool stays open for a 10-second grace window so in-flight shares are routed back to the original pool — 0 disconnects, 0 restarts, 0 wasted hashrate.
- **Global Auto Lowest-Latency Routing, Built-in DoH & TUN Auto-Detection**: Defaults to `host = "auto"` — concurrently probes Asia, Europe, and US pool servers on startup and connects to the lowest-latency node for your location, with built-in DoH (Cloudflare / AliDNS / Google) and automatic TUN / Fake-IP (`198.18.0.0/15`) proxy compatibility.
- **Universal NVIDIA & AMD Miner Support**: Works out of the box with mainstream PRL miners simply by pointing them to `127.0.0.1:3333` — plus a 100% plaintext one-click setup script (`Setup-Miner.bat`).
- **Kryptex Default + One-Click 0-Downtime PPS+ Base Switch (Kryptex ⇄ Peryn)**: Starts on **Kryptex** (the #1 PRL pool) by default with **Peryn** (1% fee) as automatic failover backup — and lets you hot-switch between **`Kryptex (3%)`** and **`Peryn (1%)`** anytime with **1 click in the Web UI** (`http://127.0.0.1:13380/`, auto-saved to `config.toml`) or via CLI (`--base-pool peryn`).
- **Live Daily Yield, Dual-Pool Balances & 20s Miner-Style Console Panel**: Built-in Web Dashboard at `http://127.0.0.1:13380/` (English default + instant `EN / 中文` toggle) AND a live colored console status panel printed every **20 seconds** — showing both familiar miner stats (real-time GPU hashrate, core/hotspot/memory temps, power & GH/J efficiency, accepted/stale shares) and PRL-PoolHopper exclusives (real active pool, LuckyPool round progress, hot-switch count, Static vs Hopper daily yield gain, and Confirmed + Unconfirmed balances across both pools).
- **Transparent 0.5% DevFee**: Fixed 0.5% time-based schedule on a PPS+ base pool, fully visible in logs and `/status`, independently verifiable via Wireshark.

---

## Supported PRL Miners (GPU-Agnostic Stratum Proxy)

Because PRL-PoolHopper operates purely at the Stratum protocol layer, it works with **NVIDIA, AMD, and Intel** rigs identically.

| Miner | GPU Support | Verification Status | Local Hashrate API Auto-Detect |
| :--- | :---: | :---: | :---: |
| **SRBMiner-Multi** | NVIDIA + AMD | Live Verified (`4.0.0`) | Auto (`127.0.0.1:21550` with `--api-enable`) |
| **BZMiner** | NVIDIA + AMD + Intel | Live Verified (`v101.00`) | Auto (`127.0.0.1:4014/status`) |
| **KRig** | NVIDIA + AMD | Live Verified (`v1.8.2`) | Auto (`127.0.0.1:12000/` with `--api-port 12000`) |
| **SpinelMiner** | AMD / Intel | Live Verified (`v0.6.1`, all 3 pools) | Auto (`127.0.0.1:4067/status`) |
| **redPeaRL** | AMD (RDNA4) | Live Verified (`0.7.0-beta.8.8`) | Auto (`127.0.0.1:4068/api/status`) |
| **PeakMiner** | NVIDIA | Protocol Verified (object & `--legacy-auth`) | Config / Web UI input |
| **OneZeroMiner** | NVIDIA | Protocol Verified | Auto (`127.0.0.1:4068`) |

Detailed copy-paste launch templates for all 7 miners: [docs/miners.md](docs/miners.md).

---

## 30-Second Quick Start

### Option A: One-Click Guided Setup (Recommended)
1. Download `PRL-PoolHopper-v1.0.3-win-x64.zip` from [Latest Releases](https://github.com/tookqwer/PRL-PoolHopper/releases/latest), verify `SHA256SUMS.txt`, and extract it.
2. Double-click **`Setup-Miner.bat`** *(100% plaintext script — right-click -> Edit to inspect every line)*.
   - Automatically detects your running PRL miner or lets you pick your `.bat` / `redpearl.toml`;
   - Pops up a confirmation dialog showing the exact before/after change (**never modifies your wallet address**);
   - Backs up your original file (`*.prl-poolhopper.bak`) and generates **`Start-Mining-With-Hopper.bat`** + **`Restore-Miner-Config.bat`**.
3. Double-click **`Start-Mining-With-Hopper.bat`** and open **`http://127.0.0.1:13380/`**.

### Option B: Manual Setup
1. Double-click **`prl-poolhopper.exe`** (auto-creates `config.toml` next to the `.exe` on first launch and listens on `127.0.0.1:3333`).
2. Point your PRL miner's pool URL to `stratum+tcp://127.0.0.1:3333` (see [docs/miners.md](docs/miners.md)).
3. Open **`http://127.0.0.1:13380/`** to monitor live pool status and yield comparison.

### Option C: Linux / HiveOS / RaveOS (systemd Service)
1. Download `PRL-PoolHopper-v1.0.3-linux-x64.tar.gz` from [Latest Releases](https://github.com/tookqwer/PRL-PoolHopper/releases/latest) and extract it on your rig or LAN host.
2. Run `sudo bash install-linux.sh` (add `--base peryn` to start on Peryn 1% fee, or `--lan` for a multi-rig farm) — installs an auto-starting `systemd` service while keeping HiveOS native OC, fans, and watchdogs untouched.
3. Point your HiveOS Flight Sheet miner URL to `127.0.0.1:3333` (or `<PROXY_LAN_IP>:3333`). Full guide: [docs/hiveos.md](docs/hiveos.md).

### Useful CLI Commands
```powershell
.\prl-poolhopper.exe check-config --config config.toml
.\prl-poolhopper.exe --self-test
.\prl-poolhopper.exe run --config config.toml
.\prl-poolhopper.exe run --config config.toml --base-pool peryn
```

---

## How Pool Routing Works

- Uses **Kryptex (PPS+)** as your default baseline (with **Peryn (PPS+, 1% fee)** ready as automatic failover backup), and lets you hot-switch your primary PPS+ base pool anytime with 1 click in the Web UI (`http://127.0.0.1:13380/`) or `--base-pool peryn|kryptex`.
- Continuously monitors **LuckyPool (PROP)** round state and automatically hot-switches your hashrate to LuckyPool during favorable early-round windows — targeting an estimated **~5%–15% expected net yield uplift** compared to staying on a static PPS+ pool *(this figure is a non-fixed theoretical/observed range that varies continuously with network hashrate, pool luck, effective fees, and competing hoppers)*.
- **How long to run to see a steady uplift?** LuckyPool averages ~1 block every ~45–60 minutes (~24–30 rounds/day), and PROP rounds carry short-term block-luck variance (a long round on startup can delay the first hop by 1–3 hours). Run continuously for **~12–24 hours** (~15–30 rounds) for the `http://127.0.0.1:13380/` dashboard estimate to settle, and **~48–72 hours (2–3 days)** to observe a consistent net uplift in actual combined payouts across both pools.
- Seamlessly returns to your PPS+ base pool once round efficiency declines, incorporating small per-instance randomization to reduce crowd contention and automatic failover isolation if any upstream pool becomes unreachable.
- All user-facing thresholds and fee settings can be tuned in `config.toml`.

---

## Transparent 0.5% DevFee & Independent Verification

- **Schedule**: First 1-minute DevFee window runs **5 minutes after launch**, followed by **1 minute every 200 minutes** (`60s / 12000s = 0.500%` per full cycle), always routed to a PPS+ base pool (`peryn` or `kryptex`).
- **Verify it yourself**: Full step-by-step verification guide (logs, `/status` JSON, SHA256, and Wireshark packet capture) in [docs/verify-devfee.md](docs/verify-devfee.md).

---

## FAQ

- **Windows Defender / Antivirus warning?**  
  Mining binaries are frequently flagged heuristically. Always download only from official GitHub Releases, verify `SHA256SUMS.txt`, and check the VirusTotal scan link attached to each release.
- **How do I undo changes made by `Setup-Miner.bat`?**  
  Double-click the generated `Restore-Miner-Config.bat` (or restore the `*.prl-poolhopper.bak` backup file).
- **Can multiple LAN rigs share one proxy?**  
  Yes — set `[proxy] listen = "0.0.0.0:3333"` in `config.toml` on a trusted LAN and point rigs to `<PROXY_LAN_IP>:3333`. Note that connected rigs currently share a single upstream worker name per proxy instance.
- **How do I pin a specific region instead of `auto`?**  
  Replace `host = "auto"` in `config.toml` with any regional endpoint listed in the comments (Asia, Europe, US).

---

## Disclaimer

- Expected yield improvements depend on network conditions, pool fee structures, luck variance, and pool payout rules (pools may change payout schemes at any time). No excess profit is guaranteed.
- Always double-check your wallet address and configuration before running in production. Use at your own risk.
