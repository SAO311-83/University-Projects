#include <stdlib.h>
#include <string.h>
#include <stdio.h>

#define POST 'p'
#define LIKE 'l'

typedef struct post_properties post;
typedef struct user_properties user;

struct post_properties {
    char *text;
    int likes;
    int post_id;
    post *next_post;
};
struct user_properties {
    char *username;
    char *password;
    int Post_Count;
    int Post_Index;
    post *posts;
    user *next_user;
};

char Command_Type;
char *Input_Text;
user *User_Head, *current_user;

void Posting(void) {
    post *Temp;
    if (!current_user) {
        printf("\nPlease log in first.");
        return;
    }
    Temp = malloc(sizeof(post));
    Temp->text = Input_Text;
    current_user->Post_Index++;
    current_user->Post_Count++;
    Temp->post_id = current_user->Post_Index;
    Temp->likes = 0;
    Temp->next_post = current_user->posts->next_post;
    current_user->posts->next_post = Temp;
}

void like(void) {
    if (!current_user) {
        printf("Please log in first.");
        return;
    }
    char *test1;
    int test2 = 0;
    if (strlen(Input_Text) > 0) {
        test1 = strtok(Input_Text, " ");
        Input_Text += strlen(test1) + 1;
    }
    if (strlen(Input_Text) > 0) {
        test2 = atoi(Input_Text);
        if (test2 == 0) {
            printf("wrong ID");
            return;
        }
    } else {
        printf("\n Incorrect username or postid...");
        return;
    }
    user *Temp;
    Temp = User_Head->next_user;
    while (Temp) {
        if (strcmp(Temp->username, test1)) {
            post *Temp2 = Temp->posts->next_post;
            while (Temp2) {
                if (Temp2->post_id == test2) {
                    Temp2->likes++;
                    printf("\nPost of the user:%s with post ID:%d liked.", test1, test2);
                    return;
                }
                Temp2 = Temp2->next_post;
            }
        }
        Temp = Temp->next_user;
    }
    printf("\nPost not found.");
}

void Info(void) {
    if (!current_user) {
        printf("Please log in first.");
        return;
    }
    printf("\nUsername:%s  ", current_user->username);
    printf("Password:%s   Post No:%d", current_user->password, current_user->Post_Count);
    post *Temp;
    Temp = current_user->posts->next_post;
    while (Temp) {
        printf("\nUsername:%s  Post ID:%d  Likes:%d  Post:[%s]", current_user->username,
               Temp->post_id, Temp->likes, Temp->text);
        Temp = Temp->next_post;
    }
}
void Delete_post(void) {
    if (!current_user) {
        printf("please login first.");
        return;
    }
    post *Temp = current_user->posts;
    while (Temp) {
        if (Temp->next_post->post_id == atoi(Input_Text)) {
            Temp->next_post = Temp->next_post->next_post;
            printf("Post deleted successfully.");
            return;
        }
        Temp = Temp->next_post;
    }
    printf("post not found.");
    return;
}
