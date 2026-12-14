#include <stdio.h>
#include <stdlib.h>

#define ZERO 0
#define ONE 1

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

int set_new_std_next_of_head(icsp_std *head_of_list, icsp_std *new_std) {
    if (new_std == NULL || head_of_list == NULL)
        return 0;
    head_of_list->next = new_std;
    new_std->next = NULL;
    return 1;
}

int add_to_i(icsp_std *head_of_list, icsp_std *new_std, int i) {
    if (head_of_list == NULL)
        return ZERO;
    icsp_std *current_std = head_of_list->next;
    if (current_std == NULL && i == ZERO)
        return set_new_std_next_of_head(head_of_list, new_std);
    else if (current_std == NULL && i != ZERO)
        return ZERO;
    int counter = ZERO;
    while (1) {
        if (counter == i) {
            icsp_std *temp = current_std->next;
            current_std->next = new_std;
            new_std->next = temp;
            return ONE;
        }
        counter++;
        if (current_std->next == NULL && counter == i) {
            current_std->next = new_std;
            new_std->next = NULL;
            return ONE;
        }
        if (current_std->next == NULL && counter < i) {
            return ZERO;
        }
        current_std = current_std->next;
    }
}

int is_last(icsp_std *std) {
    if (std->next == NULL)
        return 1;
    return 0;
}

int main() {
    icsp_std *Head = NULL;
    Head = (icsp_std *)malloc(sizeof(icsp_std));
    if (!Head)
        return 0;
    Head->next = create_head();
    set_new_std_next_of_head(Head->next, (icsp_std *)malloc(sizeof(icsp_std)));
    add_to_i(Head, (icsp_std *)malloc(sizeof(icsp_std)), 2);
    return 0;
}
