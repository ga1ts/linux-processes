#!/usr/bin/env bash
# Демонстрация ограничения количества открытых файлов (ulimit -n)

set -euo pipefail
OUTDIR=outputs
mkdir -p "$OUTDIR"

# Ставим мягкий лимит 32 файлов (жёсткий оставляем 1024)
ulimit -Sn 32
echo "Текущий мягкий лимит (ulimit -n): $(ulimit -Sn)" > "$OUTDIR/ulimit_before.txt"

# Пытаемся открыть 40 файлов подряд (приведёт к ошибке EMFILE)
{
    for i in {1..40}; do
        exec {fd}>/dev/null || echo "Не удалось открыть файл №$i (fd=$fd)" >> "$OUTDIR/ulimit_error.txt"
    done
} 2>/dev/null

echo "Содержимое $OUTDIR/ulimit_error.txt:"
cat "$OUTDIR/ulimit_error.txt" || true
echo "Установленный мягкий лимит записан в $OUTDIR/ulimit_before.txt"