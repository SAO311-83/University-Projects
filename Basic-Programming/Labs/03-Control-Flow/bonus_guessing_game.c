#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(void) {

    int x;
    srand(time(NULL));
    int random_number = rand() % 100;

    int sbin = 50, mbin = 0, Mbin = 100;
    do {
        printf("Suggested guess: %d \n", sbin);
        printf("Enter a number (0-99): ");
        scanf("%d", &x);
        if (x < random_number) {
            printf("Try a larger number. \n");
            mbin = sbin;
            sbin = (Mbin + mbin) / 2;
        }
        if (x > random_number) {
            printf("try a smaller one! \n");
            Mbin = sbin;
            sbin = (Mbin + mbin) / 2;
        }
    } while (x != random_number);
    printf("you found it! \n the number was: %d", random_number);
    return 0;
}
