/* fork_exec.c
 * Демонстрация жизненного цикла процесса:
 *   fork() → execve("ls -l") → exit()
 */
#include <unistd.h>
#include <stdio.h>
#include <sys/wait.h>

int main(void) {
    pid_t pid = fork();

    if (pid == 0) {
        /* Дочерний процесс */
        execlp("ls", "ls", "-l", (char *)NULL);
        /* Если execlp вернётся – произошла ошибка */
        perror("execlp");
        return 1;
    } else if (pid > 0) {
        /* Родительский процесс */
        printf("Parent waiting for child %d\n", pid);
        wait(NULL);               /* ждём завершения дочернего */
        printf("Child finished\n");
    } else {
        perror("fork");
        return 1;
    }

    return 0;
}