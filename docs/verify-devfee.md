# Transparent 0.5% DevFee — Independent Verification Guide

PRL-PoolHopper distributes a closed-source native Windows binary (similar to lolMiner / Rigel / BZMiner) to protect the 0.5% developer fee while keeping every fee transition **100% transparent and independently verifiable**.

---

## 1. Exact DevFee Schedule

- **Rate**: `0.500%` (`60 seconds` per `12,000 seconds` / `200 minutes`).
- **Timing**: First 1-minute window starts **5 minutes (`300s`) after launch**, then repeats every **200 minutes** (`00:05-00:06`, `03:25-03:26`, `06:45-06:46`, ...).
- **Pool**: Always mines on a **PPS+ base pool** (`peryn` or `kryptex`), never on LuckyPool PROP.
- **Zero Downtime**: Uses the same hot-switch engine — your miner never disconnects or restarts, and in-flight shares submitted during the 10-second grace window remain credited to their original owner.

---

## 2. Verify Binary Integrity

Before running `prl-poolhopper.exe`, compare its SHA-256 hash against `SHA256SUMS.txt` published on the GitHub Release page:

```powershell
Get-FileHash .\prl-poolhopper.exe -Algorithm SHA256
```

You can also inspect `Setup-Miner.bat` directly in Notepad — it is 100% plaintext and never modifies your wallet address.

---

## 3. Verify Live via Dashboard & Console Logs

1. Open `http://127.0.0.1:13380/status` at any time and inspect:
   - `devfee.target_fee_percent`: `0.5`
   - `devfee.actual_fee_percent`: exact time-weighted cumulative ratio (`~0.500%` after each full 200-minute cycle)
   - `hopper.devfee_shares_accepted` vs `hopper.user_shares_accepted`
2. Watch the console log — every transition explicitly prints `DevFeeWindowEnter` and `DevFeeWindowExit` with cumulative fee percentage and accepted DevFee share count.

---

## 4. Independent Verification via Wireshark / Packet Capture

For zero-trust verification without relying on the proxy's own logs:

1. Start Wireshark on your active network interface with display filter:
   ```text
   tcp.port == 3333 || tcp.port == 3443 || tcp.port == 7048 || tcp.port == 8048 || tcp.port == 3360
   ```
2. Observe TCP session timelines over a 200+ minute run:
   - Your own wallet maintains the primary upstream connection for **199 minutes** per cycle (99.5% of total runtime);
   - Exactly **once every 200 minutes** (starting at minute 5), a single 60-second upstream session opens to the configured PPS+ base pool and closes cleanly after the grace period.
3. For plain-TCP verification (e.g. setting `tls = false` temporarily on Peryn port `3333`), you can inspect `mining.authorize` frames directly in Wireshark to confirm your wallet is sent for 99.5% of mining time.
