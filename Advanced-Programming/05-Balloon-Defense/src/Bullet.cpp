#include "Bullet.hpp"
#include <cmath>

Bullet::Bullet(sf::Vector2f pos, Balloon *tgt) : target(tgt) {
    shape.setRadius(5.f);
    shape.setFillColor(sf::Color::Yellow);
    shape.setOrigin({5.f, 5.f});
    shape.setPosition(pos);

    if (target) {
        sf::Vector2f dir = target->getPosition() - pos;
        float len = std::sqrt(dir.x * dir.x + dir.y * dir.y);
        if (len != 0.f)
            velocity = (dir / len) * speed;
    }
}

void Bullet::update(float dt) { shape.move(velocity * dt); }

void Bullet::draw(sf::RenderWindow &window) const { window.draw(shape); }

bool Bullet::isOffscreen(float width, float height) const {
    sf::Vector2f pos = shape.getPosition();
    return pos.x < 0 || pos.y < 0 || pos.x > width || pos.y > height;
}

bool Bullet::hitTarget() const {
    if (!target)
        return false;

    sf::Vector2f diff = target->getPosition() - shape.getPosition();
    float dist = std::sqrt(diff.x * diff.x + diff.y * diff.y);

    constexpr float hitRadius = 25.f;
    return dist < hitRadius;
}

Balloon *Bullet::getTarget() const { return target; }
void Bullet::applyEffect(std::vector<std::unique_ptr<Balloon>> &balloons) {
    if (target && target->isAlive())
        target->damage();
}

std::vector<std::unique_ptr<Balloon>>
Bullet::applyEffectAndSplit(std::vector<std::unique_ptr<Balloon>> & /*allBalloons*/) {
    std::vector<std::unique_ptr<Balloon>> children;

    if (target && target->isAlive()) {
        children = target->damageAndSplit();
    }

    return children;
}
