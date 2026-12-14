#include "CommandProcessor.h"
#include <iostream>

using namespace std;

int main(int argc, char *argv[]) {
    if (argc != 2) {
        cerr << "Usage: ./interactive <questions.csv>\n";
        return 1;
    }

    CommandProcessor processor;
    processor.loadQuestions(argv[1]);

    string line;
    while (getline(cin, line)) {
        if (line == "exit")
            break;
        processor.processCommand(line);
    }

    return 0;
}
