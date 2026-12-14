#include "TestManager.h"
#include <algorithm>
#include <iostream>

using namespace std;

bool TestManager::testExists(const string &name) const { return tests.find(name) != tests.end(); }

Test *TestManager::getTest(const string &name) {
    auto it = tests.find(name);
    if (it != tests.end())
        return &(it->second);
    return nullptr;
}

unordered_map<string, Test> TestManager::getAllTests() { return tests; }

bool TestManager::generateTest(const string &testName, const Template &temp, QuestionBank &bank) {
    if (testExists(testName))
        return false;

    Test newTest(testName);

    for (const auto &entry : temp.getEntries()) {
        auto filteredQuestions = bank.getQuestionsByFilter(entry.subject, entry.difficulty);
        sort(filteredQuestions.begin(), filteredQuestions.end(), [](Question *a, Question *b) {
            int pa = a->getPriority();
            int pb = b->getPriority();

            if (pa != pb)
                return pa > pb;
            return a->getText() < b->getText();
        });

        int count = entry.count;
        if ((int)filteredQuestions.size() < count) {
            cerr << "Not enough questions for: " << entry.subject << ":" << entry.difficulty
                 << "\n";
            return false;
        }

        for (int i = 0; i < count; ++i)
            newTest.addQuestion(filteredQuestions[i]);
    }

    tests[testName] = newTest;
    return true;
}
