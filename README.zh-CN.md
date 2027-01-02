# PRL-PoolHopper — PRL 矿工通用外挂增收代理（非矿工软件）

[English](README.md) | 简体中文

> [!IMPORTANT]
> **这不是独立的挖矿内核，必须搭配你自己已适配的 PRL 矿工软件一起使用！**  
> PRL-PoolHopper 本身不直接算哈希，是一个独立于矿工之外的**轻量本地跳池插件/代理**：需搭配下方已适配的矿工软件（**SRBMiner-Multi / BZMiner / KRig / SpinelMiner / redPeaRL / PeakMiner / OneZeroMiner**），保留你原有的钱包与显卡超频设置，只需额外运行本程序并将矿池地址改为 `127.0.0.1:3333`，即可在 **0 停机、不重启矿工** 的前提下自动于 **Kryptex (PPS+，默认) / Peryn (PPS+，1% 费率) ⇄ LuckyPool (PROP)** 之间无缝切换，目标获得约 **+5% ~ +15% 额外 PRL 收益** *（动态参考预估，非固定值、不作收益保证；实际增幅会随矿池出块运气、全网跳池算力规模、矿池实际费率及结算规则实时波动）*。本地网页 `http://127.0.0.1:13380/` 展示的双池余额均严格按**你本人矿工所连钱包**实时查询。

```text
[你原来的 PRL 矿工软件]  ──(指向 127.0.0.1:3333)──▶  [PRL-PoolHopper]  ──(0 停机自动热切)──▶  Kryptex / Peryn (PPS+) ⇄ LuckyPool (PROP)
  （软件/超频全不变）                                  （只需额外挂上）                          （自动多赚跳池收益）
```

![PRL-PoolHopper 每日收益预估对比预览](docs/assets/yield-estimate-preview.png)
*内置本地仪表盘（`http://127.0.0.1:13380/`）收益对比卡片示意预览；实际增幅随矿池运气、费率与全网算力实时波动。*

原生 Rust 单文件，支持 **Windows x64** 与 **Linux x64 静态版（`musl` 零 glibc 依赖，开箱兼容 HiveOS / RaveOS / mmpOS）**。

---

## 核心亮点

- **真正 0 停机热切池 & 0 Stale 保护**：切池时先在后台预连目标池并拿到首个新任务再无缝下发，旧池连接保留 10 秒宽限期处理在途份额——不断线、不重启矿工、不掉算力。
- **全球最低延迟节点自动选定 + 内置 DoH / TUN 代理自动兼容**：默认 `host = "auto"`，启动时并发测速亚/欧/美节点自动选择最快服务器；内置 Cloudflare / AliDNS / Google DoH 防 DNS 污染，并自动识别 Clash / Mihomo / Sing-box 等 TUN Fake-IP（`198.18.0.0/15`）环境原生走代理。
- **主流 N/A 卡矿工全兼容**：仅需把矿工指向 `127.0.0.1:3333`，并附带 100% 明文弹窗确认的一键接入脚本 **`Setup-Miner.bat`**。
- **默认第一大池 Kryptex + 网页一键 0 停机切换基底池（Kryptex ⇄ Peryn）**：开箱默认以 **Kryptex (PPS+)** 为主基底池、**Peryn (1% 低费率)** 为自动热备池；随时可在本地网页 `http://127.0.0.1:13380/` **一键 0 停机热切** `Kryptex (3%)` / `Peryn (1%)`（自动写回 `config.toml` 并即时刷新对应矿池余额），或通过启动参数 `--base-pool peryn` 指定。
- **实时日收益、双池余额 & 20 秒矿工风控制台面板**：内置本地网页仪表盘 `http://127.0.0.1:13380/`（默认英文，右上角一键切中文），同时在命令行窗口每 **20 秒** 自动输出一块彩色对齐的状态面板——无需开浏览器即可同时查看**原矿工核心数据**（实时算力、GPU 核心/热点/显存温度、功耗与能效 GH/J、有效/过期份额）以及**原矿工看不到的跳池专属信息**（当前真实矿池、Lucky 轮次进度、热切次数、死挖 vs 跳池日收益对比、双矿池实时余额含未确认）。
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
1. 从 [最新 Releases](https://github.com/tookqwer/PRL-PoolHopper/releases/latest) 下载 `PRL-PoolHopper-v1.0.3-win-x64.zip`，核对 `SHA256SUMS.txt` 后解压；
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
1. 从 [最新 Releases](https://github.com/tookqwer/PRL-PoolHopper/releases/latest) 下载解压 `PRL-PoolHopper-v1.0.3-linux-x64.tar.gz`，执行 `sudo bash install-linux.sh`（加 `--base peryn` 可默认选 1% 费率 Peryn，矿场多机共用加 `--lan`）即可自动注册 `systemd` 开机自启服务；
2. 在 HiveOS 飞行表里把原矿工的矿池地址改为 `127.0.0.1:3333`（原生超频、风扇、看门狗 100% 保留）。详见 [docs/hiveos.zh-CN.md](docs/hiveos.zh-CN.md)。

---

## 跳池策略简述

- 默认以第一大池 **Kryptex (PPS+)** 作为稳定基底，**Peryn (PPS+，1% 低费率)** 作为自动故障热备；运行中可随时在网页仪表盘一键 **0 停机热切** 主基底池（或命令行 `--base-pool peryn|kryptex`）；
- 持续监测 **LuckyPool (PROP)** 轮次状态，在有利的早期窗口自动 0 停机切入，参考净期望收益提升约 **+5% ~ +15%** *（此为动态参考区间而非固定值，实际表现随出块运气、参与跳池的全网算力及矿池费率/规则变动而变化）*；
- **挂机多久能看出稳定提升？** LuckyPool 平均约每 45–60 分钟出一个块（约 24–30 轮/天），且 PROP 池存在短期出块运气波动（若刚启动时恰逢长轮次，前 1–3 小时可能暂未触发首次切池）。建议连续挂机 **约 12–24 小时**（覆盖约 15–30 轮）看清 `http://127.0.0.1:13380/` 页面预估增幅；连续挂机 **约 48–72 小时（2–3 天）** 平滑短期运气与确认延迟后，即可在双池实际到账余额合计中看出较稳定的净提升；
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
