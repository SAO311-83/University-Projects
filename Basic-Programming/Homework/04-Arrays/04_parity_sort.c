#include <stdio.h>

void separate(int arr[], int sizeArr) {
    int even[sizeArr], odd[sizeArr];
    int o = 0, e = 0, s, x;
    for (int i = 0; i < sizeArr; i++)
        scanf("%d", &arr[i]);

    for (int i = 0; i < sizeArr; i++) {
        if (arr[i] % 2 == 0) {
            even[e] = arr[i];
            e++;
        } else {
            odd[o] = arr[i];
            o++;
        }
    }
    for (int i = 1; i < e; i++) {
        x = i;
        while (even[x] < even[x - 1] && x > 0) {
            s = even[x];
            even[x] = even[x - 1];
            even[x - 1] = s;
            x--;
        }
    }
    for (int i = 1; i < o; i++) {
        x = i;
        while (odd[x] < odd[x - 1] && x > 0) {
            s = odd[x];
            odd[x] = odd[x - 1];
            odd[x - 1] = s;
            x--;
        }
    }
    for (int i = 0; i < e; i++)
        printf("%d ", even[i]);

    printf("\n");

    for (int i = 0; i < o; i++)
        printf("%d ", odd[i]);
}

/* Optional driver from the exercise
int main(){
    int n;
    scanf("%d", &n);
    int a[n];
    separate(a, n);
    return 0;
}*/
