#pragma once

#include <SFML/Graphics.hpp>

enum class BalloonType { Red, Blue, Green };

class Balloon {
  public:
    Balloon(const std::vector<sf::Vector2f> &path, BalloonType type);

    void update(float dt);
    void draw(sf::RenderWindow &window) const;
    void freeze(float duration);
    bool isFrozen() const;

    sf::Vector2f getPosition() const;
    BalloonType getType() const;
    bool isAlive() const;
    void setCurrentTarget(size_t index);
    // Return true to request removal.
    bool damage();
    std::vector<std::unique_ptr<Balloon>> damageAndSplit();
    void setPosition(sf::Vector2f pos);
    void kill();
    bool reachedEnd() const;
    int getRewardValue() const;

  private:
    void updateColor();

    sf::CircleShape shape;
    std::vector<sf::Vector2f> pathPoints;
    std::size_t currentTarget = 0;
    float speed = 100.f;
    float frozenTimer = 0.f;
    BalloonType type;
    bool alive = true;
};
