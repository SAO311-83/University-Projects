#include "JoinEvent.hpp"

JoinEvent::JoinEvent(int id, const Date &date, string guests_, int startHour, int endHour_,
                     const string &title, string hostname_, const string &description)
    : Event(id, date, startHour, title, description) {
    guests = splitGuests(guests_);
    endHour = endHour_;
    duration = endHour - startHour;
    hostname = hostname_;
}
JoinEvent::JoinEvent(int id, const Date &date, int startHour, int endHour_, const string &title,
                     const string &hostname_, const string &description)
    : Event(id, date, startHour, title, description) {
    endHour = endHour_;
    duration = endHour - startHour;
    hostname = hostname_;
}

void JoinEvent::print() {
    cout << "join_event \"" << title << "\" on ";
    date.print();
    cout << " from " << startHour << " to " << endHour << " hosted by \"" << hostname << "\":";
    if (description != "")
        cout << " \"" << description << "\"";
    cout << endl;
}
vector<string> JoinEvent::splitGuests(string guests_) {
    guests_ = guests_.substr(1, guests_.size() - 2);
    vector<string> guests;
    stringstream ss(guests_);
    string guest;
    while (getline(ss, guest, ',')) {
        guests.push_back(guest);
    }
    if (guests.size() == 0)
        throw invalid_argument("Bad Request");
    return guests;
}

vector<string> JoinEvent::getGuests() { return guests; }
void JoinEvent::printInvited() {
    cout << id << ": \"" << title << "\" - ";
    date.print();
    cout << " - " << startHour << " - " << endHour << endl;
}

string JoinEvent::getHostname() {
    // cout << "hostname: " << hostname << endl;
    return hostname;
}
