/* signal_handler.c
 * Пример обработки сигнала SIGTERM через sigaction().
 *
 * Важно: функции, вызываемые из обработчика сигнала, должны быть
 * async‑signal‑safe. Стандарт POSIX гарантирует безопасность только
 * для небольшой группы функций, среди которых `write` и `close`.
 * Поэтому используем только `write` и не вызываем `strlen` (не‑безопасно).
 */

#define _POSIX_C_SOURCE 200809L   /* требуемый набор функций */

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

/* ------------------------------------------------------------------ */
/* Функция‑обёртка, безопасно пишущая строку в указанный дескриптор.
 * Возвращает 0 – успех, -1 – ошибка записи. */
static int safe_write(int fd, const char *msg, size_t len)
{
    ssize_t n = write(fd, msg, len);
    return (n == -1) ? -1 : 0;   /* просто возвращаем статус */
}

/* ------------------------------------------------------------------ */
static void handler(int sig)
{
    /* Параметр sig объявлен, но нам не нужен – подавляем warning */
    (void)sig;

    /* Сообщения фиксированные, поэтому можем вычислить их длину
     * во время компиляции: sizeof("text") = strlen("text") + 1 (терминальный NUL). */
    static const char msg[]  = "Получен сигнал SIGTERM, завершаюсь...\n";
    static const char err[]  = "write() вернул ошибку\n";

    if (safe_write(STDOUT_FILENO, msg, sizeof(msg) - 1) == -1) {
        /* При ошибке записи в stdout выводим сообщение в stderr,
         * но игнорируем возможный повторный сбой (это уже внутри
         * обработчика сигнала, ничего более безопасного не делаем). */
        (void)safe_write(STDERR_FILENO, err, sizeof(err) - 1);
    }

    /* _exit() – безопасный завершающий вызов, не вызывающий функции
     * из atexit() и не разрушающий глобальные объекты. */
    _exit(EXIT_SUCCESS);
}

/* ------------------------------------------------------------------ */
int main(void)
{
    struct sigaction sa = {
        .sa_handler = handler,
        .sa_flags   = 0,
    };
    sigemptyset(&sa.sa_mask);

    if (sigaction(SIGTERM, &sa, NULL) == -1) {
        perror("sigaction");
        return EXIT_FAILURE;
    }

    printf("Ожидаю SIGTERM (PID=%d). Отправьте: kill -TERM %d\n",
           getpid(), getpid());

    /* pause() возвращается только после получения любого сигнала,
     * который не игнорируется и не имеет установщика по умолчанию. */
    while (1) {
        pause();   /* почти нулевая нагрузка CPU */
    }

    /* Недостижимый код, но возвращаем значение «на всякий случай». */
    return EXIT_SUCCESS;
}
