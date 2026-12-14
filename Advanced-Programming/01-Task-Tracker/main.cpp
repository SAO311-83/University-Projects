#include <iostream>
#include <vector>
#include <string>
#include <map>
#include <set>
#include <algorithm>
#include <sstream>

using namespace std;

void addTask(map<string, pair<int, string>> &tasks) {
    string task_name;
    int priority;
    cin >> task_name >> priority;
    tasks[task_name] = make_pair(priority, "TODO");
}

void addEmployee(map<string, vector<string>> &employees) {
    string employeeName;
    cin >> employeeName;
    employees[employeeName];
}

void assignEmployee(map<string, vector<string>> &employees, map<string, pair<int, string>> &tasks,
                    map<string, vector<string>> &assignedTasks) {

    string task_name;
    string employeeName;
    cin >> task_name >> employeeName;
    employees[employeeName].push_back(task_name);
    tasks[task_name].second = "ONGOING";
    assignedTasks[task_name].push_back(employeeName);
    sort(assignedTasks[task_name].begin(), assignedTasks[task_name].end());
}

void finishTask(map<string, pair<int, string>> &tasks) {
    string taskName;
    cin >> taskName;
    tasks[taskName].second = "DONE";
}

void reportAll(map<string, pair<int, string>> tasks) {
    int todo = 0, ongo = 0, done = 0;
    for (auto task : tasks) {
        if (task.second.second == "TODO")
            todo++;
        else if (task.second.second == "ONGOING")
            ongo++;
        else if (task.second.second == "DONE")
            done++;
    }
    cout << "TODO : " << todo << endl;
    cout << "ONGOING : " << ongo << endl;
    cout << "DONE : " << done << endl;
}

void reportOn(map<string, pair<int, string>> tasks, map<string, vector<string>> assignedTasks) {

    vector<pair<string, pair<int, string>>> sortedTasks(tasks.begin(), tasks.end());
    sort(sortedTasks.begin(), sortedTasks.end(), [](const auto &a, const auto &b) {
        return (a.second.first == b.second.first) ? (a.first < b.first)
                                                  : (a.second.first < b.second.first);
    });

    for (auto task : sortedTasks) {
        if (task.second.second == "ONGOING") {
            cout << task.first << " (" << task.second.first << "): ";
            for (int i = 0; i < assignedTasks[task.first].size(); i++) {
                if (i == assignedTasks[task.first].size() - 1)
                    cout << assignedTasks[task.first][i];
                else
                    cout << assignedTasks[task.first][i] << ", ";
            }
            cout << endl;
        }
    }
}

void reportEm(map<string, vector<string>> employees, map<string, pair<int, string>> tasks) {
    int done = 0, co = 0;
    string employeeName;
    cin >> employeeName;

    for (int i = 0; i < employees[employeeName].size(); i++) {
        if (tasks[employees[employeeName][i]].second == "DONE")
            done++;
    }

    cout << employeeName << " has done " << done << " tasks." << endl;

    if (done == employees[employeeName].size())
        cout << employeeName << " is currently not working on any tasks." << endl;
    else {
        cout << employeeName << " is currently working on these tasks:" << endl;
        for (int i = 0; i < employees[employeeName].size(); i++) {
            if (tasks[employees[employeeName][i]].second == "ONGOING") {
                co++;
                cout << co << ". " << employees[employeeName][i] << endl;
            }
        }
    }
}

void report(map<string, vector<string>> employees, map<string, pair<int, string>> tasks,
            map<string, vector<string>> assignedTasks) {
    string reportType;
    cin >> reportType;
    if (reportType == "all")
        reportAll(tasks);
    else if (reportType == "ongoing")
        reportOn(tasks, assignedTasks);
    else if (reportType == "employee")
        reportEm(employees, tasks);
}

int main() {
    map<string, pair<int, string>> tasks;
    map<string, vector<string>> employees;
    map<string, vector<string>> assignedTasks;
    string inputType;

    while (cin >> inputType) {
        if (inputType == "add_task")
            addTask(tasks);
        else if (inputType == "add_employee")
            addEmployee(employees);
        else if (inputType == "assign_employee")
            assignEmployee(employees, tasks, assignedTasks);
        else if (inputType == "finish_task")
            finishTask(tasks);
        else if (inputType == "report")
            report(employees, tasks, assignedTasks);
    }

    return 0;
}
