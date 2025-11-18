#!/usr/bin/env bash
# Автоматически собирает типовые выводы команд в текстовые файлы.
# Позволяет дальше легко превратить их в PNG (например, через ImageMagick).

set -euo pipefail
OUTDIR=outputs
mkdir -p "$OUTDIR"

# 1. top (одна итерация, первые 15 строк)
top -b -n 1 | head -15 > "$OUTDIR/top_snapshot.txt"

# 2. ps – 10 самых «тяжёлых» процессов по CPU
ps aux --sort=-%cpu | head -10 > "$OUTDIR/ps_top10.txt"

# 3. pstree текущей сессии (PID текущего bash)
pstree -p $$ > "$OUTDIR/pstree_current.txt"

# 4. strace на fork_exec (будет выполнен скриптом run_fork_demo.sh)
./scripts/run_fork_demo.sh   # сохраняет strace_fork_exec.txt

# 5. Systemd‑status нашего demo‑сервиса
sudo systemctl status hello.service > "$OUTDIR/hello_status.txt" 2>&1 || true

# 6. Журналы unit‑а (первые 10 строк)
sudo journalctl -u hello.service -n 10 --no-pager > "$OUTDIR/hello_journal.txt" 2>&1 || true

# 7. /proc/<PID>/status и /proc/<PID>/limits для текущего bash
./scripts/proc_info.sh > /dev/null

# 8. Пример ограничения памяти через cgroup (создаёт файл cgroup_mem_ps.txt)
./scripts/cgroup_mem_demo.sh > /dev/null 2>&1 || true

# 9. ulimit‑demo (создаёт файлы ulimit_before.txt / ulimit_error.txt)
./scripts/ulimit_demo.sh > /dev/null 2>&1 || true

# 10. Вывод сигнальных программ – уже в run_signal_demo.sh
./scripts/run_signal_demo.sh > /dev/null 2>&1 || true

echo "Все выводы собраны в каталоге $OUTDIR"