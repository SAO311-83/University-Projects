#include "Task.hpp"

Task::Task(int id, const Date &date, int startHour, const string &title, const string &description)
    : Template(id, date, startHour, title, description) {}

int Task::getHour() const { return startHour; }

void Task::setDate(const Date &d) { date = d; }
void Task::setHour(int h) {
    if (h < 0 || h > 23)
        throw invalid_argument("Bad Request");
    startHour = h;
}
void Task::setTitle(const std::string &t) { title = t; }
void Task::setDescription(const std::string &d) { description = d; }

void Task::print() {
    cout << "task \"" << title << "\" on ";
    date.print();
    cout << " at " << startHour << ":";
    if (description != "")
        cout << " \"" << description << "\"";
    cout << endl;
}
