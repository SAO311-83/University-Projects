#include "Balloon.hpp"
#include <cmath>

Balloon::Balloon(const std::vector<sf::Vector2f> &path, BalloonType t) : pathPoints(path), type(t) {
    shape.setRadius(15.f);
    shape.setOrigin({15.f, 15.f});
    updateColor();

    if (!path.empty())
        shape.setPosition(path.front());
}

void Balloon::updateColor() {
    switch (type) {
    case BalloonType::Red:
        shape.setFillColor(sf::Color::Red);
        break;
    case BalloonType::Blue:
        shape.setFillColor(sf::Color::Blue);
        break;
    case BalloonType::Green:
        shape.setFillColor(sf::Color::Green);
        break;
    }
}

void Balloon::update(float dt) {
    if (!alive || pathPoints.empty() || currentTarget >= pathPoints.size())
        return;

    // Frozen balloons update the timer without moving.
    if (frozenTimer > 0.f) {
        frozenTimer -= dt;
        return;
    }

    sf::Vector2f pos = shape.getPosition();
    sf::Vector2f target = pathPoints[currentTarget];
    sf::Vector2f dir = target - pos;
    float len = std::sqrt(dir.x * dir.x + dir.y * dir.y);

    if (len < 1.f) {
        currentTarget++;
        if (currentTarget >= pathPoints.size()) {
            alive = false;
        }
    } else {
        shape.move((dir / len) * speed * dt);
    }
}

void Balloon::draw(sf::RenderWindow &window) const {
    if (alive)
        window.draw(shape);
}

sf::Vector2f Balloon::getPosition() const { return shape.getPosition(); }

BalloonType Balloon::getType() const { return type; }

bool Balloon::isAlive() const { return alive; }

bool Balloon::damage() {
    if (type == BalloonType::Green) {
        type = BalloonType::Blue;
        updateColor();
    } else if (type == BalloonType::Blue) {
        type = BalloonType::Red;
        updateColor();
    } else if (type == BalloonType::Red) {
        alive = false;
    }

    return alive;
}
void Balloon::setPosition(sf::Vector2f pos) { shape.setPosition(pos); }
void Balloon::setCurrentTarget(size_t index) { currentTarget = index; }

void Balloon::freeze(float duration) { frozenTimer = duration; }

bool Balloon::isFrozen() const { return frozenTimer > 0.f; }

std::vector<std::unique_ptr<Balloon>> Balloon::damageAndSplit() {
    std::vector<std::unique_ptr<Balloon>> children;
    const float offset = 10.f;

    if (type == BalloonType::Green || type == BalloonType::Blue) {
        alive = false;

        BalloonType childType = (type == BalloonType::Green) ? BalloonType::Blue : BalloonType::Red;

        for (int i = 0; i < 2; ++i) {
            std::vector<sf::Vector2f> shiftedPath = pathPoints;
            for (auto &pt : shiftedPath)
                pt.y += (i == 0) ? -offset : offset;

            auto child = std::make_unique<Balloon>(shiftedPath, childType);
            child->setPosition(this->getPosition());
            child->setCurrentTarget(this->currentTarget);
            children.push_back(std::move(child));
        }
    } else if (type == BalloonType::Red) {
        alive = false;
    }

    return children;
}
void Balloon::kill() { alive = false; }
bool Balloon::reachedEnd() const { return currentTarget >= pathPoints.size() - 1; }
int Balloon::getRewardValue() const {
    switch (type) {
    case BalloonType::Red:
        return 1;
    case BalloonType::Blue:
        return 2;
    case BalloonType::Green:
        return 4;
    }
    return 0;
}
