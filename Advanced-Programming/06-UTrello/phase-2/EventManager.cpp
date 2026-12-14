#include "EventManager.hpp"
#include <iostream>
#include <string>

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
void EventManager::addJoinEventAsHost(int id, const Date &date, string guests, int startHour,
                                      int endHour, const string &title, bool isHoliday,
                                      string hostname, const string &description) {
    if (startHour < 0 || startHour > 23)
        throw invalid_argument("Bad Request");

    if (endHour <= 0 || endHour > 24)
        throw invalid_argument("Bad Request");
    JoinEvent *newEvent =
        new JoinEvent(id, date, guests, startHour, endHour, title, hostname, description);
    for (const Event *existing : events) {
        if (newEvent->overlapsWith(*existing)) {
            throw runtime_error("Overlap");
        }
    }
    if (isHoliday)
        throw runtime_error("Holiday Found");
    newEvent->setTypePriority("join_event");
    myJoinEvents[id] = newEvent;
}
void EventManager::addJoinEventAsGuest(int id, const Date &date, int startHour, int endHour,
                                       const string &title, const string &hostname,
                                       const string &description) {
    JoinEvent *newEvent = new JoinEvent(id, date, startHour, endHour, title, hostname, description);
    invitedJoinEvents[id] = newEvent;
}

vector<string> EventManager::getGuests(int id) { return myJoinEvents[id]->getGuests(); }

vector<Event *> EventManager::getEventsVector() { return events; }
void EventManager::printInvitedJoinEvents() {
    if (invitedJoinEvents.size() == 0)
        throw runtime_error("Empty");
    for (auto &event : invitedJoinEvents) {
        event.second->printInvited();
    }
}

void EventManager::acceptJoinEvent(int id) {

    JoinEvent *newEvent = invitedJoinEvents[id];
    for (const Event *existing : events)
        if (newEvent->overlapsWith(*existing)) {
            invitedJoinEvents.erase(id);
            throw runtime_error("Overlap");
        }

    invitedJoinEvents.erase(id);
    joinEvents.push_back(newEvent);
    events.push_back(newEvent);
}
void EventManager::rejectJoinEvent(int id) {
    if (!invitedJoinEvents.count(id))
        throw runtime_error("Not Found");
    invitedJoinEvents.erase(id);
}

string EventManager::getHostname(int id) { return invitedJoinEvents[id]->getHostname(); }

void EventManager::acceptJoinEventForHost(int id) {
    if (!myJoinEvents.count(id))
        return;
    JoinEvent *newEvent = myJoinEvents[id];
    myJoinEvents.erase(id);
    joinEvents.push_back(newEvent);
    events.push_back(newEvent);
}

map<int, JoinEvent *> EventManager::getInvitedJoinEvents() { return invitedJoinEvents; }
void EventManager::deleteJoinEventAsHost(int id) { myJoinEvents.erase(id); }
