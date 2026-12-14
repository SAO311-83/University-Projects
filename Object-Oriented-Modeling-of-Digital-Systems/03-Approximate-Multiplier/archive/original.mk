TARGET = sim
SRCS = SystemMonitor.cpp
CXX = g++
CXXFLAGS = -std=c++17
SYSTEMC_INC = -I$(SYSTEMC_HOME)/include
SYSTEMC_LIB = -L$(SYSTEMC_HOME)/lib -lsystemc

$(TARGET): $(SRCS)
	$(CXX) $(CXXFLAGS) $(SRCS) $(SYSTEMC_INC) $(SYSTEMC_LIB) -o $(TARGET)

clean:
	rm -f $(TARGET)
