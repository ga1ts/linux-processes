#!/usr/bin/env bash
# Выводит атрибуты текущего процесса и (по желанию) любого PID

set -euo pipefail
OUTDIR=outputs
mkdir -p "$OUTDIR"

PID=${1:-$$}   # PID передаём как аргумент, иначе используем $$ (текущий процесс)

echo "=== /proc/$PID/status ===" > "$OUTDIR/proc_${PID}_status.txt"
cat "/proc/$PID/status" >> "$OUTDIR/proc_${PID}_status.txt"

echo "=== /proc/$PID/limits ===" >> "$OUTDIR/proc_${PID}_limits.txt"
cat "/proc/$PID/limits" >> "$OUTDIR/proc_${PID}_limits.txt"

echo "Информация сохранена в:"
echo "  $OUTDIR/proc_${PID}_status.txt"
echo "  $OUTDIR/proc_${PID}_limits.txt"