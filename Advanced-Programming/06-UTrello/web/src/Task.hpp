#ifndef TASK_HPP
#define TASK_HPP

#include "Date.hpp"
#include "Template.hpp"
#include <string>
#include <optional>

using namespace std;

class Task : public Template {
  public:
    Task(int id, const Date &date, int starthour, const string &title,
         const string &description = "");

    int getHour() const;

    void setDate(const Date &d);
    void setHour(int h);
    void setTitle(const string &t);
    void setDescription(const string &d);
    void print(ostream &out) override;
};

#endif
