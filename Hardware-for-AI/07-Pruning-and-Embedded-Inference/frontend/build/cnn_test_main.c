#include <stdio.h>
#include <stdlib.h>

void entry(const float tensor_input[1][1][28][28], float tensor_output[1][10]);

int main() {
    float input[1][1][28][28];
    float output[1][10];

    FILE *f = fopen("build/mnist_input.bin", "rb");
    if (!f) {
        printf("Could not open build/mnist_input.bin\n");
        return 1;
    }

    size_t n = fread(input, sizeof(float), 1 * 1 * 28 * 28, f);
    fclose(f);

    if (n != 1 * 1 * 28 * 28) {
        printf("Input read error\n");
        return 1;
    }

    for (int i = 0; i < 10; i++) {
        output[0][i] = 0.0f;
    }

    entry(input, output);

    int pred = 0;
    float max_val = output[0][0];

    printf("Output logits:\n");
    for (int i = 0; i < 10; i++) {
        printf("%d: %f\n", i, output[0][i]);
        if (output[0][i] > max_val) {
            max_val = output[0][i];
            pred = i;
        }
    }

    printf("Predicted class: %d\n", pred);

    return 0;
}
