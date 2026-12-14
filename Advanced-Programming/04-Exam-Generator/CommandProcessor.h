#ifndef COMMAND_PROCESSOR_H
#define COMMAND_PROCESSOR_H

#include "QuestionBank.h"
#include "TemplateManager.h"
#include "TestManager.h"
#include "HistoryManager.h"

using namespace std;

class CommandProcessor {
  public:
    void loadQuestions(const string &filename);
    void processCommand(const string &commandLine);

  private:
    QuestionBank questionBank;
    TemplateManager templateManager;
    TestManager testManager;
    HistoryManager history;

    void handleCreateTemplate(stringstream &ss);
    void handleGenerateTest(stringstream &ss);
    void handleAttend(stringstream &ss);
    void handleReport(stringstream &ss);
    void handleAutoGenerate(stringstream &ss);
};

#endif
