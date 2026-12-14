#include "CommandProcessor.hpp"
#include <iostream>
#include <string>

using namespace std;

int main(int argc, char *argv[]) {
    CommandProcessor processor;

    processor.loadHolidays(argv[1]);

    string line;

    while (getline(cin, line)) {
        processor.processLine(line);
    }

    return 0;
}
