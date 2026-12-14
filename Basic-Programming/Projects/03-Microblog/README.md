[University Projects](../../../README.md) / Basic Programming / Projects

# Command-line microblog

A C exercise in parsing commands and maintaining linked lists. Each account owns a list of posts. Each post stores its text, a per-user ID, a like count, and a pointer to the next post.

## Command reference

| Command | Purpose |
| --- | --- |
| `signup <user> <password>` | Create an account |
| `login <user> <password>` · `logout` | Start or end a session |
| `post <text>` | Add a post to the current account |
| `like <user> <id>` | Look up a post by author and ID and increment its like count |
| `delete <id>` | Remove a post from the current account |
| `info` · `find_user <user>` | Inspect the current account or look up another user |
| `save` | Write the current lists to local text files |

## Implementation

[main.c](main.c) initializes the head of the account list and enters a command loop. [definitions.h](definitions.h) defines the two record types. [commands.h](commands.h) separates the first word of a line from its arguments, dispatches the command, and updates the relevant list.

The [alternate implementation](alternate/main.c) separates [command handling](alternate/commands.h) from [post operations](alternate/actions.h). An earlier [session prototype](prototype/session.h) focuses on registration and login. These versions are independent.

> **Use fictional data only.** This classroom exercise displays passwords and writes them in plain text to `accounts.txt`. Saving also overwrites `posts.txt`. Both files are ignored by Git.
