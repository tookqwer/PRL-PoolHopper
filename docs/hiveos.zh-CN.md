# Linux / HiveOS / RaveOS 矿机系统部署指南

[English](hiveos.md) | 简体中文

Linux 版 `PRL-PoolHopper` 为 **全静态链接 `x86_64-musl` 单文件**（约 2.2 MB），**零 `glibc` 版本依赖**，完美兼容 Ubuntu 18.04+、Debian、HiveOS、RaveOS 与 mmpOS，且**100% 保留矿机系统原生的显卡超频、风扇温控、掉卡看门狗与网页监控面板**。

---

## 1. HiveOS 单机部署（推荐）

打开 **Hive Shell**（或 SSH 登录矿机），下载 `PRL-PoolHopper-v1.0.0-linux-x64.tar.gz` 后执行：

```bash
tar -xzf PRL-PoolHopper-v1.0.0-linux-x64.tar.gz
sudo bash install-linux.sh
```

脚本会自动将程序部署到 `/opt/prl-poolhopper` 并注册为 **`systemd` 开机自启后台服务**（监听 `127.0.0.1:3333`）。

### 修改 HiveOS Flight Sheet（飞行表）
保留你现有的矿工、钱包与超频设置，**仅把矿池地址改为本地地址**：

| HiveOS 矿工 | Pool URL（矿池地址） | Extra Config（附加参数） |
| :--- | :--- | :--- |
| **SRBMiner-Multi** | `127.0.0.1:3333` | `--tls false` |
| **BZMiner** | `stratum+tcp://127.0.0.1:3333` | *(保持原参数)* |
| **OneZeroMiner** | `127.0.0.1:3333` | *(无需 `--no-cert-validation`)* |
| **PeakMiner** | `127.0.0.1:3333` | *(保持原参数)* |
| **KRig** | `stratum+tcp://127.0.0.1:3333` | `--coin pearl` |
| **SpinelMiner** | `stratum+tcp://127.0.0.1:3333` | `--pool-dialect kryptex` |

---

## 2. 多机矿场局域网模式（1 台代理带整个矿场）

只需在局域网任意一台 Linux 主机或某一台 HiveOS 矿机上执行：
```bash
sudo bash install-linux.sh --lan
```
然后把矿场里**所有 HiveOS / RaveOS / Windows 矿机**的矿池地址统一填成 `stratum+tcp://<代理内网IP>:3333`，即可全矿场统一 0 停机热切池，并在浏览器打开 `http://<代理内网IP>:13380/` 查看总览面板。

---

## 3. 常用管理命令

```bash
systemctl status prl-poolhopper        # 查看运行状态
journalctl -u prl-poolhopper -f        # 查看实时日志
nano /opt/prl-poolhopper/config.toml   # 修改配置（修改后 systemctl restart prl-poolhopper）
sudo bash install-linux.sh --uninstall # 一键卸载服务（保留 config.toml）
```
