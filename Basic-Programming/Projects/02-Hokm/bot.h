#include <stdio.h>

int winning_index(int table_cards[2][4], int trump) {
    int b = 0;
    int t = 0;
    for (int i = 0; i < 4; i++) {
        if (table_cards[0][i] == table_cards[0][0] && table_cards[1][i] > table_cards[1][b])
            b = i;
        if (table_cards[0][i] == trump && table_cards[0][0] != trump) {
            if (t == 0)
                t = i;
            else if (table_cards[1][i] > table_cards[1][t])
                t = i;
        }
    }
    if (t == 0)
        return b;
    return t;
}

// Play without checking whether the partner leads.
int bot_2(int own_cards[4][12], int table_cards[2][4], int trump, int turn) {
    for (int i = 10; i >= table_cards[1][0]; i--) {
        if (own_cards[table_cards[0][0]][i] == 1) {
            own_cards[table_cards[0][0]][i] = 0;
            return (i * 10) + table_cards[0][0];
        }
    }
    for (int i = 0; i < table_cards[1][0]; i++) {
        if (own_cards[table_cards[0][0]][i] == 1) {
            own_cards[table_cards[0][0]][i] = 0;
            return (i * 10) + table_cards[0][0];
        }
    }
    for (int i = 10; i >= 0; i--) {
        if (own_cards[trump][i] == 1) {
            own_cards[trump][i] = 0;
            return (i * 10) + trump;
        }
    }
    for (int i = 0; i < 11; i++) {
        for (int j = 0; j < 4; j++) {
            if (own_cards[j][i] == 1) {
                own_cards[j][i] = 0;
                return i * 10 + j;
            }
        }
    }
    return -1;
}

int bot(int own_cards[4][12], int table_cards[2][4], int trump, int turn) {
    // Lead with a high non-trump card when possible.
    if (turn == 0) {

        for (int i = 10; i >= 9; i--) {
            for (int j = 0; j < 4; j++) {
                if ((j != trump) && (own_cards[j][i] == 1)) {
                    own_cards[j][i] = 0;
                    return j + (i * 10);
                }
            }
        }
        for (int i = 0; i < 9; i++) {
            for (int j = 0; j < 4; j++) {
                if ((j != trump) && (own_cards[j][i] == 1)) {
                    own_cards[j][i] = 0;
                    return j + (i * 10);
                }
            }
        }
        for (int i = 10; i >= 9; i--) {
            if (own_cards[trump][i] == 1) {
                own_cards[trump][i] = 0;
                return trump + (i * 10);
            }
        }
        for (int i = 0; i < 9; i++) {
            if (own_cards[trump][i] == 1) {
                own_cards[trump][i] = 0;
                return (i * 10) + trump;
            }
        }
    }

    else if (turn == 1) {
        return bot_2(own_cards, table_cards, trump, turn);
    } else {
        // Conserve high cards if the partner is winning.
        if (winning_index(table_cards, trump) == turn - 2) {
            for (int i = 0; i < 11; i++) {
                if (own_cards[table_cards[0][0]][i] == 1) {
                    own_cards[table_cards[0][0]][i] = 0;
                    return i * 10 + table_cards[0][0];
                }
            }
            for (int i = 0; i < 11; i++) {
                for (int j = 0; j < 4; j++)
                    if (trump != j && own_cards[j][i] == 1) {
                        own_cards[j][i] = 0;
                        return (i * 10) + j;
                    }
            }
            for (int i = 0; i < 11; i++) {
                if (own_cards[trump][i] == 1) {
                    own_cards[trump][i] = 0;
                    return (i * 10) + trump;
                }
            }
        } else
            return bot_2(own_cards, table_cards, trump, turn);
    }
    return -1;
}
