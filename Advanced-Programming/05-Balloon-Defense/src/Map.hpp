#pragma once
#include <vector>
#include <string>
#include <SFML/System/Vector2.hpp>

enum class CellType { Start, End, Path, TowerPlace, Empty };

class Map {
  public:
    bool loadFromFile(const std::string &filename);
    CellType getCell(int row, int col) const;
    int getWidth() const;
    int getHeight() const;
    std::vector<sf::Vector2f> getPathPoints(float tileSize) const;

  private:
    std::vector<std::vector<CellType>> grid;
};
