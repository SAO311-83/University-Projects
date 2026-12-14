#include "HistoryManager.h"

using namespace std;

void HistoryManager::recordAnswer(Question *question, int userAnswer) {
    auto &stat = history[question];

    if (userAnswer == 0) {
        stat.blank++;
        question->updateStats(false, true);
    } else if (userAnswer == question->getCorrectAnswer()) {
        stat.correct++;
        question->updateStats(true, false);
    } else {
        stat.incorrect++;
        question->updateStats(false, false);
    }
}

int HistoryManager::getCorrectCount(Question *question) const {
    auto it = history.find(question);
    return it != history.end() ? it->second.correct : 0;
}

int HistoryManager::getIncorrectCount(Question *question) const {
    auto it = history.find(question);
    return it != history.end() ? it->second.incorrect : 0;
}

int HistoryManager::getBlankCount(Question *question) const {
    auto it = history.find(question);
    return it != history.end() ? it->second.blank : 0;
}

HistoryManager::Stats HistoryManager::getStats(Question *q) const {
    auto it = history.find(q);
    return it != history.end() ? it->second : Stats{};
}

const unordered_map<Question *, HistoryManager::Stats> &HistoryManager::getAll() const {
    return history;
}
