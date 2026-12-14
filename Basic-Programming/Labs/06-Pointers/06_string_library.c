#include <stdio.h>
#include <string.h>

int main() {
    char first_array[70], second_array[70];
    scanf("%s", first_array);
    scanf("%s", second_array);

    if (strcmp(first_array, second_array)) {
        strcpy(second_array, first_array);
        printf("%s", second_array);
    } else
        printf("TRUE --> length: %lu\n", strlen(first_array));

    return 0;
}
