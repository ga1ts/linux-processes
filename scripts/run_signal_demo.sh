#!/usr/bin/env bash
# Сборка и запуск C‑программы‑обработчика SIGTERM

set -euo pipefail
OUTDIR=outputs
mkdir -p "$OUTDIR"

echo "=== Запуск signal_handler ==="
./signal_handler &
PID=$!
echo "PID запущенного процесса: $PID"

# Подождём 2 сек, чтобы процесс успел вывести сообщение
sleep 2

echo "Отправляем SIGTERM..."
kill -TERM "$PID"

# Ожидаем завершения и сохраняем лог
wait "$PID" 2>/dev/null || true
echo "Процесс завершён."

# Записываем журнал в файл (если нужен) 
# (в примере вывод просто в консоль, но можно перенаправить)