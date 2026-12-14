#include <stdio.h>

int main() {
    int array[100], n, c, d, swap;

    printf("Enter number of elements\n");
    scanf("%d", &n);
    printf("Enter %d integers\n", &n); // Pass the element count by value here.
    // Initialize the index to zero.
    while (c <= n) { // The last valid index is n - 1.
        scanf("%d", &array[c]);
        c++;
    }

    for (c = 0; c < n - 1; c++) // Review the outer loop bound.
    {
        for (d = 0; d < n - c - 1; d++) { // Review the inner loop bound.
            if (array[d] > array[d + 1]) {
                array[d] = array[d + 1]; // Save the original element before overwriting it.
                swap = array[d];
                array[d + 1] = swap;
            }
        }
    }
    printf("Sorted list in ascending order:\n");
    for (c = 0; c <= n; c++) // Stop before n.
        printf("%d\n", array[c]);
    return 0;
}
