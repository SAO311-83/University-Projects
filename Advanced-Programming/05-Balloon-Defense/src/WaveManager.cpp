#include "WaveManager.hpp"
#include "WaveConfigs.hpp"
#include "Balloon.hpp"
#include <cstdlib>
#include <ctime>

WaveManager::WaveManager(const std::vector<sf::Vector2f> &path)
    : path(path), currentWave(0), balloonsLeftToSpawn(0) {
    std::srand(static_cast<unsigned int>(std::time(nullptr)));
    waveClock.restart();
    spawnClock.restart();
}

int WaveManager::randBetween(int min, int max) { return min + std::rand() % (max - min + 1); }

void WaveManager::startNextWave() {
    if (currentWave >= ATTACKING_PLAN.size())
        return;

    const auto &wave = ATTACKING_PLAN[currentWave];
    pendingTypes.clear();
    for (const auto &[type, count] : wave.enemiesCount) {
        pendingTypes.emplace_back(type, count);
    }

    currentGap = wave.enemyLaunchGapMs;
    spawnClock.restart();
    waveClock.restart();
}

std::string WaveManager::getNextBalloonType() {
    while (!pendingTypes.empty()) {
        auto &[type, count] = pendingTypes.back();
        if (count > 0) {
            --count;
            return type;
        } else {
            pendingTypes.pop_back();
        }
    }
    return "";
}

void WaveManager::update(std::vector<std::unique_ptr<Balloon>> &balloons, float dt) {
    if (currentWave >= ATTACKING_PLAN.size())
        return;

    // Wait for the field and spawn queue to clear before starting the next wave.
    if (pendingTypes.empty() && balloons.empty()) {
        if (waveClock.getElapsedTime().asSeconds() >= WAVE_LAUNCH_GAP_SECS) {
            ++currentWave;
            startNextWave();
        }
    }

    // Check the spawn timer for the current wave.
    if (!pendingTypes.empty() && spawnClock.getElapsedTime().asMilliseconds() >=
                                     randBetween(currentGap.first, currentGap.second)) {

        std::string type = getNextBalloonType();
        if (!type.empty()) {
            BalloonType bt;

            if (type == "Red")
                bt = BalloonType::Red;
            else if (type == "Blue")
                bt = BalloonType::Blue;
            else if (type == "Green")
                bt = BalloonType::Green;

            else
                return;

            balloons.emplace_back(std::make_unique<Balloon>(path, bt));
            spawnClock.restart();
        }
    }
}
