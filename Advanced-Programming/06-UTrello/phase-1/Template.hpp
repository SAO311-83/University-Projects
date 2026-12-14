#ifndef TEMPLATE_HPP
#define TEMPLATE_HPP

#include <string>
#include "Date.hpp"

using namespace std;

class Template {
  public:
    Template(int id, const Date &date, int startHour, const string &title,
             const string &description = "");

    virtual int getId() const;
    virtual Date getDate() const;
    virtual int getStartHour() const;
    virtual string getTitle() const;
    virtual string getDescription() const;
    virtual int getTypePriority() const;
    virtual string getType() const;
    virtual void setTypePriority(string type);
    virtual void print() = 0;

  protected:
    int id;
    Date date;
    int startHour;
    string title;
    string description;
    string type;
    int typePriority;
};

#endif
