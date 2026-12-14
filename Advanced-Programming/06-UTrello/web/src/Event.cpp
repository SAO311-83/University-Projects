#include "Event.hpp"

Event::Event(int id, const Date &date, int startHour, int duration_, const string &title,
             const string &description)
    : Template(id, date, startHour, title, description) {
    duration = duration_;
}

Event::Event(int id, const Date &date, int startHour, const string &title,
             const string &description)
    : Template(id, date, startHour, title, description) {}

int Event::getDuration() const { return duration; }
int Event::getEndHour() const { return startHour + duration; }

bool Event::overlapsWith(const Event &other) const {
    if (date != other.date)
        return false;
    return !(getEndHour() <= other.getStartHour() || other.getEndHour() <= getStartHour());
}

void Event::print(ostream &out) {
    out << "Event \"" << title << "\" on ";
    date.print(out);
    out << " from " << startHour << " for " << duration << "hours:";
    if (description != "")
        out << " \"" << description << "\"";
    out << endl;
}
