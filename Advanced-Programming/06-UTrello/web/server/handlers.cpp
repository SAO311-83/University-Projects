#include "handlers.hpp"

// ========== Signup ==========
SignupHandler::SignupHandler(CommandProcessor *processor) : processor(processor) {}

Response *SignupHandler::callback(Request *req) {
    std::string username = req->getBodyParam("username");
    std::string password = req->getBodyParam("password");

    std::string signupCommand =
        "POST signup ? username \"" + username + "\" password \"" + password + "\"";
    std::string loginCommand =
        "POST login ? username \"" + username + "\" password \"" + password + "\"";

    try {
        processor->processLine(signupCommand);
        processor->processLine(loginCommand);

        Response *res = Response::redirect("/home");
        res->setSessionId(username);
        return res;
    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #721c24; background-color: #f8d7da; padding: 15px; border: 1px "
                "solid #f5c6cb;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "❌ Signup failed: " + std::string(e.what()) + "</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/signup'><button style='padding: 8px 16px;'>Try again</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;
    }
}

// ========== Login ==========
LoginHandler::LoginHandler(CommandProcessor *processor) : processor(processor) {}

Response *LoginHandler::callback(Request *req) {
    std::string username = req->getBodyParam("username");
    std::string password = req->getBodyParam("password");

    std::string loginCommand =
        "POST login ? username \"" + username + "\" password \"" + password + "\"";

    try {
        processor->processLine(loginCommand);

        Response *res = Response::redirect("/home");
        res->setSessionId(username);
        return res;

    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::unauthorized);
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #721c24; background-color: #f8d7da; padding: 15px; border: 1px "
                "solid #f5c6cb;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "❌ Login failed: " + std::string(e.what()) + "</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/login'><button style='padding: 8px 16px;'>Try again</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;
    }
}

// ========== Logout ==========
LogoutHandler::LogoutHandler(CommandProcessor *processor) : processor(processor) {}

Response *LogoutHandler::callback(Request *req) {
    std::string sessionId = req->getSessionId();

    if (sessionId.empty()) {
        Response *res = new Response(Response::Status::ok);
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #856404; background-color: #fff3cd; padding: 15px; border: 1px "
                "solid #ffeeba;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "⚠️ You are already logged out or not logged in.</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/'><button style='padding: 8px 16px;'>Back to Home</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;
    }

    try {
        std::string logoutCommand = "POST logout ?";
        processor->processLine(logoutCommand);
    } catch (...) {
        // Clear the session even if logout fails.
    }

    Response *res = Response::redirect("/");
    res->setSessionId(""); // Clear browser session
    return res;
}

// ========== Home ==========
HomeHandler::HomeHandler(const std::string &filePath, CommandProcessor *processor)
    : TemplateHandler(filePath), processor(processor) {}

std::map<std::string, std::string> HomeHandler::handle(Request *req) {
    std::map<std::string, std::string> ctx;
    std::string sessionId = req->getSessionId();

    if (sessionId.empty()) {
        throw Server::Exception("Unauthorized: No session found.");
    }

    ctx["username"] = sessionId;
    return ctx;
}

// ========== Add Task ==========
AddTaskHandler::AddTaskHandler(CommandProcessor *processor) : processor(processor) {}

Response *AddTaskHandler::callback(Request *req) {
    std::string title = req->getBodyParam("title");
    std::string date = req->getBodyParam("date");
    std::string time = req->getBodyParam("time");
    std::string description = req->getBodyParam("description");

    std::string command = "POST task ? date " + date + " time " + time + " title \"" + title + "\"";
    if (!description.empty())
        command += " description \"" + description + "\"";

    try {
        processor->processLine(command);

        Response *res = new Response();
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #155724; background-color: #d4edda; padding: 15px; border: 1px "
                "solid #c3e6cb;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "✅ Task created successfully.</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/add-task'><button style='padding: 8px 16px;'>Add Another</button></a>";
        body += "<a href='/home'><button style='padding: 8px 16px; margin-left: "
                "10px;'>Home</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;

    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #721c24; background-color: #f8d7da; padding: 15px; border: 1px "
                "solid #f5c6cb;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "❌ Task creation failed: " + std::string(e.what()) + "</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/add-task'><button style='padding: 8px 16px;'>Try Again</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;
    }
}
AddEventHandler::AddEventHandler(CommandProcessor *processor) : processor(processor) {}

Response *AddEventHandler::callback(Request *req) {
    std::string title = req->getBodyParam("title");
    std::string date = req->getBodyParam("date");
    std::string start = req->getBodyParam("start_time");
    std::string duration = req->getBodyParam("duration");
    std::string description = req->getBodyParam("description");

    std::string command = "POST event ? date " + date + " start_time " + start + " duration " +
                          duration + " title \"" + title + "\"";

    if (!description.empty())
        command += " description \"" + description + "\"";

    try {
        processor->processLine(command);

        Response *res = new Response();
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #155724; background-color: #d4edda; padding: 15px; border: 1px "
                "solid #c3e6cb;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "✅ Event created successfully.</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/add-event'><button style='padding: 8px 16px;'>Add Another</button></a>";
        body += "<a href='/home'><button style='padding: 8px 16px; margin-left: "
                "10px;'>Home</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;

    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");

        std::string body = "<!DOCTYPE html><html><body>";
        body += "<div style='color: #721c24; background-color: #f8d7da; padding: 15px; border: 1px "
                "solid #f5c6cb;";
        body +=
            "border-radius: 5px; margin: 20px auto; width: fit-content; font-family: sans-serif;'>";
        body += "❌ Event creation failed: " + std::string(e.what()) + "</div>";
        body += "<div style='text-align: center; margin-top: 20px;'>";
        body += "<a href='/add-event'><button style='padding: 8px 16px;'>Try Again</button></a>";
        body += "</div></body></html>";

        res->setBody(body);
        return res;
    }
}

AddPeriodicEventHandler::AddPeriodicEventHandler(CommandProcessor *processor)
    : processor(processor) {}

Response *AddPeriodicEventHandler::callback(Request *req) {
    std::string title = req->getBodyParam("title");
    std::string start_date = req->getBodyParam("start_date");
    std::string end_date = req->getBodyParam("end_date");
    std::string start_time = req->getBodyParam("start_time");
    std::string duration = req->getBodyParam("duration");
    std::string type = req->getBodyParam("type");
    std::string description = req->getBodyParam("description");

    std::string command = "POST periodic_event ? start_date " + start_date + " end_date " +
                          end_date + " start_time " + start_time + " duration " + duration +
                          " type " + type + " title \"" + title + "\"";

    if (!description.empty()) {
        command += " description \"" + description + "\"";
    }

    // Weekly events specify a list of weekdays.
    if (type == "Weekly") {
        std::string daysCsv =
            req->getBodyParam("week_days"); // The form supplies a comma-separated list.
        if (!daysCsv.empty())
            command += " week_days " + daysCsv;
    }

    // Monthly events specify a day of the month.
    if (type == "Monthly") {
        std::string day = req->getBodyParam("day");
        if (!day.empty())
            command += " day " + day;
    }

    try {
        processor->processLine(command);

        Response *res = new Response();
        res->setHeader("Content-Type", "text/html");
        res->setBody(utils::readFile("static/periodic_success.html"));
        return res;

    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");

        std::string body = "<html><body><h2 style='color:red;'>❌ Error: ";
        body += e.what();
        body += "</h2><a href='/add-periodic-event'>Try Again</a></body></html>";

        res->setBody(body);
        return res;
    }
}
AddJoinEventHandler::AddJoinEventHandler(CommandProcessor *processor) : processor(processor) {}

Response *AddJoinEventHandler::callback(Request *req) {
    try {
        std::string title = req->getBodyParam("title");
        std::string date = req->getBodyParam("date");
        std::string start_time = req->getBodyParam("start_time");
        std::string end_time = req->getBodyParam("end_time");
        std::string guests = req->getBodyParam("guests"); // Guest names are comma-separated.
        std::string description = req->getBodyParam("description");

        std::string command = "POST join_event ? date " + date + " start_time " + start_time +
                              " end_time " + end_time + " title \"" + title + "\"" + " guests \"" +
                              guests + "\"";

        if (!description.empty())
            command += " description \"" + description + "\"";

        processor->processLine(command);

        Response *res = new Response();
        res->setHeader("Content-Type", "text/html");
        res->setBody(
            "<h2>✅ Join event created successfully.</h2><a href='/home'>Back to Home</a>");
        return res;

    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody("<h2>❌ Error: " + std::string(e.what()) +
                     "</h2><a href='/add-join-event'>Try again</a>");
        return res;
    }
}
InviteListHandler::InviteListHandler(const std::string &filePath, CommandProcessor *p)
    : TemplateHandler(filePath), processor(p) {}

std::map<std::string, std::string> InviteListHandler::handle(Request *req) {
    std::map<std::string, std::string> ctx;
    ctx["invitations"] = "<p style='color:green;'>✅ Template replaced!</p>";
    return ctx;
    std::string sessionId = req->getSessionId();
    if (sessionId.empty())
        throw Server::Exception("Unauthorized");

    try {
        processor->processLine("GET join_event ?");
        std::string raw = processor->getLastOutput();
        std::stringstream ss(raw);
        std::string line;
        std::ostringstream html;

        while (std::getline(ss, line)) {
            if (line.empty())
                continue;

            std::istringstream ls(line);
            std::string idStr, title, dash1, date, dash2, start, dash3, end;

            getline(ls, idStr, ':');
            int id = std::stoi(idStr);

            ls >> std::quoted(title); // Read a quoted event title.
            ls >> dash1 >> date >> dash2 >> start >> dash3 >> end;

            html << "<div class='invite'>";
            html << "<p><strong>📌 Title:</strong> " << title << "</p>";
            html << "<p><strong>📅 Date:</strong> " << date << "</p>";
            html << "<p><strong>🕒 Time:</strong> " << start << ":00 - " << end << ":00</p>";

            html << "<div class='actions'>";
            html << "<a href='/accept-invite?id=" << id
                 << "'><button class='accept'>✅ Accept</button></a>";
            html << "<a href='/reject-invite?id=" << id
                 << "'><button class='reject'>❌ Reject</button></a>";
            html << "</div></div>";
        }

        if (html.str().empty())
            html << "<p>No invitations found.</p>";

        ctx["invitations"] = html.str();
        return ctx;

    } catch (const std::exception &e) {
        ctx["invitations"] =
            "<p style='color:red;'>Error loading invites: " + std::string(e.what()) + "</p>";
        return ctx;
    }
}

AcceptInviteHandler::AcceptInviteHandler(CommandProcessor *p) : processor(p) {}
RejectInviteHandler::RejectInviteHandler(CommandProcessor *p) : processor(p) {}

Response *AcceptInviteHandler::callback(Request *req) {
    try {
        std::string id = req->getQueryParam("id");
        processor->processLine("POST confirm_join_event ? invitation_id " + id);
        return Response::redirect("/invites");
    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setBody("<h2>❌ Accept failed: " + std::string(e.what()) +
                     "</h2><a href='/invites'>Back</a>");
        return res;
    }
}

Response *RejectInviteHandler::callback(Request *req) {
    try {
        std::string id = req->getQueryParam("id");
        processor->processLine("POST reject_join_event ? invitation_id " + id);
        return Response::redirect("/invites");
    } catch (const std::exception &e) {
        Response *res = new Response(Response::Status::badRequest);
        res->setBody("<h2>❌ Reject failed: " + std::string(e.what()) +
                     "</h2><a href='/invites'>Back</a>");
        return res;
    }
}
