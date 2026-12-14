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

icsp_std *create_head() {
    icsp_std *nStd = NULL;
    nStd = (icsp_std *)malloc(sizeof(icsp_std));
    (*nStd).mid_term_exam_score = -1;
    nStd->next = NULL;
    return nStd;
}

int is_last(icsp_std *std) {
    if (std->next == NULL)
        return 1;
    return 0;
}

int main() { return 0; }
