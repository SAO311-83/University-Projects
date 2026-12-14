#include <stdio.h>

int main() {

    int days, intake = 0, meal;
    printf("Enter the number of days:\n");
    scanf("%d", &days);

    for (int i = 1; i <= days; i++) {
        printf("Enter the meal code for day %d:\n", i);
        scanf("%d", &meal);

        switch (meal) {
        case 1:
            intake += 329;
            break;

        case 2:
            intake += 127;
            break;

        case 3:
            intake += 61;
            break;

        case 4:
            intake += 83;
            break;

        case 5:
            intake += 156;
            break;

        case 6:
            intake += 296;
            break;

        case 7:
            intake += 496;
            break;

        case 8:
            intake += 73;
            break;

        case 9:
            intake += 34;
            break;

        case 10:
            intake += 16;
            break;
        }
    }

    int expenditure = days * 100;

    if (expenditure > intake)
        printf("Calorie deficit");
    else if (expenditure < intake)
        printf("Calorie surplus");
    else
        printf("Balanced intake");
    return 0;
}
