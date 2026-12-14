CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra -fsanitize=address

SRC_DIR = src
SRC = $(wildcard $(SRC_DIR)/*.cpp)

SERVER_DIR = server
SERVER_SRC = $(wildcard $(SERVER_DIR)/*.cpp)

UTILS_DIR = utils
UTILS_SRC = $(wildcard $(UTILS_DIR)/*.cpp)

ALL_SRC = $(SRC) $(SERVER_SRC) $(UTILS_SRC)
OBJ = $(ALL_SRC:.cpp=.o)

TARGET = UTrello

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^

clean:
	rm -f $(OBJ) $(TARGET)
