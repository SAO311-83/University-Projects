#include "Question.h"

using namespace std;

Question::Question(const string &text, const vector<string> &options, int correctAnswer,
                   const string &difficulty, const string &subject)
    : text(text), options(options), correctAnswer(correctAnswer), difficulty(difficulty),
      subject(subject) {}

string Question::getText() const { return text; }

vector<string> Question::getOptions() const { return options; }

int Question::getCorrectAnswer() const { return correctAnswer; }

string Question::getDifficulty() const { return difficulty; }

string Question::getSubject() const { return subject; }

int Question::getPriority() const { return 3 * numIncorrects + numBlanks - 2 * numCorrects; }

void Question::updateStats(bool correct, bool blank) {
    if (blank)
        ++numBlanks;
    else if (correct)
        ++numCorrects;
    else
        ++numIncorrects;
}
