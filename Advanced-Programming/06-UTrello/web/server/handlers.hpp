#ifndef HANDLERS_HPP_INCLUDE
#define HANDLERS_HPP_INCLUDE

#include "server.hpp"
#include <iomanip>
#include "../src/CommandProcessor.hpp"

class SignupHandler : public RequestHandler {
  public:
    SignupHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};

class LoginHandler : public RequestHandler {
  public:
    LoginHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};
class LogoutHandler : public RequestHandler {
  public:
    LogoutHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};
class HomeHandler : public TemplateHandler {
  public:
    HomeHandler(const std::string &filePath, CommandProcessor *processor);
    std::map<std::string, std::string> handle(Request *req) override;

  private:
    CommandProcessor *processor;
};
class AddTaskHandler : public RequestHandler {
  public:
    AddTaskHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};
class AddEventHandler : public RequestHandler {
  public:
    AddEventHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};
class AddPeriodicEventHandler : public RequestHandler {
  public:
    AddPeriodicEventHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};

class AddJoinEventHandler : public RequestHandler {
  public:
    AddJoinEventHandler(CommandProcessor *processor);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};

class InviteListHandler : public TemplateHandler {
  public:
    InviteListHandler(const std::string &filePath, CommandProcessor *p);
    std::map<std::string, std::string> handle(Request *req) override;

  private:
    CommandProcessor *processor;
};

class AcceptInviteHandler : public RequestHandler {
  public:
    AcceptInviteHandler(CommandProcessor *p);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};

class RejectInviteHandler : public RequestHandler {
  public:
    RejectInviteHandler(CommandProcessor *p);
    Response *callback(Request *req) override;

  private:
    CommandProcessor *processor;
};

#endif
