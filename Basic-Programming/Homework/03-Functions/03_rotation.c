#include <stdio.h>

char worker(int x) {
    switch (x % 4) {
    case 1:
        return 'A';
    case 2:
        return 'B';
    case 3:
        return 'C';
    case 0:
        return 'D';
    }
}
int main() {
    int x;
    scanf("%d", &x);
    printf("%c", worker(x));
    return 0;
}
