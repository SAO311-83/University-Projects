#include "QuestionBank.h"
#include "Template.h"
#include "TestManager.h"
#include "TestSession.h"
#include <iostream>

int main(int argc, char *argv[]) {
    if (argc != 2) {
        std::cerr << "Usage: ./attend_test <questions.csv>\n";
        return 1;
    }

    QuestionBank bank;
    bank.loadFromCSV(argv[1]);

    Template temp("Saturday mornings");
    temp.addEntry("Math", "easy", 1);
    temp.addEntry("Math", "hard", 1);

    TestManager manager;
    if (!manager.generateTest("my test", temp, bank)) {
        std::cerr << "Failed to generate test.\n";
        return 1;
    }

    Test *test = manager.getTest("my test");
    if (!test) {
        std::cerr << "Test not found.\n";
        return 1;
    }

    TestSession session(*test);
    session.run();

    return 0;
}
