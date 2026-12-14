[University Projects](../../README.md) / [Advanced Programming](../) / Project 05

# Balloon Defense

**Team Khalij Fars** · [Arman Ouraie](https://github.com/SAO311-83) and [Niywzi](https://github.com/Niywzi) · C++20 and SFML

A two-person tower defense project. Five waves of balloons follow a route across a tile map. Players spend a limited budget to place towers and lose a life for each balloon that reaches the finish.

## Playing the game

Click **Start**, choose a tower in the side panel, then click an available grass tile. The initial budget is 150 and the player starts with 20 lives.

| Artwork | Tower | Cost | Behavior |
| :---: | --- | ---: | --- |
| ![Normal tower](assets/normalTower.png) | Normal | 50 | Targets an individual balloon |
| ![Ice tower](assets/iceTower.png) | Ice | 75 | Temporarily stops a balloon |
| ![Bomb tower](assets/bombTower.png) | Bomb | 100 | Affects a group of nearby balloons |

## How the game is organized

- [Map.cpp](src/Map.cpp) traces the route from `S` to `F` through the `O` tiles in [map.txt](assets/map.txt). A dash marks a potential tower location.
- [WaveConfigs.hpp](src/WaveConfigs.hpp) defines the mix of colors and timing for each wave. [WaveManager.cpp](src/WaveManager.cpp) schedules arrivals.
- [main.cpp](src/main.cpp) coordinates input, frame updates, collisions, and drawing. [Tower.cpp](src/Tower.cpp) and [Balloon.cpp](src/Balloon.cpp) maintain the state of the game objects.

## Contributions and resources

My contributions included the initial tower and projectile classes, changes to balloon behavior, integration into the game loop, and a build configuration update. The complete game is a joint submission.

The [Makefile](Makefile) targets `TD` and uses Homebrew paths for SFML 3. The executable expects the [assets directory](assets/) in its working directory. The [window prototype](prototype/window.cpp) is a separate SFML setup exercise.

The bundled Underdog typeface by Sergey Steblina and Jovanny Lemonad is distributed under the [SIL Open Font License 1.1](assets/OFL.txt).
