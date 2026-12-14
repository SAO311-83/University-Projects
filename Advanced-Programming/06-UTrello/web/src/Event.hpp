#ifndef EVENT_HPP
#define EVENT_HPP

#include <string>
#include "Date.hpp"
#include "Template.hpp"
using namespace std;

class Event : public Template {
  public:
    Event(int id, const Date &date, int startHour, int duration, const string &title,
          const string &description = "");
    Event(int id, const Date &date, int startHour, const string &title,
          const string &description = "");
    int getDuration() const;
    int getEndHour() const;

    bool overlapsWith(const Event &other) const;
    void print(ostream &out) override;

  protected:
    int duration;
};

#endif
