#pragma once
#include <vector>
#include <map>
#include <string>

struct WaveConfig {
    std::map<std::string, int> enemiesCount; // e.g. {"Red": 5, "Green": 2}
    std::pair<int, int> enemyLaunchGapMs;    // e.g. {500, 800}
};

inline const std::vector<WaveConfig> ATTACKING_PLAN = {
    {{{"Red", 5}}, {500, 800}},
    {{{"Blue", 5}, {"Red", 3}}, {400, 700}},
    {{{"Green", 4}, {"Blue", 3}, {"Red", 2}}, {300, 600}},
    {{{"Green", 6}, {"Blue", 4}}, {250, 500}},
    {{{"Green", 8}, {"Blue", 6}, {"Red", 5}}, {200, 400}}};
inline const int WAVE_LAUNCH_GAP_SECS = 5; // seconds
