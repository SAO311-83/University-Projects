#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;
int main() {
    string type;
    cin >> type;
    vector<vector<string>> twod;

    // auto result_find = find(begin(two_dimentional), end(two_dimentional), task_name)
    if (type == "add_task") {
        string task_name;
        int priority;
        cin >> task_name >> priority;
        map<string, int> task_priority;
        task_priority[task_name] = priority;
    } else if (type == "add_employee") {
        string employee_name;
        cin >> employee_name;
        vector<string> employees;
        employees.push_back(employee_name);
    } else if (type == "assign_employee") {
        string task_name;
        string employee_name;
        vector<string> ongoing;
        cin >> task_name >> employee_name;
        auto result_find = find(begin(ongoing), end(ongoing), task_name);
        if (result_find != end(ongoing)) {
            twod[result_find - begin(twod)].push_back(employee_name);
        } else {
            ongoing.push_back(task_name);
            twod[twod.size()].push_back(employee_name);
        }
    } else if (type == "finish_task") {
        string finish_task_name;
        cin >> finish_task_name;
    }
    return 0;
}
