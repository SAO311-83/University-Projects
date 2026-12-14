#include <stdio.h>

int main() {

    int room, floor_number, office_number, jump_count = 0, zone;
    float initial_height, jump_height = 0, target_height;

    printf("Enter the office number:\n");
    scanf("%d", &office_number);
    printf("Enter the initial jump height:\n");
    scanf("%f", &initial_height);
    // The final two digits encode the room.
    room = office_number % 100;
    floor_number = office_number / 100;

    target_height = floor_number * 2 + 1;
    jump_height = initial_height;

    do {
        jump_height += initial_height / 2;
        jump_count++;
    } while (jump_height < target_height);

    zone = (room + 3) / 4;

    printf("Trampoline zone: %d\nRequired jumps: %d\n", zone, jump_count);
    return 0;
}
