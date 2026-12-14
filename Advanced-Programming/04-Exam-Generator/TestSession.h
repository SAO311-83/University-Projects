#ifndef TEST_SESSION_H
#define TEST_SESSION_H

#include "Test.h"
#include "HistoryManager.h"
#include <vector>

using namespace std;

class TestSession {
  public:
    TestSession(Test &test, HistoryManager &history);
    void run();

  private:
    Test &test;
    vector<int> answers;
    HistoryManager &history;
};

#endif
