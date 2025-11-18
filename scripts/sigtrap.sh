#!/usr/bin/env bash
# Bash‑траппер: перехватываем SIGINT (Ctrl‑C)

trap 'echo "Получен SIGINT, завершаюсь."; exit 0' SIGINT

echo "Запущен, нажмите Ctrl‑C для отправки SIGINT"
while true; do
    sleep 1
done