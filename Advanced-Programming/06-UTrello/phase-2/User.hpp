#ifndef USER_HPP
#define USER_HPP

#include <string>
#include "EventManager.hpp"
#include "TaskManager.hpp"
#include <memory>

using namespace std;

class User {
  public:
    shared_ptr<TaskManager> taskManager = make_shared<TaskManager>();
    shared_ptr<EventManager> eventManager = make_shared<EventManager>();

    User(const string &username, const string &password);

    string getUsername() const;
    bool checkPassword(const string &password) const;

  private:
    string username;
    string password;
};

#endif
