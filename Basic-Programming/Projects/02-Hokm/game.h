#include <stdio.h>
#include "bot.h"
#include "deal.h"

// The winner of the previous trick leads.
void play_trick(int p1[4][12], int p2[4][12], int p3[4][12], int p4[4][12], int table[2][4],
                int trump, int leader, int card_1, int card_2, int card_3, int card_4, int tricks_1,
                int tricks_2, int sets_1, int sets_2) {
    for (int i = 0; i < 2; i++)
        for (int j = 0; j < 4; j++)
            table[i][j] = 0;

    if (leader == 1) {

        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Enter a card index:\n");
        scanf("%d", &card_1);
        while ((card_1 > 10 - (tricks_1 + tricks_2)) || (card_1 < 0)) {
            printf("Enter an index from your hand.\n");
            scanf("%d", &card_1);
        }
        table[0][0] = suit_at(p1, card_1);
        table[1][0] = rank_at(p1, card_1) - 1;

        card_2 = bot(p2, table, trump, 1);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][1] = card_2 % 10;
        table[1][1] = card_2 / 10;
        card_3 = bot(p3, table, trump, 2);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][2] = card_3 % 10;
        table[1][2] = card_3 / 10;
        card_4 = bot(p4, table, trump, 3);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][3] = card_4 % 10;
        table[1][3] = card_4 / 10;

    }

    else if (leader == 2) {
        card_2 = bot(p2, table, trump, 0);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][0] = card_2 % 10;
        table[1][0] = card_2 / 10;
        card_3 = bot(p3, table, trump, 1);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][1] = card_3 % 10;
        table[1][1] = card_3 / 10;
        card_4 = bot(p4, table, trump, 2);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][2] = card_4 % 10;
        table[1][2] = card_4 / 10;
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Enter a card index:\n");
        scanf("%d", &card_1);
        while ((card_1 > 10 - (tricks_1 + tricks_2)) || (card_1 < 0)) {
            printf("Enter an index from your hand.\n");
            scanf("%d", &card_1);
        }
        table[0][3] = suit_at(p1, card_1);
        table[1][3] = rank_at(p1, card_1) - 1;

    }

    else if (leader == 3) {
        card_3 = bot(p3, table, trump, 0);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][0] = card_3 % 10;
        table[1][0] = card_3 / 10;
        card_4 = bot(p4, table, trump, 1);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][1] = card_4 % 10;
        table[1][1] = card_4 / 10;
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Enter a card index:\n");
        scanf("%d", &card_1);
        while ((card_1 > 10 - (tricks_1 + tricks_2)) || (card_1 < 0)) {
            printf("Enter an index from your hand.\n");
            scanf("%d", &card_1);
        }
        table[0][2] = suit_at(p1, card_1);
        table[1][2] = rank_at(p1, card_1) - 1;

        card_2 = bot(p2, table, trump, 3);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][3] = card_2 % 10;
        table[1][3] = card_2 / 10;
    }

    else {
        card_4 = bot(p4, table, trump, 0);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][0] = card_4 % 10;
        table[1][0] = card_4 / 10;
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Enter a card index:\n");
        scanf("%d", &card_1);
        while ((card_1 > 10 - (tricks_1 + tricks_2)) || (card_1 < 0)) {
            printf("Enter an index from your hand.\n");
            scanf("%d", &card_1);
        }

        table[0][1] = suit_at(p1, card_1);
        table[1][1] = rank_at(p1, card_1) - 1;

        card_2 = bot(p2, table, trump, 2);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][2] = card_2 % 10;
        table[1][2] = card_2 / 10;
        card_3 = bot(p3, table, trump, 3);
        draw_table(p1, tricks_1, tricks_2, card_1, card_2, card_3, card_4, sets_1, sets_2);
        printf("Waiting for the next player.\n");
        table[0][3] = card_3 % 10;
        table[1][3] = card_3 / 10;
    }
    p1[suit_at(p1, card_1)][rank_at(p1, card_1) - 1] = 0;
}
