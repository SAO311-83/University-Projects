#include "HolidayManager.hpp"
#include <iostream>
#include <fstream>
#include <sstream>
#include <stdexcept>

void HolidayManager::loadFromCSV(const string &path) {
    ifstream file(path);
    if (!file.is_open())
        throw runtime_error("Could not open holiday file");

    string header;
    getline(file, header); // skip first line

    string line;
    while (getline(file, line)) {
        istringstream ss(line);
        string day, month, year;

        getline(ss, day, ',');
        getline(ss, month, ',');
        getline(ss, year, ',');

        if (day.empty() || month.empty() || year.empty())
            continue;

        if (day.length() == 1)
            day = "0" + day;
        if (month.length() == 1)
            month = "0" + month;

        string dateStr = year + "," + month + "," + day;
        holidays.insert(Date::fromString(dateStr, ','));
    }
}

bool HolidayManager::isHoliday(const Date &date) const { return holidays.count(date) > 0; }
