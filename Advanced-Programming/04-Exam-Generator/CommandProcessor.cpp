#include "CommandProcessor.h"
#include "TestSession.h"
#include <iostream>
#include <sstream>
#include <map>
#include <iomanip>
#include <algorithm>
#include <set>

using namespace std;
void CommandProcessor::loadQuestions(const string &filename) { questionBank.loadFromCSV(filename); }

void CommandProcessor::processCommand(const string &line) {
    stringstream ss(line);
    string command;
    ss >> command;

    if (command == "create_template")
        handleCreateTemplate(ss);
    else if (command == "generate_test")
        handleGenerateTest(ss);
    else if (command == "attend")
        handleAttend(ss);
    else if (command == "report")
        handleReport(ss);
    else if (command == "auto_generate")
        handleAutoGenerate(ss);
    else
        cout << "Unknown command: " << command << "\n";
}

void CommandProcessor::handleCreateTemplate(stringstream &ss) {
    string templateName;
    ss >> ws;
    getline(ss, templateName, '\'');
    getline(ss, templateName, '\'');

    vector<TemplateEntry> entries;
    string item;
    while (ss >> item) {
        stringstream itemSS(item);
        string subject, difficulty, countStr;
        getline(itemSS, subject, ':');
        getline(itemSS, difficulty, ':');
        getline(itemSS, countStr);
        entries.push_back({subject, difficulty, stoi(countStr)});
    }

    if (templateManager.createTemplate(templateName, entries)) {
        cout << "Template '" << templateName << "' was created successfully.\n";
    } else {
        cout << "Duplicate name: '" << templateName << "'\n";
    }
}

void CommandProcessor::handleGenerateTest(stringstream &ss) {
    string testName, templateName;
    ss >> ws;
    getline(ss, testName, '\'');
    getline(ss, testName, '\'');
    ss >> ws;
    getline(ss, templateName, '\'');
    getline(ss, templateName, '\'');

    auto *templ = templateManager.getTemplate(templateName);
    if (!templ) {
        cout << "Template '" << templateName << "' not found.\n";
        return;
    }

    if (testManager.generateTest(testName, *templ, questionBank)) {
        cout << "Test '" << testName << "' was generated successfully.\n";
    } else {
        cout << "Duplicate name or not enough questions.\n";
    }
}

void CommandProcessor::handleAttend(stringstream &ss) {
    string testName;
    getline(ss, testName, '\'');
    getline(ss, testName, '\'');

    auto *test = testManager.getTest(testName);
    if (!test) {
        cout << "Test '" << testName << "' not found.\n";
        return;
    }

    TestSession session(*test, history);
    session.run();
}

void CommandProcessor::handleReport(stringstream &ss) {
    string subcommand;
    ss >> subcommand;

    cout << fixed << setprecision(3);

    if (subcommand == "all") {
        map<string, HistoryManager::Stats> subjectStats;
        int totalCorrect = 0, totalIncorrect = 0, totalBlank = 0;

        for (const auto &[q, s] : history.getAll()) {
            subjectStats[q->getSubject()].correct += s.correct;
            subjectStats[q->getSubject()].incorrect += s.incorrect;
            subjectStats[q->getSubject()].blank += s.blank;

            totalCorrect += s.correct;
            totalIncorrect += s.incorrect;
            totalBlank += s.blank;
        }

        cout << "Total report:\n\n";
        for (const auto &[subject, s] : subjectStats) {
            int total = s.correct + s.incorrect + s.blank;

            double score = 0.0;
            if (total)
                score = 100.0 * s.correct / total;
            cout << subject << ": " << s.correct << " corrects, " << s.incorrect
                 << " incorrects and " << s.blank << " blanks. Score: " << score << "%.\n";
        }

        int totalAll = totalCorrect + totalIncorrect + totalBlank;
        double totalScore = 0.0;
        if (totalAll)
            totalScore = 100.0 * totalCorrect / totalAll;
        cout << "\nTotal results: " << totalCorrect << " corrects, " << totalIncorrect
             << " incorrects and " << totalBlank << " blanks.\n";
        cout << "Total score: " << totalScore << "%.\n";
    }

    else if (subcommand == "test") {
        string testName;
        getline(ss, testName, '\'');
        getline(ss, testName, '\'');

        Test *test = testManager.getTest(testName);
        if (!test) {
            cout << "Test not found.\n";
            return;
        }

        map<string, HistoryManager::Stats> subjectStats;
        int totalCorrect = 0, totalIncorrect = 0, totalBlank = 0;

        for (auto *q : test->getQuestions()) {
            HistoryManager::Stats s = test->getstat(q);
            subjectStats[q->getSubject()].correct += s.correct;
            subjectStats[q->getSubject()].incorrect += s.incorrect;
            subjectStats[q->getSubject()].blank += s.blank;

            totalCorrect += s.correct;
            totalIncorrect += s.incorrect;
            totalBlank += s.blank;
        }

        cout << "Results for " << testName << ":\n\n";
        for (const auto &[subject, s] : subjectStats) {
            int total = s.correct + s.incorrect + s.blank;
            double score = total ? 100.0 * s.correct / total : 0.0;
            cout << subject << ": " << s.correct << " corrects, " << s.incorrect
                 << " incorrects and " << s.blank << " blanks. Score: " << score << "%.\n";
        }

        int total = totalCorrect + totalIncorrect + totalBlank;
        double score = total ? 100.0 * totalCorrect / total : 0.0;

        cout << "\nTotal results: " << totalCorrect << " corrects, " << totalIncorrect
             << " incorrects and " << totalBlank << " blanks.\n";
        cout << "Total score: " << score << "%.\n";
    } else if (subcommand == "tests") {
        for (auto t : testManager.getAllTests()) {
            string testName = t.first;
            Test test = t.second;
            int totalCorrect = 0, totalIncorrect = 0, totalBlank = 0;
            for (auto *q : test.getQuestions()) {
                HistoryManager::Stats s = test.getstat(q);
                totalCorrect += s.correct;
                totalIncorrect += s.incorrect;
                totalBlank += s.blank;
            }
            int total = totalCorrect + totalIncorrect + totalBlank;
            double score = total ? 100.0 * totalCorrect / total : 0.0;
            cout << "Results per attended tests:\n\n";
            cout << testName << ": " << totalCorrect << " corrects, " << totalIncorrect
                 << " incorrects and " << totalBlank << " blanks.\n";
            cout << "Total score: " << score << "%.\n";
        }
    }

    else if (subcommand == "subject") {
        string subject;
        getline(ss, subject, '\'');
        getline(ss, subject, '\'');

        map<string, HistoryManager::Stats> difficultyStats;
        int totalCorrect = 0, totalIncorrect = 0, totalBlank = 0;

        for (const auto &[q, s] : history.getAll()) {
            if (q->getSubject() == subject) {
                difficultyStats[q->getDifficulty()].correct += s.correct;
                difficultyStats[q->getDifficulty()].incorrect += s.incorrect;
                difficultyStats[q->getDifficulty()].blank += s.blank;

                totalCorrect += s.correct;
                totalIncorrect += s.incorrect;
                totalBlank += s.blank;
            }
        }

        cout << "Results for " << subject << ":\n\n";
        cout << "Easy: " << difficultyStats["easy"].correct << " corrects, "
             << difficultyStats["easy"].incorrect << " incorrects and "
             << difficultyStats["easy"].blank << " blanks.\n";

        cout << "Medium: " << difficultyStats["medium"].correct << " corrects, "
             << difficultyStats["medium"].incorrect << " incorrects and "
             << difficultyStats["medium"].blank << " blanks.\n";

        cout << "Hard: " << difficultyStats["hard"].correct << " corrects, "
             << difficultyStats["hard"].incorrect << " incorrects and "
             << difficultyStats["hard"].blank << " blanks.\n";

        int total = totalCorrect + totalIncorrect + totalBlank;
        double score = total ? 100.0 * totalCorrect / total : 0.0;

        cout << "\nTotal score: " << score << "%.\n";
    }

    else {
        cout << "Unknown report type.\n";
    }
}

void CommandProcessor::handleAutoGenerate(stringstream &ss) {
    string testName;
    getline(ss, testName, '\'');
    getline(ss, testName, '\'');

    map<string, pair<int, int>> subjectStats;
    for (const auto &[q, s] : history.getAll()) {
        auto &[correct, total] = subjectStats[q->getSubject()];
        correct += s.correct;
        total += s.correct + s.incorrect + s.blank;
    }

    set<string> allSubjects;
    for (const auto &q : questionBank.getAllQuestions()) {
        allSubjects.insert(q.getSubject());
    }

    vector<pair<string, double>> rankedSubjects;
    for (const auto &sub : allSubjects) {
        auto it = subjectStats.find(sub);
        if (it != subjectStats.end()) {
            const auto &[correct, total] = it->second;
            double score = total > 0 ? (double)correct / total : 0.0;
            rankedSubjects.emplace_back(sub, score);
        } else {
            rankedSubjects.emplace_back(sub, 0.0);
        }
    }

    sort(rankedSubjects.begin(), rankedSubjects.end(), [](auto &a, auto &b) {
        if (a.second != b.second)
            return a.second < b.second;
        return a.first < b.first;
    });

    if (rankedSubjects.size() < 2) {
        cout << "Not enough subjects to generate test.\n";
        return;
    }

    string subject1 = rankedSubjects[0].first;
    string subject2 = rankedSubjects[1].first;

    Template temp("auto_template");

    temp.addEntry(subject1, "easy", 3);
    temp.addEntry(subject1, "medium", 2);
    temp.addEntry(subject1, "hard", 1);

    temp.addEntry(subject2, "easy", 2);
    temp.addEntry(subject2, "medium", 1);
    temp.addEntry(subject2, "hard", 1);

    if (testManager.generateTest(testName, temp, questionBank)) {
        cout << "Test '" << testName << "' was generated successfully.\n";
    } else {
        cout << "Failed to generate test: not enough questions for subjects.\n";
    }
}
