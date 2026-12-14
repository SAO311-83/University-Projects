# Executable name
TARGET = arman

# Source files
SRCS = hello.cpp

# Compiler and language standard
CXX = g++
CXXFLAGS = -std=c++17

# SystemC paths
SYSTEMC_INC = -I$(SYSTEMC_HOME)/include
SYSTEMC_LIB = -L$(SYSTEMC_HOME)/lib -lsystemc

# Build rule
$(TARGET): $(SRCS)
	$(CXX) $(CXXFLAGS) $(SYSTEMC_INC) $(SYSTEMC_LIB) $(SRCS) -o $(TARGET)

# Remove the executable
clean:
	rm -f $(TARGET)
