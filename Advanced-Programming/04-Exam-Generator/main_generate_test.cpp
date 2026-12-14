#include "QuestionBank.h"
#include "Template.h"
#include "TemplateManager.h"
#include "TestManager.h"
#include <iostream>

int main(int argc, char *argv[]) {
    if (argc != 2) {
        std::cerr << "Usage: ./generate_test <questions_file.csv>\n";
        return 1;
    }

    // Load questions from the CSV file.
    QuestionBank bank;
    bank.loadFromCSV(argv[1]);

    // Define the template.
    Template temp("Saturday mornings");
    temp.addEntry("Math", "easy", 1);
    temp.addEntry("Math", "hard", 1);

    // Generate a test.
    TestManager manager;
    if (!manager.generateTest("my first test", temp, bank)) {
        std::cerr << "Failed to generate test.\n";
        return 1;
    }

    // Display the selected questions.
    Test *test = manager.getTest("my first test");
    if (test) {
        std::cout << "Test: " << test->getName() << "\n";
        const auto &questions = test->getQuestions();
        for (size_t i = 0; i < questions.size(); ++i) {
            const auto *q = questions[i];
            std::cout << i + 1 << ") " << q->getText() << "\n";
            auto opts = q->getOptions();
            for (int j = 0; j < 4; ++j)
                std::cout << "    " << j + 1 << ". " << opts[j] << "\n";
            std::cout << "-----------------------\n";
        }
    }

    return 0;
}
