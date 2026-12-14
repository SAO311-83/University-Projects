#include <iostream>
#include <string>
#include "handlers.hpp"
#include "../src/CommandProcessor.hpp"

void mapServerPaths(Server &server, CommandProcessor *processor) {
    server.setNotFoundErrPage("static/404.html");

    server.get("/signup", new ShowPage("static/signup.html"));
    server.post("/signup", new SignupHandler(processor));
    server.get("/login", new ShowPage("static/login.html"));
    server.post("/login", new LoginHandler(processor));
    server.get("/logout", new LogoutHandler(processor));
    server.get("/home", new ShowPage("static/home.html"));
    server.get("/homepage", new HomeHandler("template/home.html", processor));
    server.get("/", new ShowPage("static/index.html"));
    server.get("/add-task", new ShowPage("static/add_task.html"));
    server.post("/add-task", new AddTaskHandler(processor));
    server.get("/add-event", new ShowPage("static/add_event.html"));
    server.post("/add-event", new AddEventHandler(processor));
    server.get("/add-periodic-event", new ShowPage("static/add_periodic_event.html"));
    server.post("/add-periodic-event", new AddPeriodicEventHandler(processor));
    server.get("/add-join-event", new ShowPage("static/add_join_event.html"));
    server.post("/add-join-event", new AddJoinEventHandler(processor));
    server.get("/invites", new InviteListHandler("template/invites.html", processor));
    server.get("/accept-invite", new AcceptInviteHandler(processor));
    server.get("/reject-invite", new RejectInviteHandler(processor));
}

int main(int argc, char **argv) {
    try {
        if (argc < 2) {
            throw Server::Exception("Missing holidays.csv path as first argument.");
        }

        int port = argc > 2 ? std::stoi(argv[2]) : 5000;

        CommandProcessor *processor = new CommandProcessor();
        processor->loadHolidays(argv[1]);

        Server server(port);
        mapServerPaths(server, processor);

        std::cout << "Server running on port " << port << std::endl;
        server.run();
    } catch (const Server::Exception &e) {
        std::cerr << "Server error: " << e.getMessage() << std::endl;
    } catch (const std::exception &e) {
        std::cerr << "Standard exception: " << e.what() << std::endl;
    } catch (...) {
        std::cerr << "Unknown exception occurred." << std::endl;
    }

    return 1;
}
