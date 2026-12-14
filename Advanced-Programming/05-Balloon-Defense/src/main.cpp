#include <SFML/Graphics.hpp>
#include <iostream>
#include <optional>
#include <memory>
#include <vector>
#include <algorithm>
#include "Map.hpp"
#include "Balloon.hpp"
#include "WaveManager.hpp"
#include "Tower.hpp"
#include "Bullet.hpp"

// Tower costs
constexpr int NORMAL_TOWER_COST = 50;
constexpr int ICE_TOWER_COST = 75;
constexpr int BOMB_TOWER_COST = 100;

int main() {
    Map map;
    if (!map.loadFromFile("assets/map.txt")) {
        std::cerr << "Failed to load map.txt\n";
        return 1;
    }

    const float TILE_SIZE = 64.f;
    const float PANEL_WIDTH = 220.f;
    float mapWidth = map.getWidth() * TILE_SIZE;
    float mapHeight = map.getHeight() * TILE_SIZE;

    sf::RenderWindow window({sf::VideoMode({static_cast<unsigned int>(mapWidth + PANEL_WIDTH),
                                            static_cast<unsigned int>(mapHeight)}),
                             "Balloon Defense"});

    sf::Texture grassTexture, pathTexture;
    if (!grassTexture.loadFromFile("assets/dash.png") ||
        !pathTexture.loadFromFile("assets/O.png")) {
        std::cerr << "Failed to load tile textures!\n";
        return 1;
    }

    sf::Font font("assets/Underdog-Regular.ttf");

    std::vector<std::unique_ptr<Balloon>> balloons;
    std::vector<Tower> towers;
    auto path = map.getPathPoints(TILE_SIZE);
    if (path.empty()) {
        std::cerr << "Path is empty!\n";
        return 1;
    }

    WaveManager waveManager(path);
    TowerType selectedTowerType = TowerType::None;
    int money = 150;
    int lives = 20;

    // Tower selection buttons
    sf::RectangleShape normalButton(sf::Vector2f(PANEL_WIDTH - 40.f, 50.f));
    normalButton.setPosition({mapWidth + 20.f, 30.f});
    sf::Text normalLabel(font, "Normal", 16);
    normalLabel.setPosition({normalButton.getPosition().x, normalButton.getPosition().y - 20.f});

    sf::RectangleShape iceButton(sf::Vector2f(PANEL_WIDTH - 40.f, 50.f));
    iceButton.setPosition({mapWidth + 20.f, 100.f});
    sf::Text iceLabel(font, "Ice", 16);
    iceLabel.setPosition({iceButton.getPosition().x, iceButton.getPosition().y - 20.f});

    sf::RectangleShape bombButton(sf::Vector2f(PANEL_WIDTH - 40.f, 50.f));
    bombButton.setPosition({mapWidth + 20.f, 170.f});
    sf::Text bombLabel(font, "Bomb", 16);
    bombLabel.setPosition({bombButton.getPosition().x, bombButton.getPosition().y - 20.f});

    sf::Text hud(font, "", 18);
    hud.setFillColor(sf::Color::White);
    hud.setPosition({mapWidth + 10.f, 240.f});

    // Start button
    bool gameStarted = false;
    bool gameOver = false;

    sf::RectangleShape startButton(sf::Vector2f(120.f, 50.f));
    startButton.setFillColor(sf::Color(0, 150, 0));
    startButton.setPosition({(mapWidth + PANEL_WIDTH) / 2.f - 60.f, mapHeight / 2.f - 25.f});

    sf::Text startText(font, "Start", 24);
    startText.setPosition({startButton.getPosition().x + 25.f, startButton.getPosition().y + 10.f});
    startText.setFillColor(sf::Color::White);

    sf::Text gameOverText(font, "Game Over", 40);
    gameOverText.setFillColor(sf::Color::Red);
    gameOverText.setPosition({(mapWidth + PANEL_WIDTH) / 2.f - 100.f, mapHeight / 2.f - 50.f});

    sf::Clock clock;

    while (window.isOpen()) {
        while (const std::optional<sf::Event> event = window.pollEvent()) {
            if (event->is<sf::Event::Closed>())
                window.close();

            if (event->is<sf::Event::MouseButtonPressed>()) {
                const auto *mouseEvent = event->getIf<sf::Event::MouseButtonPressed>();
                if (mouseEvent) {
                    sf::Vector2f mousePos = window.mapPixelToCoords(mouseEvent->position);

                    if (!gameStarted) {
                        if (startButton.getGlobalBounds().contains(mousePos)) {
                            gameStarted = true;
                        }
                        continue;
                    }

                    if (normalButton.getGlobalBounds().contains(mousePos))
                        selectedTowerType = TowerType::Normal;
                    else if (iceButton.getGlobalBounds().contains(mousePos))
                        selectedTowerType = TowerType::Ice;
                    else if (bombButton.getGlobalBounds().contains(mousePos))
                        selectedTowerType = TowerType::Bomb;
                    else if (mousePos.x < mapWidth) {
                        int x = static_cast<int>(mousePos.x / TILE_SIZE);
                        int y = static_cast<int>(mousePos.y / TILE_SIZE);
                        if (x >= 0 && y >= 0 && x < map.getWidth() && y < map.getHeight()) {
                            if (map.getCell(y, x) == CellType::TowerPlace) {
                                sf::Vector2f pos((x + 0.5f) * TILE_SIZE, (y + 0.5f) * TILE_SIZE);
                                if (selectedTowerType == TowerType::Normal &&
                                    money >= NORMAL_TOWER_COST) {
                                    towers.emplace_back(pos, TowerType::Normal);
                                    money -= NORMAL_TOWER_COST;
                                } else if (selectedTowerType == TowerType::Ice &&
                                           money >= ICE_TOWER_COST) {
                                    towers.emplace_back(pos, TowerType::Ice);
                                    money -= ICE_TOWER_COST;
                                } else if (selectedTowerType == TowerType::Bomb &&
                                           money >= BOMB_TOWER_COST) {
                                    towers.emplace_back(pos, TowerType::Bomb);
                                    money -= BOMB_TOWER_COST;
                                }
                                selectedTowerType = TowerType::None;
                            }
                        }
                    }
                }
            }
        }

        float dt = clock.restart().asSeconds();

        // Show the start screen before the first wave.
        if (!gameStarted) {
            window.clear();
            window.draw(startButton);
            window.draw(startText);
            window.display();
            continue;
        }

        // Show the end screen after the game ends.
        if (gameOver) {
            window.clear(sf::Color::Black);
            window.draw(gameOverText);
            window.display();
            continue;
        }

        waveManager.update(balloons, dt);
        for (auto &b : balloons)
            b->update(dt);
        for (auto &t : towers)
            t.update(dt, balloons);

        for (auto &tower : towers) {
            auto &bullets = tower.getBullets();
            std::vector<Bullet *> toRemove;
            std::vector<std::unique_ptr<Balloon>> newBalloons;

            for (auto &bulletPtr : bullets) {
                auto *target = bulletPtr->getTarget();
                if (target && target->isAlive() && bulletPtr->hitTarget()) {
                    money += target->getRewardValue();
                    auto children = bulletPtr->applyEffectAndSplit(balloons);
                    for (auto &child : children)
                        newBalloons.push_back(std::move(child));
                    toRemove.push_back(bulletPtr.get());
                }
            }

            bullets.erase(std::remove_if(bullets.begin(), bullets.end(),
                                         [&](const std::unique_ptr<Bullet> &b) {
                                             return std::find(toRemove.begin(), toRemove.end(),
                                                              b.get()) != toRemove.end();
                                         }),
                          bullets.end());

            balloons.insert(balloons.end(), std::make_move_iterator(newBalloons.begin()),
                            std::make_move_iterator(newBalloons.end()));
        }

        // Remove popped balloons and those that reached the finish.
        balloons.erase(std::remove_if(balloons.begin(), balloons.end(),
                                      [&](const std::unique_ptr<Balloon> &b) {
                                          if (!b->isAlive())
                                              return true;
                                          if (b->reachedEnd()) {
                                              lives--;
                                              if (lives <= 0)
                                                  gameOver = true;
                                              return true;
                                          }
                                          return false;
                                      }),
                       balloons.end());

        // Update the buttons for the current balance.
        normalButton.setFillColor(money < NORMAL_TOWER_COST ? sf::Color(80, 80, 80)
                                                            : sf::Color(100, 100, 255));
        iceButton.setFillColor(money < ICE_TOWER_COST ? sf::Color(80, 80, 80)
                                                      : sf::Color(100, 200, 255));
        bombButton.setFillColor(money < BOMB_TOWER_COST ? sf::Color(80, 80, 80)
                                                        : sf::Color(255, 180, 0));

        hud.setString("Money: " + std::to_string(money) + " \nLives: " + std::to_string(lives));

        window.clear();
        for (int y = 0; y < map.getHeight(); ++y) {
            for (int x = 0; x < map.getWidth(); ++x) {
                auto cell = map.getCell(y, x);
                const sf::Texture &texture =
                    (cell == CellType::Path || cell == CellType::Start || cell == CellType::End)
                        ? pathTexture
                        : grassTexture;
                sf::Sprite tile(texture);
                sf::Vector2u texSize = texture.getSize();
                tile.setScale({TILE_SIZE / static_cast<float>(texSize.x),
                               TILE_SIZE / static_cast<float>(texSize.y)});
                tile.setPosition({x * TILE_SIZE, y * TILE_SIZE});
                window.draw(tile);
            }
        }

        for (auto &b : balloons)
            b->draw(window);
        for (auto &t : towers)
            t.draw(window);

        sf::RectangleShape panel(sf::Vector2f(PANEL_WIDTH, mapHeight));
        panel.setPosition({mapWidth, 0.f});
        panel.setFillColor(sf::Color(50, 50, 50));
        window.draw(panel);

        window.draw(normalLabel);
        window.draw(normalButton);
        window.draw(iceLabel);
        window.draw(iceButton);
        window.draw(bombLabel);
        window.draw(bombButton);
        window.draw(hud);

        window.display();
    }

    return 0;
}
