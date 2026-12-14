#include <stdio.h>
#include <math.h>

void roots(float a, float b, float c) {
    float delta = b * b - (4 * a * c), root1, root2;
    float r = sqrt(delta);
    root1 = (-1 * b + r) / (2 * a);
    root2 = (-1 * b - r) / (2 * a);
    if (delta >= 0)
        printf("root1 = %f\nroot2 = %f\n", root1, root2);
    else
        printf("No real roots");
}
int main() {
    float a, b, c;
    printf("Enter the coefficients:\n");
    scanf("%f %f %f", &a, &b, &c);
    roots(a, b, c);
    return 0;
}
