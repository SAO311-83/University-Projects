#include "UserManager.hpp"
#include <stdexcept>

void UserManager::signup(const string &username, const string &password) {
    if (currentUser != nullptr)
        throw runtime_error("Permission Denied");
    if (users.count(username))
        throw invalid_argument("Bad Request");

    users[username] = make_shared<User>(username, password);
}

void UserManager::login(const string &username, const string &password) {
    if (currentUser != nullptr)
        throw runtime_error("Permission Denied");
    if (!users.count(username))
        throw out_of_range("Not Found");

    auto user = users[username];
    if (!user->checkPassword(password))
        throw runtime_error("Permission Denied");

    currentUser = user;
}

void UserManager::logout() {
    if (currentUser == nullptr)
        throw runtime_error("Permission Denied");
    currentUser = nullptr;
}
bool UserManager::isLoggedIn() const { return currentUser != nullptr; }
shared_ptr<User> UserManager::getCurrentUser() { return currentUser; }

unordered_map<string, shared_ptr<User>> UserManager::getUsers() { return users; }
