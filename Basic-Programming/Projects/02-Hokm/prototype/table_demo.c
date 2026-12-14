#include <stdio.h>

int rank_at(int own_cards[4][11], int x) {
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 11; j++) {
            if (own_cards[i][j] == 1) {
                x--;
                if (x == -1)
                    return j + 1;
            }
        }
    }
}
int suit_at(int own_cards[4][11], int x) {
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 11; j++) {
            if (own_cards[i][j] == 1) {
                x--;
                if (x == -1)
                    return i;
            }
        }
    }
}
char suit_label(int x) {
    switch (x) {
    case 0:
        return 'A';
        break;
    case 1:
        return 'B';
        break;
    case 2:
        return 'C';
        break;
    case 3:
        return 'D';
        break;
    }
}

void draw_table(int own_cards[4][11], int tricks_1, int tricks_2, int card_1, int card_2,
                int card_3, int card_4) {

    for (int i = 0; i < 12; i++)
        printf("  ");
    printf("P3\n");
    for (int i = 0; i < 2; i++)
        printf(" ");

    for (int i = 0; i < 23; i++)
        printf(" -");

    printf("  team1 : %d\n", tricks_1);

    printf("  |");
    for (int i = 0; i < 21; i++)
        printf(" ");
    if (card_3 == -1)
        printf("   ");
    else
        printf("%c%d", suit_label(card_3 % 10), card_3 / 10);
    if (card_3 / 10 < 10 && card_3 != -1)
        printf(" ");
    for (int i = 0; i < 21; i++)
        printf(" ");
    printf("|\n");
    int n = 40;

    for (int i = 0; i < 15; i++) {
        if (i == 8) {
            printf("P2|");
            if (card_2 != -1)
                printf("%c%d", suit_label(card_2 % 10), card_2 / 10);
        } else
            printf("  |");

        if (i == 8 && card_2 != -1 && card_4 != -1) {
            if (card_2 / 10 > 9 && card_3 / 10 > 9) {
                for (int j = 0; j < n - 3; j++)
                    printf(" ");
            } else if (card_2 / 10 > 9 || card_4 / 10 > 9) {
                for (int j = 0; j < n - 1; j++)
                    printf(" ");
            } else {
                for (int j = 0; j < n; j++)
                    printf(" ");
            }
        }

        else if (i == 8 && (card_2 != -1 || card_4 != -1)) {
            if (card_2 / 10 > 9 || card_4 / 10 > 9) {
                for (int j = 0; j < n; j++)
                    printf(" ");
            } else {
                for (int j = 0; j < n + 3; j++)
                    printf(" ");
            }
        } else if (i == 8) {
            for (int j = 0; j < n + 5; j++)
                printf(" ");
        } else {
            for (int j = 0; j < n + 4; j++)
                printf(" ");
        }
        if (i == 8) {
            if (card_4 != -1)
                printf(" %c%d", suit_label(card_4 % 10), card_4 / 10);

            printf("|P4");
        } else
            printf(" |");
        printf("\n");
    }

    printf("  |");
    for (int i = 0; i < 21; i++)
        printf(" ");
    if (card_1 == -1)
        printf("   ");
    else
        printf("%c%d", suit_label(suit_at(own_cards, card_1)), rank_at(own_cards, card_1));
    if (rank_at(own_cards, card_1) < 10 && card_1 != -1)
        printf(" ");
    for (int i = 0; i < 21; i++)
        printf(" ");
    printf("|\n");

    for (int i = 0; i < 2; i++)
        printf(" ");
    for (int i = 0; i < 23; i++)
        printf(" -");

    printf("  team2 : %d\n", tricks_2);

    for (int i = 0; i < 12; i++)
        printf("  ");
    printf("P1\n");

    for (int i = 0; i < 8; i++)
        printf(" ");
    for (int i = 0; i < 23; i++)
        printf("- ");
    printf("\n");
    printf("symbol ");
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 11; j++) {
            if (own_cards[i][j] == 1) {
                printf("| %c ", suit_label(i));
            }
        }
    }
    printf("|\n");

    for (int i = 0; i < 8; i++)
        printf(" ");
    for (int i = 0; i < 23; i++)
        printf("- ");
    printf("\n");
    printf("number ");
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 11; j++) {
            if (own_cards[i][j] == 1) {
                printf("| %d ", j + 1);
            }
        }
    }
    printf("|\n");

    for (int i = 0; i < 8; i++)
        printf(" ");
    for (int i = 0; i < 23; i++)
        printf("- ");
    printf("\n");

    for (int i = 0; i < 8; i++)
        printf(" ");
    for (int i = 0; i < 11; i++)
        printf(" %d  ", i);
    printf("\n");
}

int main() {
    int tricks_1 = 2, tricks_2 = 4, selected_card = 0;
    int a[4][11];
    for (int i = 0; i < 4; i++)
        for (int j = 0; j < 11; j++)
            a[i][j] = 0;
    a[0][1] = 1;
    a[0][2] = 1;
    a[0][6] = 1;
    a[0][9] = 1;
    a[1][4] = 1;
    a[1][5] = 1;
    a[1][10] = 1;
    a[2][2] = 1;
    a[2][7] = 1;
    a[3][5] = 1;
    a[3][0] = 1;

    draw_table(a, 0, 0, -1, -1, 102, -1);
    printf("Select a card: ");
    scanf("%d", &selected_card);
    printf("\n\n");
    draw_table(a, tricks_1, tricks_2, selected_card, 101, 70, 112);
    draw_table(a, tricks_1, tricks_2, selected_card, 101, 70, 12);
    draw_table(a, tricks_1, tricks_2, selected_card, 41, 70, 12);
    draw_table(a, tricks_1, tricks_2, selected_card, 41, 70, 112);
    draw_table(a, tricks_1, tricks_2, selected_card, -1, 70, 112);
    draw_table(a, tricks_1, tricks_2, selected_card, -1, 70, 12);
    draw_table(a, tricks_1, tricks_2, selected_card, 41, 70, -1);
    draw_table(a, tricks_1, tricks_2, selected_card, 111, 70, -1);
}
