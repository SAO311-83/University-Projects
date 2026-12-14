#ifndef DATE_HPP
#define DATE_HPP

#include <string>
#include <iostream>
#include <optional>

using namespace std;

class Date {
  public:
    int year, month, day;

    Date() = default;
    Date(int y, int m, int d);

    static Date fromString(const string &str, char delimiter = '/');
    string toString(char delimiter = '/') const;
    void print(ostream &out);
    string getWeekday() const;

    Date addDays(int n) const;
    Date addWeeks(int n) const;
    Date addMonths(int n) const;

    bool operator<(const Date &other) const;
    bool operator>(const Date &other) const;
    bool operator<=(const Date &other) const;
    bool operator>=(const Date &other) const;
    bool operator==(const Date &other) const;
    bool operator!=(const Date &other) const;

  private:
    int daysSinceEpoch() const;
};

#endif
