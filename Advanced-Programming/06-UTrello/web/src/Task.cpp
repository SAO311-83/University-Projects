#include "Task.hpp"

Task::Task(int id, const Date &date, int startHour, const string &title, const string &description)
    : Template(id, date, startHour, title, description) {}

int Task::getHour() const { return startHour; }

void Task::setDate(const Date &d) { date = d; }
void Task::setHour(int h) { startHour = h; }
void Task::setTitle(const std::string &t) { title = t; }
void Task::setDescription(const std::string &d) { description = d; }

void Task::print(ostream &out) {
    out << "task \"" << title << "\" on ";
    date.print(out);
    out << " at " << startHour << ":";
    if (description != "")
        out << " \"" << description << "\"";
    out << endl;
}
