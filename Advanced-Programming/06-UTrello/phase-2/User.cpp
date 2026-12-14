#include "User.hpp"

User::User(const string &username, const string &password)
    : username(username), password(password) {}

string User::getUsername() const { return username; }

bool User::checkPassword(const string &pass) const { return password == pass; }
