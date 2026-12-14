#include "IceBullet.hpp"
#include "Balloon.hpp"

IceBullet::IceBullet(sf::Vector2f pos, Balloon *tgt, float freezeTime)
    : Bullet(pos, tgt), freezeDuration(freezeTime) {}

void IceBullet::applyEffect(std::vector<std::unique_ptr<Balloon>> &balloons) {
    if (target && target->isAlive())
        target->freeze(freezeDuration);
}
std::vector<std::unique_ptr<Balloon>>
IceBullet::applyEffectAndSplit(std::vector<std::unique_ptr<Balloon>> & /*balloons*/) {
    std::vector<std::unique_ptr<Balloon>> result;

    if (target && target->isAlive()) {
        target->freeze(freezeDuration);
    }

    return result;
}
