#include "TestSession.h"
#include <iostream>

using namespace std;

TestSession::TestSession(Test &test, HistoryManager &history) : test(test), history(history) {
    answers.resize(test.getQuestions().size(), 0);
}

void TestSession::run() {
    cout << test.getName() << ":\n\n";
    int index = 0;
    auto questionsGot = test.getQuestions();

    sort(questionsGot.begin(), questionsGot.end(), [](Question *a, Question *b) {
        string suba = a->getSubject();
        string subb = b->getSubject();
        if (suba == subb)
            return a->getText() < b->getText();
        return suba < subb;
    });

    while (index < (int)questionsGot.size()) {
        const Question *q = questionsGot[index];

        cout << index + 1 << ") " << q->getText() << "\n";
        auto opts = q->getOptions();
        for (int i = 0; i < 4; ++i) {
            cout << "    " << i + 1 << ". " << opts[i];
            if (answers[index] == i + 1)
                cout << " <-";
            cout << "\n";
        }

        cout << "Your answer: ";
        string input;
        getline(cin, input);
        cout << endl;
        if (input == "previous") {
            if (index > 0)
                index--;
            else
                cout << "You're at the first question.\n";
            continue;
        }

        if (input.empty()) {
            answers[index] = 0;
        } else if (input >= "1" && input <= "4") {
            answers[index] = stoi(input);
        } else {
            cout << "Invalid input. Try again.\n";
            continue;
        }

        index++;
    }

    cout << "Finished " << test.getName() << ".\n";

    for (size_t i = 0; i < answers.size(); ++i) {
        Question *q = questionsGot[i];
        test.storeAnsewr(q, answers[i]);
        history.recordAnswer(q, answers[i]);
    }
}
