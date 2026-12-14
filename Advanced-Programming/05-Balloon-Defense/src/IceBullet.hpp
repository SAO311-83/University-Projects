#pragma once
#include "Bullet.hpp"

class IceBullet : public Bullet {
  public:
    IceBullet(sf::Vector2f pos, Balloon *target, float freezeTime);
    void applyEffect(std::vector<std::unique_ptr<Balloon>> &balloons) override;
    std::vector<std::unique_ptr<Balloon>>
    applyEffectAndSplit(std::vector<std::unique_ptr<Balloon>> &balloons) override;

  private:
    float freezeDuration;
};
