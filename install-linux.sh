#!/usr/bin/env bash
# ============================================================================
# PRL-PoolHopper — Linux / HiveOS / RaveOS systemd Service Installer
# 100% plaintext script. Installs `prl-poolhopper` to /opt/prl-poolhopper,
# preserves existing config.toml on upgrade, and enables auto-start via systemd.
#
# Usage:
#   sudo bash install-linux.sh                      # Localhost mode, Kryptex default base pool
#   sudo bash install-linux.sh --base peryn         # Use Peryn (1% fee) as primary base pool
#   sudo bash install-linux.sh --lan                # LAN farm mode (0.0.0.0:3333 & 0.0.0.0:13380)
#   sudo bash install-linux.sh --lan --base peryn   # Combine LAN + Peryn base pool
#   sudo bash install-linux.sh --uninstall          # Stop & remove service (keeps config backup)
# ============================================================================
set -euo pipefail

INSTALL_DIR="/opt/prl-poolhopper"
SERVICE_NAME="prl-poolhopper"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "[ERROR] Please run as root (e.g. sudo bash install-linux.sh)"
  exit 1
fi

if [[ "${1:-}" == "--uninstall" ]]; then
  echo "==> Stopping and removing ${SERVICE_NAME}.service..."
  systemctl stop "${SERVICE_NAME}" 2>/dev/null || true
  systemctl disable "${SERVICE_NAME}" 2>/dev/null || true
  rm -f "${SERVICE_FILE}"
  systemctl daemon-reload
  rm -f "${INSTALL_DIR}/prl-poolhopper"
  echo "Done. Existing config.toml (if any) was kept at ${INSTALL_DIR}/config.toml"
  exit 0
fi

LAN_MODE=false
BASE_POOL=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lan)
      LAN_MODE=true
      shift
      ;;
    --base|--base-pool)
      BASE_POOL="${2:-}"
      if [[ "${BASE_POOL}" != "kryptex" && "${BASE_POOL}" != "peryn" ]]; then
        echo "[ERROR] --base must be 'kryptex' or 'peryn' (got '${BASE_POOL}')"
        exit 1
      fi
      shift 2
      ;;
    *)
      echo "[ERROR] Unknown argument: $1"
      exit 1
      ;;
  esac
done

BIN_SRC="${SCRIPT_DIR}/prl-poolhopper"
if [[ ! -f "${BIN_SRC}" ]]; then
  echo "[ERROR] Binary not found next to this script: ${BIN_SRC}"
  exit 1
fi

echo "==> Installing PRL-PoolHopper into ${INSTALL_DIR}..."
mkdir -p "${INSTALL_DIR}"
install -m 0755 "${BIN_SRC}" "${INSTALL_DIR}/prl-poolhopper"

if [[ -f "${SCRIPT_DIR}/config.example.toml" ]]; then
  cp -f "${SCRIPT_DIR}/config.example.toml" "${INSTALL_DIR}/config.example.toml"
fi

if [[ ! -f "${INSTALL_DIR}/config.toml" ]]; then
  if [[ -f "${INSTALL_DIR}/config.example.toml" ]]; then
    cp "${INSTALL_DIR}/config.example.toml" "${INSTALL_DIR}/config.toml"
  else
    echo "[ERROR] Missing config.example.toml"
    exit 1
  fi
  if [[ "${LAN_MODE}" == "true" ]]; then
    sed -i 's/listen = "127.0.0.1:3333"/listen = "0.0.0.0:3333"/' "${INSTALL_DIR}/config.toml"
    sed -i 's/listen = "127.0.0.1:13380"/listen = "0.0.0.0:13380"/' "${INSTALL_DIR}/config.toml"
  fi
  echo "==> Created default config at ${INSTALL_DIR}/config.toml"
else
  echo "==> Preserving existing ${INSTALL_DIR}/config.toml"
fi

if [[ -n "${BASE_POOL}" ]]; then
  if [[ "${BASE_POOL}" == "peryn" ]]; then
    BACKUP_POOL="kryptex"
  else
    BACKUP_POOL="peryn"
  fi
  sed -i -E '/^\[strategy\]/,/^\[/{s/^base_pool\s*=.*/base_pool = "'"${BASE_POOL}"'"/; s/^backup_base_pool\s*=.*/backup_base_pool = "'"${BACKUP_POOL}"'"/}' "${INSTALL_DIR}/config.toml"
  echo "==> Configured primary base pool: ${BASE_POOL} (backup: ${BACKUP_POOL})"
fi

echo "==> Running self-test & config check..."
"${INSTALL_DIR}/prl-poolhopper" --self-test
"${INSTALL_DIR}/prl-poolhopper" check-config --config "${INSTALL_DIR}/config.toml"

cat > "${SERVICE_FILE}" <<EOF
[Unit]
Description=PRL-PoolHopper — Zero-Downtime PRL Pool-Hopping Stratum Proxy
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=${INSTALL_DIR}
ExecStart=${INSTALL_DIR}/prl-poolhopper run --config ${INSTALL_DIR}/config.toml
Restart=always
RestartSec=3
LimitNOFILE=65535
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now "${SERVICE_NAME}"
sleep 1
systemctl --no-pager -l status "${SERVICE_NAME}" || true

echo ""
echo "============================================================"
echo " PRL-PoolHopper is now running as a systemd service!"
if [[ "${LAN_MODE}" == "true" ]]; then
  IP_ADDR="$(hostname -I 2>/dev/null | awk '{print $1}')"
  echo " Stratum (LAN):  stratum+tcp://${IP_ADDR:-<THIS_HOST_IP>}:3333"
  echo " Dashboard:      http://${IP_ADDR:-<THIS_HOST_IP>}:13380/"
else
  echo " Stratum:        stratum+tcp://127.0.0.1:3333"
  echo " Dashboard:      http://127.0.0.1:13380/"
fi
echo " Config file:    ${INSTALL_DIR}/config.toml"
echo " Live logs:      journalctl -u ${SERVICE_NAME} -f"
echo " Uninstall:      sudo bash ${SCRIPT_DIR}/install-linux.sh --uninstall"
echo "============================================================"
