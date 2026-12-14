#include "QuestionBank.h"
#include <fstream>
#include <sstream>
#include <iostream>

using namespace std;

void QuestionBank::loadFromCSV(const string &filename) {
    ifstream file(filename);
    if (!file.is_open()) {
        cerr << "Could not open file: " << filename << '\n';
        return;
    }

    string line;
    getline(file, line); // Skip header

    while (getline(file, line)) {
        stringstream ss(line);
        string item;

        string text;
        vector<string> options(4);
        int correctAnswer;
        string difficulty;
        string subject;

        // Parse fields
        getline(ss, text, ',');
        for (int i = 0; i < 4; ++i)
            getline(ss, options[i], ',');
        getline(ss, item, ',');
        correctAnswer = stoi(item);
        getline(ss, difficulty, ',');
        getline(ss, subject, ',');

        Question q(text, options, correctAnswer, difficulty, subject);
        questions.push_back(q);
    }
}
vector<Question *> QuestionBank::getQuestionsByFilter(const string &subject,
                                                      const string &difficulty) {
    vector<Question *> result;
    for (auto &q : questions) {
        if (q.getSubject() == subject && q.getDifficulty() == difficulty) {
            result.push_back(&q);
        }
    }
    return result;
}
const vector<Question> &QuestionBank::getAllQuestions() const { return questions; }
