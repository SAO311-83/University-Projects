#ifndef WAVE_MANAGER_HPP
#define WAVE_MANAGER_HPP

#include <vector>
#include <memory>
#include <SFML/System/Clock.hpp>
#include "Balloon.hpp"
#include "WaveConfigs.hpp"

class WaveManager {
  public:
    WaveManager(const std::vector<sf::Vector2f> &path);

    void update(std::vector<std::unique_ptr<Balloon>> &balloons, float dt);

  private:
    const std::vector<sf::Vector2f> &path;
    std::size_t currentWave;
    int balloonsLeftToSpawn;
    std::string currentBalloonType;

    sf::Clock waveClock;
    sf::Clock spawnClock;

    std::vector<std::pair<std::string, int>> pendingTypes;
    std::pair<int, int> currentGap;

    void startNextWave();
    std::string getNextBalloonType();
    int randBetween(int min, int max);
};

#endif
