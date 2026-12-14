#include "Date.hpp"
#include <sstream>
#include <iomanip>
#include <tuple>
#include <stdexcept>

Date::Date(int y, int m, int d) : year(y), month(m), day(d) {}

Date Date::fromString(const string &str, char delimiter) {
    int y, m, d;
    char sep1, sep2;
    istringstream ss(str);
    if (!(ss >> y >> sep1 >> m >> sep2 >> d) || sep1 != delimiter || sep2 != delimiter)
        throw invalid_argument("Bad Request");
    return Date(y, m, d);
}

string Date::toString(char delimiter) const {
    ostringstream ss;
    ss << setw(4) << setfill('0') << year << delimiter << setw(2) << setfill('0') << month
       << delimiter << setw(2) << setfill('0') << day;
    return ss.str();
}

bool Date::operator<(const Date &other) const {
    return tie(year, month, day) < tie(other.year, other.month, other.day);
}
bool Date::operator>(const Date &other) const {
    return tie(year, month, day) > tie(other.year, other.month, other.day);
}
bool Date::operator<=(const Date &other) const {
    return tie(year, month, day) <= tie(other.year, other.month, other.day);
}
bool Date::operator>=(const Date &other) const {
    return tie(year, month, day) >= tie(other.year, other.month, other.day);
}

bool Date::operator==(const Date &other) const {
    return tie(year, month, day) == tie(other.year, other.month, other.day);
}

bool Date::operator!=(const Date &other) const { return !(*this == other); }

int Date::daysSinceEpoch() const {
    // Day zero in the assignment calendar is Saturday, 1404/01/01.
    return (year - 1404) * 360 + (month - 1) * 30 + (day - 1);
}

string Date::getWeekday() const {
    static const string weekdays[] = {"Saturday",  "Sunday",   "Monday", "Tuesday",
                                      "Wednesday", "Thursday", "Friday"};
    int dayIndex = daysSinceEpoch() % 7;
    return weekdays[dayIndex];
}

Date Date::addDays(int n) const {
    int total = daysSinceEpoch() + n;
    int y = 1404 + (total / 360);
    int rem = total % 360;
    int m = 1 + (rem / 30);
    int d = 1 + (rem % 30);
    return Date(y, m, d);
}

Date Date::addWeeks(int n) const { return addDays(n * 7); }

Date Date::addMonths(int n) const {
    int totalMonths = (year - 1404) * 12 + (month - 1) + n;
    int y = 1404 + (totalMonths / 12);
    int m = 1 + (totalMonths % 12);
    return Date(y, m, day);
}
void Date::print(ostream &out) {
    string s = toString('/');
    out << s;
}
