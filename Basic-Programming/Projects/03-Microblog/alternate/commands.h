#include "actions.h"

#define POST 'p'
#define LIKE 'l'

void Reply_Command(void);
void SignUP(void);
void LogIN(void);
void LogOUT(void);
char command_type(char *world);

void read_command(void) {
    printf("Input Command:\n");
    Input_Text = malloc(sizeof(char));
    scanf("%[^\n]%*c", Input_Text);
    if (strlen(Input_Text) < 3)
        Command_Type = -1;
    else
        Command_Type = command_type(strtok(Input_Text, " "));
}

void Find_user(void) {
    for (user *Temp = User_Head->next_user; Temp; Temp = Temp->next_user) {
        if (strcmp(Temp->username, Input_Text)) {
            printf("\nUsername:%s  ", Temp->username);
            printf("  Post No:%d", Temp->Post_Count);
            post *Temp2;
            Temp2 = Temp->posts->next_post;
            while (Temp2) {
                printf("\nPost ID:%d  Likes:%d  Post:[%s]", Temp2->post_id, Temp2->likes,
                       Temp2->text);
                Temp2 = Temp2->next_post;
            }
            return;
        }
    }
    printf("\nUser not found...");
}

void save(void) {
    user *Temp;
    post *TempP;
    FILE *accounts = fopen("accounts.txt", "w");
    if (accounts == NULL) {
        printf("\nError in creating <accounts.txt>");
        return;
    }
    FILE *fp = fopen("posts.txt", "w");
    if (fp == NULL) {
        printf("\nError in creating <posts.txt>");
        return;
    }

    for (Temp = User_Head->next_user; Temp; Temp = Temp->next_user) {
        fprintf(accounts, "%s %s %d\n", Temp->username, Temp->password, Temp->Post_Count);
        TempP = Temp->posts->next_post;
        while (TempP) {
            fprintf(fp, "%s %s %d\n", TempP->text, Temp->username, TempP->likes);
            TempP = TempP->next_post;
        }
    }
    fclose(accounts);
    fclose(fp);
    printf("\nSaved successfully.");
}
void Reply_Command(void) {
    switch (Command_Type) {
    case 'u':
        SignUP();
        break;
    case 'i':
        LogIN();
        break;
    case 'o':
        LogOUT();
        break;
    case POST:
        Posting();
        break;
    case LIKE:
        like();
        break;
    case 'd':
        Delete_post();
        break;
    case 'n':
        Info();
        break;
    case 'f':
        Find_user();
    case 's':
        save();
        break;

    default:
        printf("Unknown Command\n");
    }
    free(Input_Text);
}

void SignUP(void) {
    char *test1, *test2;
    user *Temp;
    if (strlen(Input_Text) > 0) {
        test1 = strtok(Input_Text, " ");
        Input_Text += strlen(test1) + 1;
    }
    if (strlen(Input_Text) > 0)
        test2 = strtok(Input_Text, " ");
    else {
        printf("\n Incorrect username or password...");
        return;
    }
    for (Temp = User_Head->next_user; Temp; Temp = Temp->next_user) {
        if (strcmp(Temp->username, test1)) {
            printf("\n %s has been taken...Please try again.", test1);
            return;
        }
    }
    Temp = malloc(sizeof(user));
    Temp->username = test1;
    Temp->password = test2;
    post *Temp2 = malloc(sizeof(post));
    Temp->posts = Temp2;
    Temp->posts->next_post = NULL;
    Temp->Post_Count = 0;
    Temp->Post_Index = 0;
    Temp->next_user = User_Head->next_user;
    User_Head->next_user = Temp;
    printf("\nUser:%s has been created successfully.", test1);
}
void LogIN(void) {
    user *Temp;
    char *test1, *test2;
    if (current_user) {
        printf("\n Please log out first.");
        return;
    }
    if (strlen(Input_Text) > 0) {
        test1 = strtok(Input_Text, " ");
        Input_Text += strlen(test1) + 1;
    }
    if (strlen(Input_Text) > 0)
        test2 = strtok(Input_Text, " ");
    else {
        printf("\n Incorrect username or password...");
        return;
    }
    for (Temp = User_Head->next_user; Temp; Temp = Temp->next_user) {
        if (strcmp(Temp->username, test1)) {
            if (!strcmp(Temp->password, test2)) {
                printf("\n Incorrect password...");
                return;
            } else {
                printf("welcome back %s.", test1);
                current_user = Temp;
                return;
            }
        }
    }
    printf("%s does not exist", test1);
}
void LogOUT(void) {
    if (current_user) {
        printf("Goodbye %s.", current_user->username);
        current_user = NULL;
    }
}

char command_type(char *world) {
    if (strcmp(world, "signup")) {
        Command_Type = 'u';
        Input_Text += 7;
    } else if (strcmp(world, "login")) {
        Command_Type = 'i';
        Input_Text += 6;
    } else if (strcmp(world, "logout")) {
        Command_Type = 'o';
        Input_Text += 7;
    } else if (strcmp(world, "post")) {
        Command_Type = POST;
        Input_Text += 5;
    } else if (strcmp(world, "like")) {
        Command_Type = LIKE;
        Input_Text += 5;
    } else if (strcmp(world, "delete")) {
        Command_Type = 'd';
        Input_Text += 7;
    } else if (strcmp(world, "info")) {
        Command_Type = 'n';
        Input_Text += 5;
    } else if (strcmp(world, "find_user")) {
        Command_Type = 'f';
        Input_Text += 10;
    } else if (strcmp(world, "save")) {
        Command_Type = 's';
        Input_Text += 5;

    } else
        Command_Type = -1;
    return Command_Type;
}
