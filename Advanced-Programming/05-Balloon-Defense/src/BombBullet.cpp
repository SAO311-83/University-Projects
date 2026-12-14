#include "BombBullet.hpp"
#include <cmath>

BombBullet::BombBullet(sf::Vector2f pos, Balloon *target, float radius)
    : Bullet(pos, target), explosionRadius(radius) {
    shape.setFillColor(sf::Color::Yellow);
}

void BombBullet::applyEffect(std::vector<std::unique_ptr<Balloon>> &balloons) {
    for (auto &b : balloons) {
        sf::Vector2f diff = b->getPosition() - shape.getPosition();
        float dist = std::sqrt(diff.x * diff.x + diff.y * diff.y);
        if (dist <= explosionRadius && b->isAlive()) {
            b->damage();
        }
    }
}
std::vector<std::unique_ptr<Balloon>>
BombBullet::applyEffectAndSplit(std::vector<std::unique_ptr<Balloon>> &balloons) {
    std::vector<std::unique_ptr<Balloon>> newBalloons;
    const float radius = 80.f;
    int usedValue = 0;

    std::vector<std::pair<float, Balloon *>> targets;

    for (auto &b : balloons) {
        if (!b->isAlive())
            continue;

        float dist = std::hypot(b->getPosition().x - shape.getPosition().x,
                                b->getPosition().y - shape.getPosition().y);

        if (dist <= radius)
            targets.emplace_back(dist, b.get());
    }

    // Sort by distance, nearest first.
    std::sort(targets.begin(), targets.end(), [](auto &a, auto &b) { return a.first < b.first; });

    for (auto &[dist, balloon] : targets) {
        int value = 0;
        switch (balloon->getType()) {
        case BalloonType::Red:
            value = 1;
            break;
        case BalloonType::Blue:
            value = 2;
            break;
        case BalloonType::Green:
            value = 4;
            break;
        }

        if (usedValue + value > 5)
            break; // Stop at the value limit.

        usedValue += value;

        if (dist <= radius / 2.f) {
            auto firstSplit = balloon->damageAndSplit();
            for (auto &newB : firstSplit) {
                auto secondSplit = newB->damageAndSplit();
                for (auto &child : secondSplit)
                    newBalloons.push_back(std::move(child));
            }
            balloon->kill();
        } else {
            auto split = balloon->damageAndSplit();
            for (auto &child : split)
                newBalloons.push_back(std::move(child));
        }
    }

    return newBalloons;
}
