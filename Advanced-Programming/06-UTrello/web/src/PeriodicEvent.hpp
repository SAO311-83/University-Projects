#ifndef PERIODICEVENT_HPP
#define PERIODICEVENT_HPP

#include <string>
#include "Date.hpp"
#include "Event.hpp"

using namespace std;

class PeriodicEvent : public Event {
  public:
    PeriodicEvent(int id, const Date &date, int startHour, int duration, const string &title,
                  const string &repeatType, const string &description = "");
    string getRepeatType() const;
    void print(ostream &out) override;

  protected:
    string repeatType;
};
#endif
