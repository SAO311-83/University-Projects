#include "CommandProcessor.hpp"
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <algorithm>
#include <unordered_set>

using namespace std;

void CommandProcessor::processLine(const string &line) {

    vector<string> tokens = tokenize(line);

    string method = tokens[0];
    if (method == "POST")
        handlePost(tokens);
    else if (method == "DELETE")
        handleDelete(tokens);
    else if (method == "PUT")
        handlePut(tokens);
    else if (method == "GET")
        handleGet(tokens);
    else
        throw invalid_argument("Bad Request");
}

vector<string> CommandProcessor::tokenize(const string &line) {
    vector<string> tokens;
    istringstream ss(line);
    string token;

    while (ss >> token) {
        if (token.front() == '"') {
            string value = token;
            string value2;
            if (token.back() != '"' || value.size() == 1) {
                getline(ss, value2, '"');
                value += value2 + '"';
            }
            tokens.push_back(value);
        } else {
            tokens.push_back(token);
        }
    }

    return tokens;
}

void CommandProcessor::handlePost(vector<string> &tokens) {

    if (tokens.size() < 3 || tokens[2] != "?")
        throw invalid_argument("Bad Request");

    string command = tokens[1];
    if (command == "signup")
        handleSignup(tokens);
    else if (command == "login")
        handleLogin(tokens);
    else if (command == "logout")
        handleLogout(tokens);
    else if (command == "event")
        handlePostEvent(tokens);
    else if (command == "periodic_event")
        handlePostPeriodicEvent(tokens);
    else if (command == "task")
        handlePostTask(tokens);
    else if (command == "join_event")
        handleJoinEvent(tokens);
    else if (command == "confirm_join_event")
        handleAcceptJoinEvent(tokens);
    else if (command == "reject_join_event")
        handleRejectJoinEvent(tokens);
    else
        throw invalid_argument("Not Found");
}

void CommandProcessor::handleDelete(vector<string> &tokens) {
    if (tokens.size() < 3 || tokens[2] != "?")
        throw invalid_argument("Bad Request");

    string command = tokens[1];

    if (command == "task")
        handleDeleteTask(tokens);
    else
        throw invalid_argument("Not Found");
}

void CommandProcessor::handlePut(vector<string> &tokens) {
    if (tokens.size() < 3 || tokens[2] != "?")
        throw invalid_argument("Bad Request");

    string command = tokens[1];
    if (command == "task")
        handlePutTask(tokens);
    else
        throw invalid_argument("Not Found");
}

void CommandProcessor::handleGet(vector<string> &tokens) {
    if (tokens.size() < 3 || tokens[2] != "?")
        throw invalid_argument("Bad Request");
    string command = tokens[1];
    if (command == "report")
        handleReport(tokens);
    else if (command == "join_event")
        handleJoinEventReport(tokens);
    else
        throw invalid_argument("Not Found");
}

void CommandProcessor::handleSignup(vector<string> &tokens) {
    if (userManager.getCurrentUser() != nullptr)
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);
    if (!params.count("username") || !params.count("password"))
        throw invalid_argument("Bad Request");

    string username = params["username"];
    string password = params["password"];

    if (username.front() != '"' || username.back() != '"' || password.front() != '"' ||
        password.back() != '"')
        throw invalid_argument("Bad Request");

    username = username.substr(1, username.size() - 2);
    password = password.substr(1, password.size() - 2);

    userManager.signup(username, password);
    cout << "OK" << endl;
}

void CommandProcessor::handleLogin(vector<string> &tokens) {
    if (userManager.getCurrentUser() != nullptr)
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);
    if (!params.count("username") || !params.count("password"))
        throw invalid_argument("Bad Request");

    string username = params["username"];
    string password = params["password"];

    if (username.front() != '"' || username.back() != '"' || password.front() != '"' ||
        password.back() != '"')
        throw invalid_argument("Bad Request");

    username = username.substr(1, username.size() - 2);
    password = password.substr(1, password.size() - 2);

    userManager.login(username, password);
    cout << "OK" << endl;
}

void CommandProcessor::handleLogout(vector<string> &tokens) {
    userManager.logout();
    cout << "OK" << endl;
}

void CommandProcessor::loadHolidays(const string &path) { holidayManager.loadFromCSV(path); }

void CommandProcessor::handlePostEvent(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);

    if (!params.count("date") || !params.count("start_time") || !params.count("duration") ||
        !params.count("title"))
        throw invalid_argument("Bad Request");
    Date date = Date::fromString(params["date"], '/');
    int startHour = stoi(params["start_time"]);
    int duration = stoi(params["duration"]);
    string title = params["title"];

    if (title.front() != '"' || title.back() != '"')
        throw invalid_argument("Bad Request");
    title = title.substr(1, title.size() - 2);

    string description = "";
    if (params.count("description")) {
        description = params["description"];
        if (description.front() != '"' || description.back() != '"')
            throw invalid_argument("Bad Request");
        description = description.substr(1, description.size() - 2);
    }

    if (holidayManager.isHoliday(date))
        throw runtime_error("Holiday Found");

    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->eventManager->addNormalEvent(date, startHour, duration, title, description);
    cout << "OK" << endl;
}

void CommandProcessor::handlePostPeriodicEvent(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");

    auto params = extractParams(tokens, 3);
    auto weekdays = extractCommaSeparatedValues(tokens, "week_days");

    if (!params.count("start_date") || !params.count("end_date") || !params.count("start_time") ||
        !params.count("duration") || !params.count("type") || !params.count("title"))
        throw invalid_argument("Bad Request");

    shared_ptr<User> currentUser = userManager.getCurrentUser();

    Date startDate = Date::fromString(params["start_date"], '/');
    Date endDate = Date::fromString(params["end_date"], '/');
    int startHour = stoi(params["start_time"]);
    int duration = stoi(params["duration"]);
    string type = params["type"];
    string title = params["title"];

    if (title.front() != '"' || title.back() != '"')
        throw invalid_argument("Bad Request");
    title = title.substr(1, title.size() - 2);

    string description = "";
    if (params.count("description")) {
        description = params["description"];
        if (description.front() != '"' || description.back() != '"')
            throw invalid_argument("Bad Request");
        description = description.substr(1, description.size() - 2);
    }

    vector<Date> dates;
    bool holidayFound = false;

    if (type == "Daily") {
        for (Date d = startDate; d <= endDate; d = d.addDays(1)) {

            if (holidayManager.isHoliday(d)) {
                holidayFound = true;
                continue;
            }
            currentUser->eventManager->testAddEvent(d, startHour, duration);
            dates.push_back(d);
        }
    }

    else if (type == "Weekly") {
        if (weekdays.empty())
            throw invalid_argument("Bad Request");

        unordered_set<string> validDays = {"Friday",  "Saturday",  "Sunday",  "Monday",
                                           "Tuesday", "Wednesday", "Thursday"};
        for (auto &day : weekdays)
            if (!validDays.count(day))
                throw invalid_argument("Bad Request");

        for (Date d = startDate; d <= endDate; d = d.addDays(1)) {

            if (!count(weekdays.begin(), weekdays.end(), d.getWeekday()))
                continue;
            if (holidayManager.isHoliday(d)) {
                holidayFound = true;
                continue;
            }
            currentUser->eventManager->testAddEvent(d, startHour, duration);
            dates.push_back(d);
        }
    } else if (type == "Monthly") {
        if (!params.count("day"))
            throw invalid_argument("Bad Request");
        int day = stoi(params["day"]);
        if (day < 1 || day > 30)
            throw invalid_argument("Bad Request");

        int startMonth = (startDate.year - 1400) * 12 + (startDate.month - 1);
        int endMonth = (endDate.year - 1400) * 12 + (endDate.month - 1);

        for (int i = startMonth; i <= endMonth; ++i) {
            int y = 1400 + (i / 12);
            int m = 1 + (i % 12);
            Date d(y, m, day);
            if (d < startDate || d > endDate)
                continue;
            if (holidayManager.isHoliday(d)) {
                holidayFound = true;
                continue;
            }
            currentUser->eventManager->testAddEvent(d, startHour, duration);
            dates.push_back(d);
        }
    } else {
        throw invalid_argument("Bad Request");
    }

    currentUser->eventManager->addPeriodicEvent(dates, startHour, duration, title, description,
                                                type);

    cout << (holidayFound ? "Holiday Found" : "OK") << endl;
}

void CommandProcessor::handlePostTask(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");

    auto params = extractParams(tokens, 3);

    if (!params.count("date") || !params.count("time") || !params.count("title"))
        throw invalid_argument("Bad Request");

    Date date = Date::fromString(params["date"], '/');
    int hour = stoi(params["time"]);
    string title = params["title"];

    if (title.front() != '"' || title.back() != '"')
        throw invalid_argument("Bad Request");
    title = title.substr(1, title.size() - 2);

    string description = "";
    if (params.count("description")) {
        description = params["description"];
        if (description.front() != '"' || description.back() != '"')
            throw invalid_argument("Bad Request");
        description = description.substr(1, description.size() - 2);
    }

    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->taskManager->addTask(date, hour, title, description);

    cout << "OK" << endl;
}

void CommandProcessor::handleDeleteTask(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");

    auto params = extractParams(tokens, 3);
    if (!params.count("task_id"))
        throw invalid_argument("Bad Request");

    int id = stoi(params["task_id"]);

    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->taskManager->deleteTask(id);

    cout << "OK" << endl;
}

void CommandProcessor::handlePutTask(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");

    auto params = extractParams(tokens, 3);
    if (!params.count("task_id"))
        throw invalid_argument("Bad Request");

    int taskId = stoi(params["task_id"]);

    optional<Date> newDate;
    optional<int> newHour;
    optional<string> newTitle;
    optional<string> newDescription;

    if (params.count("date"))
        newDate = Date::fromString(params["date"], '/');

    if (params.count("time"))
        newHour = stoi(params["time"]);

    if (params.count("title")) {
        string title = params["title"];
        if (title.front() != '"' || title.back() != '"')
            throw invalid_argument("Bad Request");
        newTitle = title.substr(1, title.size() - 2);
    }

    if (params.count("description")) {
        string desc = params["description"];
        if (desc.front() != '"' || desc.back() != '"')
            throw invalid_argument("Bad Request");
        newDescription = desc.substr(1, desc.size() - 2);
    }

    if (!newDate && !newHour && !newTitle && !newDescription)
        throw invalid_argument("Bad Request");

    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->taskManager->updateTask(taskId, newDate, newHour, newTitle, newDescription);

    cout << "OK" << endl;
}

void CommandProcessor::handleJoinEvent(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);
    if (!params.count("date") || !params.count("start_time") || !params.count("end_time") ||
        !params.count("title") || !params.count("guests"))
        throw invalid_argument("Bad Request");

    Date date = Date::fromString(params["date"], '/');
    string guests = params["guests"];
    int startHour = stoi(params["start_time"]);
    int endHour = stoi(params["end_time"]);
    string title = params["title"];

    if (title.front() != '"' || title.back() != '"')
        throw invalid_argument("Bad Request");
    title = title.substr(1, title.size() - 2);

    string description = "";
    if (params.count("description")) {
        description = params["description"];
        if (description.front() != '"' || description.back() != '"')
            throw invalid_argument("Bad Request");
        description = description.substr(1, description.size() - 2);
    }
    bool holidayFound = false;
    if (holidayManager.isHoliday(date))
        holidayFound = true;
    bool check = 0;
    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->eventManager->addJoinEventAsHost(joinEventId, date, guests, startHour, endHour,
                                                  title, holidayFound, description);
    vector<string> guestMembers = currentUser->eventManager->getGuests(joinEventId);
    for (auto &guest : guestMembers) {
        for (auto &user : userManager.getUsers()) {
            if (user.first == guest) {
                user.second->eventManager->addJoinEventAsGuest(
                    joinEventId, date, startHour, endHour, title, currentUser->getUsername(),
                    description);
                check = 1;
            }
        }
        /*auto usersList = userManager.getUsers();
        if(!usersList.count(guest))
            throw runtime_error("Not Found");
        usersList[guest]->eventManager->addJoinEventAsGuest(joinEventId, date, startHour, endHour,
        title, currentUser->getUsername(), description);
        */
    }
    if (!check) {
        currentUser->eventManager->deleteJoinEventAsHost(joinEventId);
        throw out_of_range("Not Found");
    }
    joinEventId++;
    // cout << "la" << endl;
    cout << "OK" << endl;
}
void CommandProcessor::handleJoinEventReport(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");
    lastOutput.str(""); // Clear the previous response.
    lastOutput.clear();
    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->eventManager->printInvitedJoinEvents(lastOutput);
}
void CommandProcessor::handleReport(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);
    if (!params.count("to"))
        throw invalid_argument("Bad Request");
    Date toDate = Date::fromString(params["to"], '/');
    optional<Date> fromDate;
    optional<string> type;

    if (params.count("from"))
        fromDate = Date::fromString(params["from"], '/');
    if (params.count("type"))
        type = params["type"];
    shared_ptr<User> currentUser = userManager.getCurrentUser();
    reportManager.setReportManager(currentUser->taskManager, currentUser->eventManager, toDate,
                                   fromDate, type);
    lastOutput.str(""); // Clear the previous response.
    lastOutput.clear();
    reportManager.print(lastOutput);
}
void CommandProcessor::handleAcceptJoinEvent(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);
    if (!params.count("invitation_id"))
        throw invalid_argument("Bad Request");
    int id = stoi(params["invitation_id"]);
    shared_ptr<User> currentUser = userManager.getCurrentUser();
    if (!currentUser->eventManager->getInvitedJoinEvents().count(id))
        throw runtime_error("Not Found");
    string hostname = currentUser->eventManager->getHostname(id);
    currentUser->eventManager->acceptJoinEvent(id);
    for (auto &user : userManager.getUsers()) {
        if (user.first == hostname) {
            user.second->eventManager->acceptJoinEventForHost(id);
        }
    }
    cout << "OK" << endl;
}
void CommandProcessor::handleRejectJoinEvent(vector<string> &tokens) {
    if (!userManager.isLoggedIn())
        throw runtime_error("Permission Denied");
    auto params = extractParams(tokens, 3);
    if (!params.count("invitation_id"))
        throw invalid_argument("Bad Request");
    int id = stoi(params["invitation_id"]);
    shared_ptr<User> currentUser = userManager.getCurrentUser();
    currentUser->eventManager->rejectJoinEvent(id);
    cout << "OK" << endl;
}
unordered_map<string, string> CommandProcessor::extractParams(const vector<string> &tokens,
                                                              int startIndex) {
    unordered_map<string, string> map;
    for (size_t i = startIndex; i + 1 < tokens.size(); ++i) {
        if (map.count(tokens[i]) == 0)
            map[tokens[i]] = tokens[i + 1];
        ++i;
    }
    return map;
}

vector<string> CommandProcessor::extractCommaSeparatedValues(const vector<string> &tokens,
                                                             const string &key) {
    vector<string> result;
    auto it = find(tokens.begin(), tokens.end(), key);
    if (it == tokens.end() || it + 1 == tokens.end())
        return result;

    string raw = *(it + 1);
    stringstream ss(raw);
    string item;

    while (getline(ss, item, ',')) {
        if (!item.empty())
            result.push_back(item);
    }

    return result;
}

bool CommandProcessor::hasToken(const vector<string> &tokens, const string &key) {
    return find(tokens.begin(), tokens.end(), key) != tokens.end();
}
std::string CommandProcessor::getLastOutput() const { return lastOutput.str(); }
