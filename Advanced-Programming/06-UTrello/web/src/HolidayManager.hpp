#ifndef HOLIDAYMANAGER_HPP
#define HOLIDAYMANAGER_HPP

#include "Date.hpp"
#include <set>
#include <string>

using namespace std;

class HolidayManager {
  public:
    void loadFromCSV(const string &path);
    bool isHoliday(const Date &date) const;

  private:
    set<Date> holidays;
};

#endif
