#ifndef TASKMANAGER_HPP
#define TASKMANAGER_HPP

#include "Task.hpp"
#include <unordered_map>
#include <vector>
#include <string>
#include <optional>

using namespace std;
class TaskManager {
  public:
    void addTask(const Date &date, int hour, const string &title, const string &description = "");

    void updateTask(int taskId, const optional<Date> &newDate, const optional<int> &newHour,
                    const optional<string> &newTitle, const optional<string> &newDescription);

    void deleteTask(int id);
    vector<Task *> getTasksVector();

  private:
    int id = 1;
    vector<Task *> Tasks;
};

#endif
