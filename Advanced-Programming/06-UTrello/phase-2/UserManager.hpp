#ifndef USERMANAGER_HPP
#define USERMANAGER_HPP

#include <string>
#include <unordered_map>
#include <memory>
#include "User.hpp"

using namespace std;

class UserManager {
  public:
    void signup(const string &username, const string &password);
    void login(const string &username, const string &password);
    void logout();
    bool isLoggedIn() const;
    shared_ptr<User> getCurrentUser();
    unordered_map<string, shared_ptr<User>> getUsers();

  private:
    unordered_map<string, shared_ptr<User>> users;
    shared_ptr<User> currentUser = nullptr;
};

#endif
