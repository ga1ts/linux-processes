#!/usr/bin/env bash
# Запуск демонстрации fork/exec и запись вывода strace в файл

set -euo pipefail
OUTDIR=outputs
mkdir -p "$OUTDIR"

echo "=== Запуск fork_exec ==="
./fork_exec

echo "=== Страйс (fork/exec) ==="
# -f – следим за дочерними процессами
# -e trace=process – выводим только системные вызовы, связанные с процессами
strace -f -e trace=process -o "$OUTDIR/strace_fork_exec.txt" ./fork_exec

echo "Вывод strace сохранён в $OUTDIR/strace_fork_exec.txt"