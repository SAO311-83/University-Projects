#include <stdio.h>

int compare(char *first_array, char *second_array) {
    int count = 0;
    for (int i = 0; *(first_array + i) != NULL && *(second_array + i) != NULL; i++) {
        if (*(first_array + i) != *(second_array + i))
            return 0;
        count++;
    }
    if (*(first_array + count) == NULL && *(second_array + count) == NULL)
        return 1;
    return 0;
}
int main() {
    char first_array[70], second_array[70];
    scanf("%s", first_array);
    scanf("%s", second_array);
    if (compare(first_array, second_array))
        printf("TRUE\n");
    else
        printf("FALSE\n");
    return 0;
}
