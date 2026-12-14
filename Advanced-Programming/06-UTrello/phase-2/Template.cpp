#include "Template.hpp"

Template::Template(int id, const Date &date, int startHour, const string &title,
                   const string &description)
    : id(id), date(date), startHour(startHour), title(title), description(description) {}

int Template::getId() const { return id; }
Date Template::getDate() const { return date; }
int Template::getStartHour() const { return startHour; }
string Template::getTitle() const { return title; }
string Template::getDescription() const { return description; }
int Template::getTypePriority() const { return typePriority; }
string Template::getType() const { return type; }

void Template::setTypePriority(string type_) {
    type = type_;
    if (type == "join_event")
        typePriority = 1;
    else if (type == "periodic_event")
        typePriority = 2;
    else if (type == "event")
        typePriority = 3;
    else if (type == "task")
        typePriority = 4;
    else
        typePriority = 0;
}
