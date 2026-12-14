#include "commands.h"

int main() {
    User_Head = malloc(sizeof(user));
    User_Head->next_user = NULL;
    current_user = NULL;
    while (1) {
        free(Input_Text);
        read_command();
        Reply_Command();
    }

    return 0;
}
