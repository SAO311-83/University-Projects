#ifndef QUESTION_BANK_H
#define QUESTION_BANK_H

#include "Question.h"
#include <vector>
#include <string>
#include <unordered_map>

using namespace std;

class QuestionBank {
  public:
    void loadFromCSV(const string &filename);
    vector<Question *> getQuestionsByFilter(const string &subject, const string &difficulty);
    const vector<Question> &getAllQuestions() const;

  private:
    vector<Question> questions;
};

#endif
