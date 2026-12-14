#include <stdio.h>
#include "game.h"

int main() {
    int card[44] = {0,  1,  2,  3,  4,  5,  6,  7,  8,  9,  10, 11, 12, 13, 14,
                    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
                    30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43};
    int p1[4][12], p2[4][12], p3[4][12], p4[4][12], table_cards[2][4];

    int tricks_1 = 0, tricks_2 = 0, card_1 = -1, card_2 = -1, card_3 = -1, card_4 = -1, trump,
        sets_1 = 0, sets_2 = 0, leader = 1, previous_leader, x = 0;
    char trump_choice[2];

    while (sets_1 < 5 && sets_2 < 5) {
        tricks_1 = 0;
        tricks_2 = 0;
        leader = 1;
        trump = 5;
        x = 0;
        trump_choice[0] = '~';
        for (int i = 0; i < 4; i++) {
            for (int j = 0; j < 12; j++) {
                p1[i][j] = 0;
                p2[i][j] = 0;
                p3[i][j] = 0;
                p4[i][j] = 0;
            }
        }
        deal(p1, p2, p3, p4, trump_choice, card, sets_1, sets_2);
        while (trump == 5) {
            trump_choice[0] = '~';
            scanf("%c", &trump_choice[0]);
            switch (trump_choice[0]) {
            case 'A':
                trump = 0;
                break;
            case 'B':
                trump = 1;
                break;
            case 'C':
                trump = 2;
                break;
            case 'D':
                trump = 3;
                break;
            default:
                trump = 5;
                if (trump_choice[0] != '\n')
                    printf("Choose a valid trump suit (A, B, C, D).\n");
            }
        }

        while (tricks_1 < 6 && tricks_2 < 6) {

            card_1 = -1, card_2 = -1, card_3 = -1, card_4 = -1;

            play_trick(p1, p2, p3, p4, table_cards, trump, leader, card_1, card_2, card_3, card_4,
                       tricks_1, tricks_2, sets_1, sets_2);

            previous_leader = leader;
            if (previous_leader + winning_index(table_cards, trump) <= 4)
                leader = previous_leader + winning_index(table_cards, trump);
            else
                leader = (previous_leader + winning_index(table_cards, trump)) % 4;

            if (leader % 2 == 1)
                tricks_1++;
            else
                tricks_2++;
        }
        if (tricks_1 == 6)
            sets_1++;
        else
            sets_2++;
    }
    return 0;
}
