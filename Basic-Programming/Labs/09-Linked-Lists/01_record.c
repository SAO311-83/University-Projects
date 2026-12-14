#include <stdio.h>
#include <stdlib.h>

typedef struct icsp_student icsp_std;

struct icsp_student {
    char *first_name;
    char *last_name;
    char *student_number;
    float mid_term_exam_score;
    float final_exam_score;
    float homework_score;
    icsp_std *next;
};

int main() {
    icsp_std *Head = NULL;
    Head = (icsp_std *)malloc(sizeof(icsp_std));
    if (Head == NULL)
        return 0;

    return 0;
}
