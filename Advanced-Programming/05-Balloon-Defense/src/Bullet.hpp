#pragma once

#include <SFML/Graphics.hpp>
#include "Balloon.hpp"

class Bullet {
  public:
    Bullet(sf::Vector2f pos, Balloon *target);
    virtual ~Bullet() = default;
    virtual void applyEffect(std::vector<std::unique_ptr<Balloon>> &balloons);
    void update(float dt);
    void draw(sf::RenderWindow &window) const;
    bool isOffscreen(float w, float h) const;
    Balloon *getTarget() const;
    bool hitTarget() const;
    virtual std::vector<std::unique_ptr<Balloon>>
    applyEffectAndSplit(std::vector<std::unique_ptr<Balloon>> &allBalloons);

  protected:
    sf::CircleShape shape;
    sf::Vector2f velocity;
    float speed = 1000.f;
    Balloon *target;
};
