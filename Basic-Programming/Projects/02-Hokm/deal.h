#include <stdio.h>
#include <time.h>
#include <stdlib.h>
#include "graphics.h"

void shuffle_card(int *card) {
    int i, r, temp;
    for (temp = 0, i = 0; temp < 44; i++, temp++)
        card[temp] = i;
    srand(time(NULL));
    for (i = 43; i > 0; i--) {
        r = rand() % i;
        temp = card[i];
        card[i] = card[r];
        card[r] = temp;
    }
}

void deal(int A1[4][12], int A2[4][12], int A3[4][12], int A4[4][12], char trump_choice[2],
          int card[43], int sets_1, int sets_2) {
    // Deal five cards to each player before showing the first hand.
    char x;
    shuffle_card(card);
    for (int i = 0; i < 20; i++) {
        if (i < 5 && i >= 0)
            A1[card[i] / 11][card[i] % 11] = 1;
        if (i < 10 && i >= 5)
            A2[card[i] / 11][card[i] % 11] = 1;
        if (i < 15 && i >= 10)
            A3[card[i] / 11][card[i] % 11] = 1;
        if (i < 20 && i >= 15)
            A4[card[i] / 11][card[i] % 11] = 1;
    }
    draw_table(A1, 0, 0, -1, -1, -1, -1, sets_1, sets_2);
    printf("Choose a trump suit (A, B, C, D):\n");

    // Distribute the remaining cards in groups of four and two.
    for (int i = 20; i < 36; i++) {

        if (i < 24 && i >= 20)
            A1[card[i] / 11][card[i] % 11] = 1;
        if (i < 28 && i >= 24)
            A2[card[i] / 11][card[i] % 11] = 1;
        if (i < 32 && i >= 28)
            A3[card[i] / 11][card[i] % 11] = 1;
        if (i >= 32 && i < 36)
            A4[card[i] / 11][card[i] % 11] = 1;
    }
    for (int i = 36; i < 44; i++) {
        if (i < 38 && i >= 36)
            A1[card[i] / 11][card[i] % 11] = 1;
        if (i < 40 && i >= 38)
            A2[card[i] / 11][card[i] % 11] = 1;
        if (i < 42 && i >= 40)
            A3[card[i] / 11][card[i] % 11] = 1;
        if (i < 44 && i >= 42)
            A4[card[i] / 11][card[i] % 11] = 1;
    }
}
