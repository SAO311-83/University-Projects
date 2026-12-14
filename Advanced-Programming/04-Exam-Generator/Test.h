#ifndef TEST_H
#define TEST_H

#include "HistoryManager.h"
#include <string>
#include <vector>

using namespace std;

class Test {
  public:
    Test() = default;
    Test(const string &name);

    const string &getName() const;
    void addQuestion(Question *question);
    const vector<Question *> &getQuestions() const;
    void storeAnsewr(Question *q, int answer);
    HistoryManager::Stats getstat(Question *q);

  private:
    string name;
    vector<Question *> questions;
    unordered_map<Question *, int> stored;
};

#endif
