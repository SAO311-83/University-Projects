#pragma once
#include "Bullet.hpp"

class BombBullet : public Bullet {
  public:
    BombBullet(sf::Vector2f pos, Balloon *target, float radius = 80.f);

    void applyEffect(std::vector<std::unique_ptr<Balloon>> &balloons) override;
    std::vector<std::unique_ptr<Balloon>>
    applyEffectAndSplit(std::vector<std::unique_ptr<Balloon>> &balloons) override;

  private:
    float explosionRadius;
};
