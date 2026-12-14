#include <stdio.h>
void datefinder(int);
void main() {
    int n;
    printf("enter a number:\n");
    scanf("%d", &n);
    datefinder(n);
}
void datefinder(int n) {
    int year = n / 365;
    int day = n % 365;
    int month;
    if (day <= 186) {
        month = day / 31;
        day %= 31;
    } else if (day >= 187 && day <= 336) {
        day -= 186;
        month = (day / 30) + 6;
        day %= 30;
    } else {
        month = 12;
        day -= 336;
    }
    printf("%d.%d.%d", 1300 + year, month + 1, day + 1);
}
