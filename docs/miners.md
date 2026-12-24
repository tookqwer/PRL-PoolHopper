# Supported PRL Miners Configuration Guide

English | [简体中文](miners.zh-CN.md)

Point any PearlHash (`PRL`) NVIDIA or AMD miner to the local proxy (`127.0.0.1:3333` by default) for **zero-code compatibility, zero-downtime pool hopping, and 0 stale share protection**.

> Replace `<YOUR_PRL_WALLET>` with your PRL Taproot address (`prl1p...`) and `<RIG_NAME>` with your worker name. Both `.` and `/` separators as well as object/array auth are normalized automatically before forwarding upstream.

---

## 1. SRBMiner-Multi (NVIDIA + AMD)
```bat
SRBMiner-MULTI.exe --algorithm pearlhash ^
  --pool 127.0.0.1:3333 ^
  --tls false ^
  --wallet <YOUR_PRL_WALLET>.<RIG_NAME> ^
  --password x
```
- Tip: Explicitly keep `--tls false` for local loopback TCP. Optional fixed difficulty: `--password d=2097152`.

---

## 2. PeakMiner (NVIDIA)
```bat
peakminer.exe --coin pearl ^
  --url 127.0.0.1:3333 ^
  --user <YOUR_PRL_WALLET>.<RIG_NAME> ^
  --pass x
```
- Tip: Both default object auth and `--legacy-auth` array auth are supported; `mining.subscribe` and `keepalive` are handled locally.

---

## 3. BZMiner (NVIDIA + AMD + Intel)
```bat
bzminer.exe -a pearl ^
  -p stratum+tcp://127.0.0.1:3333 ^
  -w <YOUR_PRL_WALLET> ^
  --worker <RIG_NAME>
```
- Note: BZMiner uses **`-p`** for the pool URL (not `-o`). Both `wallet/worker` and `wallet.worker` are split cleanly upstream.

---

## 4. OneZeroMiner (NVIDIA)
```bat
onezerominer.exe -a pearlhash ^
  -o 127.0.0.1:3333 ^
  -w <YOUR_PRL_WALLET>.<RIG_NAME> ^
  -p x
```
- Tip: No `--no-cert-validation` needed locally — upstream TLS verification is handled by the proxy.

---

## 5. SpinelMiner (AMD RDNA4 / Intel)
```bat
spinelminer.exe -a pearl ^
  -o stratum+tcp://127.0.0.1:3333 ^
  -u <YOUR_PRL_WALLET> ^
  --worker <RIG_NAME> ^
  --pool-dialect kryptex ^
  -p x
```
- **Important**:
  1. Always include the `stratum+tcp://` prefix (bare `host:port` defaults to TLS in SpinelMiner).
  2. Always pass **`--pool-dialect kryptex`** (otherwise SpinelMiner exits with `no dialect for host 127.0.0.1`).

---

## 6. redPeaRL (AMD RX 9070 / 9060 RDNA4)
In `redpearl.toml`:
```toml
pool = "stratum+tcp://127.0.0.1:3333"
wallet = "<YOUR_PRL_WALLET>"
worker = "<RIG_NAME>"
password = "x"
```
Or via CLI:
```bat
redpearl-miner.exe --pool stratum+tcp://127.0.0.1:3333 --wallet <YOUR_PRL_WALLET> --worker <RIG_NAME> --password x
```

---

## 7. KRig (NVIDIA + AMD — Live GPU Tested v1.8.2)
```bat
krig-miner.exe --coin pearl ^
  --url stratum+tcp://127.0.0.1:3333 ^
  --user <YOUR_PRL_WALLET>/<RIG_NAME> ^
  -p x ^
  --api-port 12000
```
- Verified on KRig v1.8.2: supports `stratum+tcp://127.0.0.1:3333` natively, `WALLET/WORKER` slash format is automatically split into bare `wallet` + `worker` upstream (preventing LuckyPool's slash error), and `--api-port 12000` is auto-detected by the dashboard for real-time hashrate.

---

## LAN Multi-Rig Setup
1. Set `[proxy] listen = "0.0.0.0:3333"` in `config.toml` and allow TCP port `3333` in Windows Firewall on your trusted LAN.
2. Point all rigs to `stratum+tcp://<PROXY_LAN_IP>:3333`.
3. Each rig gets an independent Stratum session and hot-switches together with zero downtime.
