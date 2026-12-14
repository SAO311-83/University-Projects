#include <stdio.h>

void recognize(char s[], int sizeString) {
    scanf("%s", s);
    int t[33], ch = 0;
    for (int i = 0; i < 33; i++)
        t[i] = 0;
    for (int i = 0; i < sizeString; i++)
        t[(int)s[i] % 32]++;
    for (int i = 0; i < 32; i++)
        if (t[i] == 1)
            ch++;
    if (ch % 2 == 0)
        printf("CHAT WITH THIS USER");
    else
        printf("BLOCK THIS USER");
}

/* Optional driver from the exercise
int main() {
    int n;
    scanf("%d", &n);
    char s[n];
    recognize(s, n);
    return 0;
}*/
