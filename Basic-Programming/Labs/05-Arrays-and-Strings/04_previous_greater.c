#include <stdio.h>
#include <time.h>
#include <stdlib.h>

int main() {

    srand(time(NULL));
    int a[11], indices[11];
    float sum = 0;
    for (int i = 0; i < 10; i++) {

        a[i] = rand() % 10;
        indices[i] = -1;
        printf("%d ", a[i]);
        sum += a[i];
    }
    printf("\n%f\n", sum / 10);
    for (int i = 0; i < 10; i++) {
        for (int j = i; j >= 0; j--) {
            if (a[i] < a[j]) {
                indices[i] = j;
                break;
            }
        }
        printf("%d ", indices[i]);
    }
    return 0;
}
