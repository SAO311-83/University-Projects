#include "PeriodicEvent.hpp"

PeriodicEvent::PeriodicEvent(int id, const Date &date, int startHour, int duration,
                             const string &title, const string &repeatType_,
                             const string &description)
    : Event(id, date, startHour, duration, title, description) {
    repeatType = repeatType_;
}
string PeriodicEvent::getRepeatType() const { return repeatType; }

void PeriodicEvent::print() {
    cout << "periodic_event \"" << title << "\" on ";
    date.print();
    cout << " from " << startHour << " for " << duration << " hours " << repeatType << ":";
    if (description != "")
        cout << " \"" << description << "\"";
    cout << endl;
}
