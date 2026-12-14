CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra -fsanitize=address
SRC = main.cpp User.cpp UserManager.cpp CommandProcessor.cpp Event.cpp EventManager.cpp HolidayManager.cpp Date.cpp Task.cpp TaskManager.cpp Template.cpp PeriodicEvent.cpp ReportManager.cpp JoinEvent.cpp
OBJ = $(SRC:.cpp=.o)
TARGET = UTrello

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^

clean:
	rm -f $(OBJ) $(TARGET)
