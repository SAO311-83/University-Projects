#include <stdio.h>
#include <math.h>

void entry(const float tensor_input[1][12][1], float tensor_output[1][1]);

int main() {
    float input[1][12][1];
    float output[1][1];

    for (int i = 0; i < 12; i++) {
        input[0][i][0] = sinf((float)i * 0.1f);
    }

    output[0][0] = 0.0f;

    entry(input, output);

    printf("LSTM quantized C output: %f\n", output[0][0]);

    return 0;
}
