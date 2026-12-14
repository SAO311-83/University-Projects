#ifndef QUESTION_H
#define QUESTION_H

#include <string>
#include <vector>

using namespace std;

class Question {
  public:
    Question(const string &text, const vector<string> &options, int correctAnswer,
             const string &difficulty, const string &subject);

    string getText() const;
    vector<string> getOptions() const;
    int getCorrectAnswer() const;
    string getDifficulty() const;
    string getSubject() const;

    int getPriority() const;
    void updateStats(bool correct, bool blank);

  private:
    string text;
    vector<string> options;
    int correctAnswer;
    string difficulty;
    string subject;

    int numCorrects = 0;
    int numIncorrects = 0;
    int numBlanks = 0;
};

#endif
