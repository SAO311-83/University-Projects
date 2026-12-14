#include "EventManager.hpp"
#include <iostream>

void EventManager::addNormalEvent(const Date &date, int startHour, int duration,
                                  const string &title, const string &description) {
    if (startHour < 0 || startHour > 23)
        throw invalid_argument("Bad Request");

    if (duration <= 0 || duration > 24)
        throw invalid_argument("Bad Request");

    Event *newEvent = new Event(nextNormalEventId, date, startHour, duration, title, description);
    newEvent->setTypePriority("event");
    for (const Event *existing : events) {
        if (newEvent->overlapsWith(*existing)) {
            throw runtime_error("Overlap");
        }
    }

    events.push_back(newEvent);
    normalEvents.push_back(newEvent);
    nextNormalEventId++;
}
void EventManager::addPeriodicEvent(vector<Date> dates, int startHour, int duration,
                                    const string &title, const string &description,
                                    const string &repeatType) {
    if (startHour < 0 || startHour > 23)
        throw invalid_argument("Bad Request");

    if (duration <= 0 || duration > 24)
        throw invalid_argument("Bad Request");
    for (const Date &date : dates) {
        PeriodicEvent *newEvent =
            new PeriodicEvent(1, date, startHour, duration, title, repeatType, description);
        newEvent->setTypePriority("periodic_event");
        events.push_back(newEvent);
        periodicEvents.push_back(newEvent);
    }

    nextPeriodicEventId++;
}
void EventManager::testAddEvent(const Date &date, int startHour, int duration) const {
    Event *temp = new Event(-1, date, startHour, duration, "", "");
    for (auto e : events) {
        if (temp->overlapsWith(*e))
            throw runtime_error("Overlap");
    }
}

vector<Event *> EventManager::getEventsVector() { return events; }
