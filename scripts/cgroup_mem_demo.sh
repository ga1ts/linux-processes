#!/usr/bin/env bash
# Демонстрация ограничения памяти через cgroup (systemd‑run)
# Требуется установленный пакет stress-ng

set -euo pipefail
OUTDIR=outputs
mkdir -p "$OUTDIR"

# Запускаем stress‑ng в отдельном cgroup‑scope с ограничением памяти 50 МБ
echo "Запускаем stress-ng (2 потока, 50 МБ лимит) ..."
systemd-run --scope -p MemoryMax=50M -p CPUQuota=30% \
    stress-ng --cpu 2 --vm 1 --vm-bytes 100M --timeout 20s &
CGROUP_PID=$!

# Пауза, чтобы процесс успел стартовать
sleep 2

# Выводим текущие ресурсы процесса
ps -p $CGROUP_PID -o pid,cmd,%mem,%cpu --sort=-%mem > "$OUTDIR/cgroup_mem_ps.txt"
echo "ps вывод записан в $OUTDIR/cgroup_mem_ps.txt"

# Ждём завершения (stress‑ng сам завершится по таймауту)
wait $CGROUP_PID || true
echo "stress-ng завершён."