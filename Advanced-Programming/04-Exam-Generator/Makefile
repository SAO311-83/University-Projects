CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra

SRCS = main.cpp \
       Question.cpp QuestionBank.cpp \
       Template.cpp TemplateManager.cpp \
       Test.cpp TestManager.cpp \
       TestSession.cpp HistoryManager.cpp \
       CommandProcessor.cpp

OBJS = $(SRCS:.cpp=.o)
TARGET = interactive

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $<

clean:
	rm -f $(OBJS) $(TARGET)
