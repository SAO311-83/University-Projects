#include <stdio.h>

int main() {

    int z_2, z_1, z_0, c = 3;
    float step, j, x, y;
    printf("Enter the three coefficients:\n");
    scanf("%d %d %d", &z_2, &z_1, &z_0);
    printf("Enter the step size:");
    scanf("%f", &step);

    int max_coefficient = z_2;
    if (z_1 > max_coefficient)
        max_coefficient = z_1;
    if (z_0 > max_coefficient)
        max_coefficient = z_0;

    float lower_bound = -1 * max_coefficient * max_coefficient;
    float upper_bound = max_coefficient * max_coefficient;

    // Scan adjacent sample points for a sign change.
    for (float i = lower_bound; i <= upper_bound; i += step) {
        x = i * i * i + z_2 * i * i + z_1 * i + z_0;
        j = i + step;
        y = j * j * j + z_2 * j * j + z_1 * j + z_0;

        if (x * y < 0) {
            printf("%f\n", i);
            c--;
        }
    }

    while (c) {
        printf("No root detected\n");
        c--;
    }
    return 0;
}
