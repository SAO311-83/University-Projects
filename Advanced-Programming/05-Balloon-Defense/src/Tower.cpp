#include "Tower.hpp"
#include <cmath>

Tower::Tower(sf::Vector2f position, TowerType t) : type(t) {
    shape.setRadius(20.f);
    shape.setOrigin({20.f, 20.f});
    shape.setPosition(position);

    if (type == TowerType::Normal)
        shape.setFillColor(sf::Color::Cyan);
    else if (type == TowerType::Ice)
        shape.setFillColor(sf::Color(100, 200, 255));
}

void Tower::update(float dt, std::vector<std::unique_ptr<Balloon>> &balloons) {
    timeSinceLastShot += dt;

    if (timeSinceLastShot >= cooldown) {
        Balloon *target = findTarget(balloons);
        if (target) {
            if (type == TowerType::Normal) {
                bullets.emplace_back(std::make_unique<Bullet>(shape.getPosition(), target));
            } else if (type == TowerType::Ice) {
                bullets.emplace_back(
                    std::make_unique<IceBullet>(shape.getPosition(), target, 2.0f));
            } else if (type == TowerType::Bomb) {
                bullets.emplace_back(std::make_unique<BombBullet>(shape.getPosition(), target));
            }
            timeSinceLastShot = 0.f;
        }
    }

    for (auto &b : bullets)
        b->update(dt);

    bullets.erase(std::remove_if(bullets.begin(), bullets.end(),
                                 [](const std::unique_ptr<Bullet> &b) {
                                     return b->isOffscreen(2000.f, 2000.f);
                                 }),
                  bullets.end());
}

Balloon *Tower::findTarget(std::vector<std::unique_ptr<Balloon>> &balloons) {
    for (auto &b : balloons) {
        if (!b->isAlive() || b->isFrozen())
            continue;

        sf::Vector2f diff = b->getPosition() - shape.getPosition();
        float dist = std::sqrt(diff.x * diff.x + diff.y * diff.y);
        if (dist <= range) {
            return b.get();
        }
    }
    return nullptr;
}

const std::vector<std::unique_ptr<Bullet>> &Tower::getBullets() const { return bullets; }

std::vector<std::unique_ptr<Bullet>> &Tower::getBullets() { return bullets; }
void Tower::draw(sf::RenderWindow &window) const {
    window.draw(shape);
    for (const auto &b : bullets)
        b->draw(window);
}
