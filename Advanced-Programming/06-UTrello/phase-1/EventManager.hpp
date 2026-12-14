#ifndef EVENTMANAGER_HPP
#define EVENTMANAGER_HPP

#include "Event.hpp"
#include "PeriodicEvent.hpp"
#include "Template.hpp"
#include <vector>

using namespace std;

class EventManager {
  public:
    void addNormalEvent(const Date &date, int startHour, int duration, const string &title,
                        const string &descriptio);
    void addPeriodicEvent(vector<Date> dates, int startHour, int duration, const string &title,
                          const string &descriptio, const string &repeatType);
    void testAddEvent(const Date &date, int startHour, int duration) const;

    vector<Event *> getEventsVector();

  private:
    vector<Event *> events;
    vector<Event *> normalEvents;
    vector<PeriodicEvent *> periodicEvents;
    int nextNormalEventId = 1;
    int nextPeriodicEventId = 1;
    int x = 0;
};

#endif
