/* signal_handler.c
 * Пример обработки сигнала SIGTERM через sigaction().
 */
#define _POSIX_C_SOURCE 200809L
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
#include <stdlib.h>

static void handler(int sig) {
    const char *msg = "Получен сигнал SIGTERM, завершаюсь...\n";
    write(STDOUT_FILENO, msg, strlen(msg));
    _exit(EXIT_SUCCESS);   /* безопасный exit в обработчике */
}

int main(void) {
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

    /* Бесконечный цикл, чтобы процесс не завершался сам */
    while (1) pause();
}