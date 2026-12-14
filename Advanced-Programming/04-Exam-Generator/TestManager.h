#ifndef TEST_MANAGER_H
#define TEST_MANAGER_H

#include "Test.h"
#include "Template.h"
#include "QuestionBank.h"
#include <unordered_map>
#include <string>

using namespace std;

class TestManager {
  public:
    bool generateTest(const string &testName, const Template &temp, QuestionBank &bank);

    bool testExists(const string &name) const;
    Test *getTest(const string &name);
    unordered_map<string, Test> getAllTests();

  private:
    unordered_map<string, Test> tests;
};

#endif
