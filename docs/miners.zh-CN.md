# 主流 PRL 矿工软件接入指南

[English](miners.md) | 简体中文

所有支持 PearlHash (`PRL`) 的 NVIDIA / AMD 矿工软件，只需将矿池地址指向本代理本地地址（默认 `127.0.0.1:3333`）即可实现 **零代码适配、0 停机热切池与 0 stale 份额保护**。

> 将下方 `<YOUR_PRL_WALLET>` 替换为你的 PRL Taproot 钱包地址（`prl1p...`），`<RIG_NAME>` 替换为矿机名称。代理自动兼容 `.` 与 `/` 分隔符及对象/数组认证。

---

## 1. SRBMiner-Multi（NVIDIA + AMD）
```bat
SRBMiner-MULTI.exe --algorithm pearlhash ^
  --pool 127.0.0.1:3333 ^
  --tls false ^
  --wallet <YOUR_PRL_WALLET>.<RIG_NAME> ^
  --password x
```

## 2. PeakMiner（NVIDIA）
```bat
peakminer.exe --coin pearl ^
  --url 127.0.0.1:3333 ^
  --user <YOUR_PRL_WALLET>.<RIG_NAME> ^
  --pass x
```

## 3. BZMiner（NVIDIA + AMD + Intel）
```bat
bzminer.exe -a pearl ^
  -p stratum+tcp://127.0.0.1:3333 ^
  -w <YOUR_PRL_WALLET> ^
  --worker <RIG_NAME>
```
- 注意：BZMiner 用 **`-p`** 指定矿池地址（不是 `-o`）。

## 4. OneZeroMiner（NVIDIA）
```bat
onezerominer.exe -a pearlhash ^
  -o 127.0.0.1:3333 ^
  -w <YOUR_PRL_WALLET>.<RIG_NAME> ^
  -p x
```

## 5. SpinelMiner（AMD RDNA4 / Intel）
```bat
spinelminer.exe -a pearl ^
  -o stratum+tcp://127.0.0.1:3333 ^
  -u <YOUR_PRL_WALLET> ^
  --worker <RIG_NAME> ^
  --pool-dialect kryptex ^
  -p x
```
- **关键注意**：必须写 `stratum+tcp://` 且必须带 `--pool-dialect kryptex`。

## 6. redPeaRL（AMD RX 9070 / 9060 RDNA4）
```toml
pool = "stratum+tcp://127.0.0.1:3333"
wallet = "<YOUR_PRL_WALLET>"
worker = "<RIG_NAME>"
password = "x"
```

## 7. KRig（NVIDIA + AMD — v1.8.2 真机实测通过）
```bat
krig-miner.exe --coin pearl ^
  --url stratum+tcp://127.0.0.1:3333 ^
  --user <YOUR_PRL_WALLET>/<RIG_NAME> ^
  -p x ^
  --api-port 12000
```
- 已实测 KRig v1.8.2 原生支持 `stratum+tcp://127.0.0.1:3333`，自动拆分 `/` 格式并支持 `--api-port 12000` 本地实时算力自动读取。
