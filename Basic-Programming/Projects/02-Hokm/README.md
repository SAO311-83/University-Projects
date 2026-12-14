[University Projects](../../../README.md) / Basic Programming / Projects

# Hokm · Terminal card game

A four-player, trick-taking card game in C. The human player sits at **P1** and partners with **P3** against **P2** and **P4**. Three rule-based bots play the other seats.

## A hand of play

1. The dealer shuffles 44 cards across four suits and shows the first five cards of the human player's hand.
2. Choose a trump suit with `A`, `B`, `C`, or `D`. The full hand has eleven cards.
3. On your turn, enter the **zero-based index** printed beneath a card. The index refers to its current position in the hand.
4. The winning player leads the next trick. Six tricks win a set, and five sets win the match.

## How the bot chooses a card

When leading, the bot looks for a high card outside the trump suit. When following, it checks the lead suit and whether its partner is already winning. If the partner leads, it tries to spend a low card. Otherwise, it looks for a card that can take the trick.

## Source guide

| File | Responsibility |
| --- | --- |
| [main.c](main.c) | Match loop, trump selection, scoring, and rotation of the lead |
| [deal.h](deal.h) | Deck shuffle and staged distribution |
| [game.h](game.h) | Turn order and moves for all four seats |
| [bot.h](bot.h) | Winning-card comparison and bot decisions |
| [graphics.h](graphics.h) | Text table, hand display, and index-to-card conversion |
| [Table prototype](prototype/table_demo.c) | Separate experiment with the terminal layout |

Each hand uses a suit-by-rank grid. The table stores the four plays in turn order, with one row for suits and one for ranks. The winning index is relative to the player who led the trick.
