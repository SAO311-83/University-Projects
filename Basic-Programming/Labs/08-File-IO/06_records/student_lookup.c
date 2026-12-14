#include <stdio.h>
#include <stdlib.h>

#define ZERO 0
#define ONE 1
#define INPUT_TXT_ADDRESS "input.txt"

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

char *read_line_from_input_file(FILE *input) {
    int line_length = ZERO;
    char *line = (char *)malloc(sizeof(char));
    *(line) = '0';
    char temp_char[1] = {' '};
    while (1) {
        fread(temp_char, sizeof(char), ONE, input);
        line_length++;
        line = (char *)realloc(line, sizeof(char) * line_length);
        line[line_length - ONE] = NULL;
        switch (temp_char[ZERO]) {
        case '\n':
            return line;
            break;
        case EOF:
            return line;
            break;
        default:
            line[line_length - ONE] = temp_char[ZERO];
            break;
        }
    }
}

icsp_std **read_students_credentials_from_file(char *file_name, icsp_std *head_of_list) {
    FILE *input;
    if (input = fopen(file_name, "r")) {
        int num_of_lines = atoi(read_line_from_input_file(input));
        printf("%d\n", num_of_lines);
        icsp_std **students = (icsp_std **)malloc(sizeof(icsp_std *) * num_of_lines);
        for (int i = 0; i < num_of_lines; i++) {
            icsp_std *std = (icsp_std *)malloc(sizeof(icsp_std));
            std->first_name = read_line_from_input_file(input);
            std->last_name = read_line_from_input_file(input);
            std->student_number = read_line_from_input_file(input);
            std->mid_term_exam_score = atof(read_line_from_input_file(input));
            std->final_exam_score = atof(read_line_from_input_file(input));
            std->homework_score = atof(read_line_from_input_file(input));
            add_to_i(head_of_list, std, i);

            students[i] = std;
        }
        fclose(input);

        return students;
    }
}

void print_link_list(icsp_std *head_of_list) {
    icsp_std *current_std = head_of_list->next;
    while (current_std != NULL) {
        printf("First name: %s\nLast name: %s\n", current_std->first_name, current_std->last_name);
        printf("Student ID: %s\n", current_std->student_number);
        printf("Midterm = %f, final = %f, homework = %f\n", current_std->mid_term_exam_score,
               current_std->final_exam_score, current_std->homework_score);
        current_std = current_std->next;
    }
}

icsp_std *find_student(int student_id, icsp_std *head_of_list) {
    icsp_std *current_std = head_of_list->next;
    while (1) {
        if (atoi(current_std->student_number) == student_id)
            return current_std;
        if (current_std->next == NULL)
            return NULL;
        current_std = current_std->next;
    }
}
int Remove(int student_id, icsp_std *head_of_list) {
    icsp_std *target = find_student(student_id, head_of_list);
    icsp_std *current_std = head_of_list->next;
    while (current_std->next != target) {
        if (current_std->next == target) {
            current_std->next = target->next;
            break;
        }
        current_std = current_std->next;
    }
    free(target);
}
int main() {
    icsp_std *Head = create_head();
    icsp_std **student = read_students_credentials_from_file(INPUT_TXT_ADDRESS, Head);
    int student_id;
    printf("Enter a student ID:\n");
    scanf("%d", &student_id);
    icsp_std *j = find_student(student_id, Head);
    if (j == NULL) {
        printf("Record not found.\n");

    } else {
        printf("First name: %s\nLast name: %s\n", j->first_name, j->last_name);
        printf("Student ID: %s\n", j->student_number);
    }
    return 0;
}
