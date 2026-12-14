#ifndef EVENTMANAGER_HPP
#define EVENTMANAGER_HPP

#include "Event.hpp"
#include "PeriodicEvent.hpp"
#include "Template.hpp"
#include <string>
#include <vector>
#include "JoinEvent.hpp"
#include <map>

using namespace std;

class EventManager {
  public:
    void addNormalEvent(const Date &date, int startHour, int duration, const string &title,
                        const string &descriptio);
    void addPeriodicEvent(vector<Date> dates, int startHour, int duration, const string &title,
                          const string &descriptio, const string &repeatType);
    void testAddEvent(const Date &date, int startHour, int duration) const;
    void addJoinEventAsHost(int id, const Date &date, string guests, int startHour, int endHour,
                            const string &title, bool isHoliday, string hostname,
                            const string &description = "");
    void addJoinEventAsGuest(int id, const Date &date, int startHour, int endHour,
                             const string &title, const string &hostname,
                             const string &description = "");
    void acceptJoinEvent(int id);
    void acceptJoinEventForHost(int id);
    void rejectJoinEvent(int id);
    void deleteJoinEventAsHost(int id);
    string getHostname(int id);

    vector<Event *> getEventsVector();
    vector<string> getGuests(int id);
    void printInvitedJoinEvents();
    map<int, JoinEvent *> getInvitedJoinEvents();

  private:
    vector<Event *> events;
    vector<Event *> normalEvents;
    vector<PeriodicEvent *> periodicEvents;
    vector<JoinEvent *> joinEvents;
    map<int, JoinEvent *> myJoinEvents;
    map<int, JoinEvent *> invitedJoinEvents;
    int nextNormalEventId = 1;
    int nextPeriodicEventId = 1;
    int x = 0;
};

#endif
