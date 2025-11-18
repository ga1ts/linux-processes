/* signal_handler.c
 * Пример обработки сигнала SIGTERM через sigaction()
 *
 * Пояснения:
 *   • Добавлен #include <string.h> – нужен прототип strlen().
 *   • Параметр sig помечен как (void)sig, чтобы подавить «unused parameter».
 *   • Возврат значения write() проверяется; в случае ошибки выводим сообщение в stderr.
 */

#define _POSIX_C_SOURCE 200809L   /* для sigaction, pause и т.д. */

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>      /* <-- strlen() */

static void handler(int sig)
{
    /* подавляем предупреждение «unused parameter» */
    (void)sig;

    const char *msg = "Получен сигнал SIGTERM, завершаюсь...\n";
    ssize_t written = write(STDOUT_FILENO, msg, strlen(msg));

    if (written == -1) {
        /* Выводим ошибку в stderr (не fatal, но полезно) */
        const char *err = "write() вернул ошибку\n";
        write(STDERR_FILENO, err, strlen(err));
    }

    /* безопасный выход из обработчика сигнала */
    _exit(EXIT_SUCCESS);
}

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

    /* pause() ждёт любой сигнал, который не игнорируется */
    while (1) {
        pause();   /* процесс спит, потребляя почти 0 % CPU */
    }

    /* unreachable, но формально надо вернуть значение */
    return EXIT_SUCCESS;
}
