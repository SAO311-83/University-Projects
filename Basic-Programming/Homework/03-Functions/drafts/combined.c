#include <stio.h>
#include <math.h>

void quadratic(float a, float b, float c) {
    float delta = b * b - (4 * a * c), root1, root2;
    float r = sqrt(delta);
    root1 = (-1 * b + r) / (2 * a);
    root2 = (-1 * b - r) / (2 * a);
    if (delta >= 0)
        printf("%f %f", root1, root2);
    else
        printf("NO ROOT FOUND");
}

void reverse_digits(int x, int y) {
    int a = 0;
    while (x > 0) {
        a = a * 10 + x % 10;
        x /= 10;
    }
    if (a == y)
        printf("YES");
    else
        printf("NO");
}

void rotation(int x) {
    switch (x % 4) {
    case 1:
        printf("A");
        break;
    case 2:
        printf("B");
        break;
    case 3:
        printf("C");
        break;
    case 0:
        printf("D");
        break;
    }
}

void primes(int x) {
    int ch = 1;
    for (int i = 2; i <= x; i++) {
        ch = 1;
        for (int j = 2; j < i; j++)
            if (x % i == 0)
                ch = 0;
        if (ch)
            printf("%d", i)
    }
}

void fibonacci(long int n) {
    long int a1 = 0, a2 = 1, a3;
    if (n == 1)
        printf("0");
    if (n == 2)
        printf("1");
    for (int i = 3; i <= n; i++) {
        a3 = a1 + a2;
        a1 = a2;
        a2 = a3;
    }
    printf("%d", a3);
}

void calendar(int n) {

    int r = 1, m = 1, s = 1300, j = 0;
    int months[] = {31, 31, 31, 31, 31, 31, 30, 30, 30, 30, 30, 29};
    s += n / 365;
    n %= 365;
    while (months[j] < n) {
        n -= months[j];
        m++;
        j++;
    }
    r += n;
    printf("%d.%d.%d", s, m, r);
}
