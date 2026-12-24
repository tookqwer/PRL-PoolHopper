# PRL-PoolHopper (Windows x64 / Linux / HiveOS)

[English](README.md) | 简体中文

> **目标提升约 +5% ~ +15% PRL 挖矿净收益** *（动态参考预估，非固定值、不作收益保证）* — **零停机本地 Stratum 跳池代理**  
> 在不重启矿工的前提下自动于 **Peryn (PPS+) / Kryptex (PPS+) ⇄ LuckyPool (PROP)** 之间无缝切换 *（实际增幅会随矿池出块运气、全网跳池算力规模、矿池实际费率及结算规则实时波动）*。  
> 原生 Rust 单文件，支持 **Windows x64** 与 **Linux x64 静态版（`musl` 零 glibc 依赖，开箱兼容 HiveOS / RaveOS / mmpOS）**。

---

## 核心亮点

- **真正 0 停机热切池 & 0 Stale 保护**：切池时先在后台预连目标池并拿到首个新任务再无缝下发，旧池连接保留 10 秒宽限期处理在途份额——不断线、不重启矿工、不掉算力。
- **全球最低延迟节点自动选定 + 内置 DoH**：默认 `host = "auto"`，启动时并发测速亚/欧/美节点自动选择最快服务器，内置 Cloudflare / AliDNS / Google DoH 防 DNS 污染。
- **主流 N/A 卡矿工全兼容**：仅需把矿工指向 `127.0.0.1:3333`，并附带 100% 明文弹窗确认的一键接入脚本 **`Setup-Miner.bat`**。
- **实时日收益对比仪表盘**：内置本地只读 `http://127.0.0.1:13380/`（默认英文，右上角一键切中文），直读矿工软件本机实时算力，实时对比 **死挖基底池** vs **跳池后实得预估日收益**（PRL / USDT）。
- **透明 0.5% DevFee**：固定 0.5% 时间抽水（走 PPS+ 基底池），全程日志与状态页公开可核验。

---

## 矿工软件支持矩阵（不限显卡平台）

由于 PRL-PoolHopper 工作在纯本地 Stratum 协议层，**NVIDIA / AMD / Intel 显卡矿机均通用**，无需修改矿工软件本身。

| 矿工软件 | 支持显卡 | 验证状态 | 本地实时算力 API 自动识别 |
| :--- | :---: | :---: | :---: |
| **SRBMiner-Multi** | NVIDIA + AMD | ✅ 实测通过（`4.0.0`） | 自动（`127.0.0.1:21550`，需开 `--api-enable`） |
| **BZMiner** | NVIDIA + AMD + Intel | ✅ 实测通过（`v101.00`） | 自动（`127.0.0.1:4014/status`） |
| **KRig** | NVIDIA + AMD | ✅ 实测通过（`v1.8.2`） | 自动（`127.0.0.1:12000/`，需开 `--api-port 12000`） |
| **SpinelMiner** | AMD / Intel | ✅ 三池实测通过（`v0.6.1`） | 自动（`127.0.0.1:4067/status`） |
| **redPeaRL** | AMD (RDNA4) | ✅ 实测通过（`0.7.0-beta.8.8`） | 自动（`127.0.0.1:4068/api/status`） |
| **PeakMiner** | NVIDIA | ✅ 协议兼容校验通过（支持对象与 `--legacy-auth`） | 配置 / 网页手动输入 |
| **OneZeroMiner** | NVIDIA | ✅ 协议兼容校验通过 | 自动（`127.0.0.1:4068`） |

完整接入模板见 [docs/miners.zh-CN.md](docs/miners.zh-CN.md)。

---

## 30 秒快速开始

### 方式 A：一键弹窗引导配置（推荐）
1. 从 Releases 下载 `PRL-PoolHopper-v1.0.0-win-x64.zip`，核对 `SHA256SUMS.txt` 后解压；
2. 双击 **`Setup-Miner.bat`**（100% 明文脚本，右键编辑可逐行检查）：
   - 自动识别运行中的 PRL 矿工或弹窗让你选择 `.bat` / `redpearl.toml`；
   - 弹窗展示精确改动对比由你点 **「Yes」** 确认（**绝不修改钱包地址**）；
   - 自动备份原文件为 `*.prl-poolhopper.bak`，并生成 **`Start-Mining-With-Hopper.bat`**（一键启动）与 **`Restore-Miner-Config.bat`**（一键还原）；
3. 双击 **`Start-Mining-With-Hopper.bat`**，浏览器打开 **`http://127.0.0.1:13380/`**。

### 方式 B：手动配置
1. 直接双击 **`prl-poolhopper.exe`**（首次启动自动在同目录生成 `config.toml` 并监听 `127.0.0.1:3333`）；
2. 将矿工矿池地址指向 `stratum+tcp://127.0.0.1:3333`（模板见 [docs/miners.zh-CN.md](docs/miners.zh-CN.md)）；
3. 打开 **`http://127.0.0.1:13380/`** 查看实时状态与日收益对比。

### 方式 C：Linux / HiveOS / RaveOS 矿机系统
1. 下载解压 `PRL-PoolHopper-v1.0.0-linux-x64.tar.gz`，执行 `sudo bash install-linux.sh`（矿场多机共用加 `--lan`）即可自动注册 `systemd` 开机自启服务；
2. 在 HiveOS 飞行表里把原矿工的矿池地址改为 `127.0.0.1:3333`（原生超频、风扇、看门狗 100% 保留）。详见 [docs/hiveos.zh-CN.md](docs/hiveos.zh-CN.md)。

---

## 跳池策略简述

- 以 **PPS+ 基底池**（Peryn 或 Kryptex，另一池自动作为故障热备）提供稳定收益底座；
- 持续监测 **LuckyPool (PROP)** 轮次状态，在有利的早期窗口自动 0 停机切入，参考净期望收益提升约 **+5% ~ +15%** *（此为动态参考区间而非固定值，实际表现随出块运气、参与跳池的全网算力及矿池费率/规则变动而变化）*；
- 当轮次收益效率回落时立即无缝切回 PPS+ 基底池，内置轻量随机抖动避免集中踩踏，并在矿池故障时自动熔断隔离与恢复。

---

## 透明 0.5% DevFee 与独立核验

- **规则**：首次开启 **5 分钟后** 切入第 1 次 `1 分钟` DevFee 窗口，之后每 **`200 分钟`** 切入 `1 分钟`（每完整周期精确 **`0.500%`**），固定走 PPS+ 基底池（Peryn 或 Kryptex）。
- **独立验证方法**：详见 [docs/verify-devfee.md](docs/verify-devfee.md)（支持日志、`/status` JSON 与 Wireshark 抓包复核）。

---

## 常见问题（FAQ）

- **Windows Defender 报毒怎么办？** 挖矿代理类程序易被启发式误报，请务必仅从官方 GitHub Releases 下载并核对 `SHA256SUMS.txt` 与 VirusTotal 报告。
- **怎么恢复原来的矿工脚本？** 双击自动生成的 `Restore-Miner-Config.bat` 或手动恢复 `*.prl-poolhopper.bak`。
- **多台局域网矿机怎么共用？** 在 `config.toml` 中将 `[proxy] listen = "0.0.0.0:3333"`，所有矿机指向 `<代理电脑IP>:3333`（多机共用同一代理时上游合并显示为同一 worker 名）。

---

## 免责声明

- 跳池收益受全网算力、矿池费率、运气波动与矿池结算规则变动影响，软件不保证固定超额收益；请自行核实钱包与配置，使用风险自担。
