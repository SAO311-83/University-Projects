#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define SIZE 500

typedef struct post_prop post;
typedef struct user_prop user;

void ch_m(int x);
void read_input(char *input_line);
user *last_user(user *Head);
int parse_command(char *input_line);
void handle_command(char *input_line, user *Head);
void S_U(char *input_line, user *Head);
user *L_I(char *input_line, user *Head);
void L_O();

struct post_prop {
    char *text;
    int likes;
    int post_id;
    post *next;
};

struct user_prop {
    char *username;
    char *password;
    post posts;
    user *next;
};

user *l_user = NULL;
user *s_user;

void ch_m(int x) {
    if (!x)
        printf("An error occurred.\n");
}

void read_input(char *input_line) {
    printf("Enter a command:\n");
    scanf("%[^\n]%*c", input_line);
}

user *last_user(user *Head) {
    user *H_c = Head;
    while (H_c->next != NULL)
        H_c = H_c->next;
    return H_c;
}

int parse_command(char *input_line) {
    if (!strcmp(strtok(input_line, " "), "signup"))
        return 1;
    else if (!strcmp(strtok(input_line, " "), "login"))
        return 2;
    else if (!strcmp(strtok(input_line, " "), "logout"))
        return 3;
    else
        return -1;
}

void handle_command(char *input_line, user *Head) {
    switch (parse_command(input_line)) {
    case 1:
        S_U(input_line, Head);
        input_line += 7;
        break;
    case 2:
        l_user = L_I(input_line, Head);
        if (!l_user)
            printf("Login failed.\n");
        break;
    case 3:
        L_O();
    default:
        printf("Unknown command.\n");
    }
}
void S_U(char *input_line, user *Head) {
    input_line += 7;
    char *U = (char *)malloc(SIZE * sizeof(char));
    if (!U)
        return;
    char *P = (char *)malloc(SIZE * sizeof(char));
    if (!P)
        return;
    if (strlen(input_line) > 0) {
        U = strtok(input_line, " ");
        input_line += strlen(U) + 1;
    } else {
        printf("Invalid username.\n");
        return;
    }
    if (strlen(input_line) > 0)
        P = strtok(input_line, " ");
    else {
        printf("Invalid password.\n");
        return;
    }

    user *temp = Head;
    while (temp) {

        if (!strcmp(temp->username, U)) {
            printf("Username %s is taken. Choose another.\n", U);
            break;
        }
        if (temp->next == NULL)
            break;
        temp = temp->next;
    }

    s_user = malloc(sizeof(user));

    s_user->username = U;

    s_user->password = P;

    s_user->next = NULL;
    temp = last_user(Head);
    temp->next = s_user;

    printf("U: %s   P:%s  next:%p\n", temp->username, temp->password, temp->next);
    printf("U: %s   P:%s  next:%p\n", s_user->username, s_user->password, s_user->next);

    printf("Account created.\n");
}

user *L_I(char *input_line, user *Head) {
    int ch = 0;
    input_line += 6;
    char *U = (char *)malloc(SIZE * sizeof(char));
    if (!U)
        return NULL;
    char *P = (char *)malloc(SIZE * sizeof(char));
    if (!P)
        return NULL;
    if (strlen(input_line) > 0) {
        U = strtok(input_line, " ");
        input_line += strlen(U) + 1;
    } else {
        printf("Invalid username.\n");
        return NULL;
    }
    if (strlen(input_line) > 0)
        P = strtok(input_line, " ");
    else {
        printf("Invalid password.\n");
        return NULL;
    }

    user *temp = Head->next;

    printf("%s\n", temp->username);
    while (strcmp(temp->username, U)) {
        printf("%s\n", temp->username);
        printf("1\n");
        temp = temp->next;
        if (!strcmp(temp->username, U)) {
            printf("2\n");
            if (strcmp(temp->password, P)) {
                printf("Enter the correct password.\n");
                return NULL;
            }
            printf("3\n");
            ch = 1;
            break;
        }
    }
    printf("4\n");
    if (ch) {
        printf("Logged in.");
        return temp;
    } else {
        printf("User not found.\n");
        return NULL;
    }
}

void L_O() {
    if (l_user) {
        l_user = NULL;
        printf("Logged out.\n");
    } else
        printf("Log in first.\n");
}
