#include "Test.h"
using namespace std;

Test::Test(const string &name) : name(name) {}

const string &Test::getName() const { return name; }

void Test::addQuestion(Question *question) { questions.push_back(question); }

const vector<Question *> &Test::getQuestions() const { return questions; }
void Test::storeAnsewr(Question *q, int answer) {
    int corectAnswer = q->getCorrectAnswer();
    if (answer == corectAnswer)
        stored[q] = 1;
    else if (answer == 0)
        stored[q] = 0;
    else
        stored[q] = -1;
}
HistoryManager::Stats Test::getstat(Question *q) {
    if (stored[q] == 1)
        return {1, 0, 0};
    else if (stored[q] == 0)
        return {0, 0, 1};
    else if (stored[q] == -1)
        return {0, 1, 0};
}
