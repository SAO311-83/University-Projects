#include "Map.hpp"
#include <fstream>
#include <queue>
#include <set>
#include <cmath>
#include <SFML/System/Vector2.hpp>

std::vector<sf::Vector2f> Map::getPathPoints(float tileSize) const {
    std::vector<sf::Vector2f> path;

    int h = getHeight(), w = getWidth();
    std::pair<int, int> pos = {-1, -1};

    // Find the starting tile.
    for (int y = 0; y < h; ++y) {
        for (int x = 0; x < w; ++x) {
            if (grid[y][x] == CellType::Start) {
                pos = {y, x};
                break;
            }
        }
        if (pos.first != -1)
            break;
    }

    if (pos.first == -1)
        return path;

    // Determine the initial direction.
    std::pair<int, int> dir = {0, 0};
    const std::vector<std::pair<int, int>> directions = {
        {0, 1}, {1, 0}, {0, -1}, {-1, 0} // Right, down, left, up
    };

    for (auto [dy, dx] : directions) {
        int ny = pos.first + dy;
        int nx = pos.second + dx;
        if (ny < 0 || ny >= h || nx < 0 || nx >= w)
            continue;
        if (grid[ny][nx] == CellType::Path || grid[ny][nx] == CellType::End) {
            dir = {dy, dx};
            break;
        }
    }

    while (true) {

        path.emplace_back((pos.second + 0.5f) * tileSize, (pos.first + 0.5f) * tileSize);

        if (grid[pos.first][pos.second] == CellType::End)
            break;

        int ny = pos.first + dir.first;
        int nx = pos.second + dir.second;

        // Continue straight while the path allows it.
        if (ny >= 0 && ny < h && nx >= 0 && nx < w &&
            (grid[ny][nx] == CellType::Path || grid[ny][nx] == CellType::End)) {
            pos = {ny, nx};
            continue;
        }

        // Try the two perpendicular directions at a turn.
        bool turned = false;
        const std::vector<std::pair<int, int>> perpendiculars = {{-dir.second, dir.first},
                                                                 {dir.second, -dir.first}};

        for (auto [dy, dx] : perpendiculars) {
            int ny2 = pos.first + dy;
            int nx2 = pos.second + dx;
            if (ny2 >= 0 && ny2 < h && nx2 >= 0 && nx2 < w &&
                (grid[ny2][nx2] == CellType::Path || grid[ny2][nx2] == CellType::End)) {
                pos = {ny2, nx2};
                dir = {dy, dx};
                turned = true;
                break;
            }
        }

        if (!turned)
            break; // Stop at a broken path.
    }

    return path;
}

bool Map::loadFromFile(const std::string &filename) {
    std::ifstream file(filename);
    if (!file.is_open())
        return false;

    std::string line;
    grid.clear();
    while (std::getline(file, line)) {
        std::vector<CellType> row;
        for (char c : line) {
            switch (c) {
            case 'S':
                row.push_back(CellType::Start);
                break;
            case 'F':
                row.push_back(CellType::End);
                break;
            case 'O':
                row.push_back(CellType::Path);
                break;
            case '-':
                row.push_back(CellType::TowerPlace);
                break;
            default:
                row.push_back(CellType::Empty);
                break;
            }
        }
        grid.push_back(row);
    }
    return true;
}

CellType Map::getCell(int row, int col) const { return grid[row][col]; }

int Map::getWidth() const { return grid.empty() ? 0 : grid[0].size(); }

int Map::getHeight() const { return grid.size(); }
