# Linux, HiveOS, RaveOS & Multi-Rig Farm Setup Guide

English | [简体中文](hiveos.zh-CN.md)

`PRL-PoolHopper` for Linux is compiled as a **fully static `x86_64-musl` ELF binary** (~2.2 MB) with **zero `glibc` dependency** — it runs on Ubuntu 18.04+, Debian, HiveOS, RaveOS, and mmpOS out of the box without touching your OS overclocks, fan curves, or watchdogs.

---

## 1. HiveOS Single-Rig Setup (Recommended — Keeps Native Flight Sheet & Overclocks)

Open **Hive Shell** (or SSH into your HiveOS rig) and run:

```bash
mkdir -p /tmp/prl-hopper && cd /tmp/prl-hopper
# Download PRL-PoolHopper-v1.0.0-linux-x64.tar.gz from GitHub Releases, then:
tar -xzf PRL-PoolHopper-v1.0.0-linux-x64.tar.gz
sudo bash install-linux.sh
```

This installs `prl-poolhopper` to `/opt/prl-poolhopper` and enables auto-start on boot via `systemd` (`127.0.0.1:3333`).

### Configure Your HiveOS Flight Sheet
Keep your existing miner (SRBMiner-Multi, BZMiner, KRig, PeakMiner, OneZeroMiner, SpinelMiner, or redPeaRL) and only change the **Pool URL** to local loopback:

| Miner in HiveOS | Pool URL Field | Extra Config Arguments |
| :--- | :--- | :--- |
| **SRBMiner-Multi** | `127.0.0.1:3333` | `--tls false` |
| **BZMiner** | `stratum+tcp://127.0.0.1:3333` | *(keep existing wallet/worker)* |
| **OneZeroMiner** | `127.0.0.1:3333` | *(no `--no-cert-validation` needed)* |
| **PeakMiner** | `127.0.0.1:3333` | *(standard wallet/worker)* |
| **KRig** | `stratum+tcp://127.0.0.1:3333` | `--coin pearl` |
| **SpinelMiner** | `stratum+tcp://127.0.0.1:3333` | `--pool-dialect kryptex` |

- Your HiveOS hashrate graphs, GPU temps, fan curves, OC profiles, and reboot watchdogs continue working 100% natively!
- Check live proxy logs anytime in Hive Shell:
  ```bash
  journalctl -u prl-poolhopper -f
  ```
- View dashboard from your browser (edit `/opt/prl-poolhopper/config.toml` -> `status.listen = "0.0.0.0:13380"` and run `systemctl restart prl-poolhopper`, then open `http://<RIG_LAN_IP>:13380/`).

---

## 2. Multi-Rig LAN Farm Mode (1 Proxy for 10+ HiveOS / Windows Rigs)

Instead of installing on every rig, run **one** `PRL-PoolHopper` instance on a dedicated Linux box / Raspberry Pi / primary rig on your LAN:

```bash
sudo bash install-linux.sh --lan
```

Then point **every rig's Flight Sheet** (HiveOS, RaveOS, mmpOS, or Windows) to:
```text
stratum+tcp://<PROXY_LAN_IP>:3333
```
All rigs connect with zero downtime and hot-switch together seamlessly. *(Note: rigs sharing one proxy instance currently report under a single upstream worker name.)*

---

## 3. Useful Management Commands (Linux / HiveOS)

```bash
# View service status
systemctl status prl-poolhopper

# Stream live logs
journalctl -u prl-poolhopper -f

# Edit config (e.g. switch base_pool between "peryn" and "kryptex")
nano /opt/prl-poolhopper/config.toml
systemctl restart prl-poolhopper

# Query JSON status locally
curl -s http://127.0.0.1:13380/status

# Uninstall service (preserves config.toml)
sudo bash install-linux.sh --uninstall
```
