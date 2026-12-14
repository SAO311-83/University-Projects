CXX = g++
CXXFLAGS = -std=c++20 -Wall -I/opt/homebrew/include
LDFLAGS = -L/opt/homebrew/lib -lsfml-graphics -lsfml-window -lsfml-system

VPATH = src
SRC = main.cpp Map.cpp Balloon.cpp WaveManager.cpp Tower.cpp Bullet.cpp IceBullet.cpp BombBullet.cpp
OBJ = $(SRC:.cpp=.o)
TARGET = TD

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(OBJ) -o $(TARGET) $(LDFLAGS)

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJ) $(TARGET)
