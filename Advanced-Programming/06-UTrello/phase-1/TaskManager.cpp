#include "TaskManager.hpp"
#include <stdexcept>

void TaskManager::addTask(const Date &date, int hour, const string &title,
                          const string &description) {
    if (hour < 0 || hour > 23)
        throw invalid_argument("Bad Request");
    Task *task = new Task(id, date, hour, title, description);
    task->setTypePriority("task");
    Tasks.push_back(task);
    id++;
}

void TaskManager::deleteTask(int id) {
    for (auto i = Tasks.begin(); i < Tasks.end(); i++)
        if ((*i)->getId() == id) {
            Tasks.erase(i);
            return;
        }
    throw runtime_error("Not Found");
}

void TaskManager::updateTask(int taskId, const optional<Date> &newDate,
                             const optional<int> &newHour, const optional<string> &newTitle,
                             const optional<string> &newDescription) {
    for (auto &task : Tasks) {
        if (task->getId() == taskId) {
            if (newDate.has_value())
                task->setDate(newDate.value());
            if (newHour.has_value())
                task->setHour(newHour.value());
            if (newTitle.has_value())
                task->setTitle(newTitle.value());
            if (newDescription.has_value())
                task->setDescription(newDescription.value());
            return;
        }
    }
    throw runtime_error("Not Found");
}
vector<Task *> TaskManager::getTasksVector() { return Tasks; }
