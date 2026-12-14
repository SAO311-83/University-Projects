#include <stdio.h>

int main() {
    int c = 0;
    char msg[5];
    msg[0] = 'H', msg[1] = 'e', msg[2] = 'l', msg[3] = 'l', msg[4] = 'o';
    for (int i = 0; msg[i] != NULL; i++) {
        c++;
        printf("%c ", msg[i]);
    }
    printf("\n%d", c);
    return 0;
}
