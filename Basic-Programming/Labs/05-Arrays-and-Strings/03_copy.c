#include <stdio.h>

int main() {
    int arr[4], arr_copy[4];
    arr[0] = 1, arr[1] = 2, arr[2] = 3, arr[3] = 4;
    for (int i = 0; i < 4; i++)
        arr_copy[i] = arr[i];
    return 0;
}
