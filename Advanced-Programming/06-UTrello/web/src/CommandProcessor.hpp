#ifndef COMMANDPROCESSOR_HPP
#define COMMANDPROCESSOR_HPP

#include <string>
#include <vector>
#include <unordered_map>
#include "UserManager.hpp"
#include "EventManager.hpp"
#include "HolidayManager.hpp"
#include "ReportManager.hpp"
#include "Date.hpp"

using namespace std;

class CommandProcessor {
  public:
    void processLine(const string &line);
    void loadHolidays(const string &path);
    string getLastOutput() const;

  private:
    UserManager userManager;
    // EventManager eventManager;
    HolidayManager holidayManager;
    ReportManager reportManager;
    int joinEventId = 1;
    ostringstream lastOutput;

    void handlePost(vector<string> &tokens);
    void handleSignup(vector<string> &tokens);
    void handleLogin(vector<string> &tokens);
    void handleLogout(vector<string> &tokens);
    void handlePostEvent(vector<string> &tokens);
    void handlePostPeriodicEvent(vector<string> &tokens);
    void handlePostTask(vector<string> &tokens);
    void handlePutTask(vector<string> &tokens);
    void handlePut(vector<string> &tokens);
    void handleDelete(vector<string> &tokens);
    void handleDeleteTask(vector<string> &tokens);
    void handleGet(vector<string> &tokens);
    void handleReport(vector<string> &tokens);
    bool hasToken(const vector<string> &tokens, const string &key);
    void handleJoinEvent(vector<string> &tokens);
    void handleJoinEventReport(vector<string> &tokens);
    void handleAcceptJoinEvent(vector<string> &tokens);
    void handleRejectJoinEvent(vector<string> &tokens);
    vector<string> tokenize(const string &line);
    unordered_map<string, string> extractParams(const vector<string> &tokens, int startIndex);
    vector<string> extractCommaSeparatedValues(const vector<string> &tokens, const string &key);
};

#endif
