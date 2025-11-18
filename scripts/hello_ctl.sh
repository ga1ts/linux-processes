#!/usr/bin/env bash
# Управление unit‑файлом hello.service
# Поддерживает аргументы: install, uninstall, start, stop, status, logs

set -euo pipefail
UNIT=hello.service
SRC_DIR=$(dirname "$(realpath "$0")")/../systemd
UNIT_PATH="/etc/systemd/system/$UNIT"

usage() {
    cat <<EOF
Usage: $0 {install|uninstall|start|stop|restart|status|logs}
  install   – копировать unit‑файл в /etc/systemd/system и выполнить daemon-reload
  uninstall – отключить, остановить и удалить unit‑файл
  start     – systemctl start  $UNIT
  stop      – systemctl stop   $UNIT
  restart   – systemctl restart $UNIT
  status    – systemctl status $UNIT
  logs      – journalctl -u $UNIT -f
EOF
    exit 1
}

case "${1:-}" in
    install)
        sudo cp "$SRC_DIR/$UNIT" "$UNIT_PATH"
        sudo systemctl daemon-reload
        sudo systemctl enable "$UNIT"
        echo "Unit установлен и включён (enable)."
        ;;
    uninstall)
        sudo systemctl disable "$UNIT" || true
        sudo systemctl stop "$UNIT"    || true
        sudo rm -f "$UNIT_PATH"
        sudo systemctl daemon-reload
        echo "Unit удалён."
        ;;
    start|stop|restart|status)
        sudo systemctl "$1" "$UNIT"
        ;;
    logs)
        sudo journalctl -u "$UNIT" -f
        ;;
    *)
        usage
        ;;
esac