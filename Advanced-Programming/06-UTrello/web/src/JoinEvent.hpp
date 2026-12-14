#ifndef JOINEVENT_HPP
#define JOINEVENT_HPP

#include "Date.hpp"
#include "Event.hpp"
#include <vector>
#include <string>
#include <sstream>

using namespace std;
class JoinEvent : public Event {
  public:
    JoinEvent(int id, const Date &date, string guests_, int startHour, int endHour,
              const string &title, const string &description = "");
    JoinEvent(int id, const Date &date, int startHour, int endHour_, const string &title,
              const string &hostname_, const string &description = "");
    void print(ostream &out) override;
    vector<string> getGuests();
    void printInvited(ostream &out);
    string getHostname();

  private:
    int endHour;
    string hostname = "this";
    vector<string> guests;
    vector<string> splitGuests(string guests_);
};
#endif
