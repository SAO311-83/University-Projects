#ifndef HISTORY_MANAGER_H
#define HISTORY_MANAGER_H

#include "Question.h"
#include <unordered_map>

using namespace std;

class HistoryManager {
  public:
    struct Stats {
        int correct = 0;
        int incorrect = 0;
        int blank = 0;
    };

    void recordAnswer(Question *question, int userAnswer);
    int getCorrectCount(Question *question) const;
    int getIncorrectCount(Question *question) const;
    int getBlankCount(Question *question) const;

    Stats getStats(Question *question) const;
    const unordered_map<Question *, Stats> &getAll() const;

  private:
    unordered_map<Question *, Stats> history;
};

#endif
