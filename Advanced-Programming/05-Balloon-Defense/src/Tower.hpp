#ifndef TOWER_HPP
#define TOWER_HPP

#include <SFML/Graphics.hpp>
#include <vector>
#include <memory>
#include "Balloon.hpp"
#include "Bullet.hpp"
#include "IceBullet.hpp"
#include "BombBullet.hpp"

enum class TowerType { None, Normal, Ice, Bomb };

class Tower {
  public:
    Tower(sf::Vector2f position, TowerType type = TowerType::Normal);

    void update(float dt, std::vector<std::unique_ptr<Balloon>> &balloons);
    void draw(sf::RenderWindow &window) const;

    const std::vector<std::unique_ptr<Bullet>> &getBullets() const;
    std::vector<std::unique_ptr<Bullet>> &getBullets();

  private:
    sf::CircleShape shape;
    float range = 150.f;
    float cooldown = 1.0f;
    float timeSinceLastShot = 0.f;
    TowerType type;

    std::vector<std::unique_ptr<Bullet>> bullets;

    Balloon *findTarget(std::vector<std::unique_ptr<Balloon>> &balloons);
};

#endif
