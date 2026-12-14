[University Projects](../../README.md) / [Advanced Programming](../) / Project 06

# UTrello · Tasks, calendars, and invitations

UTrello started as a command-line calendar and grew into a C++20 web application. It manages personal tasks, recurring events, and invitations to shared events. The three directories preserve successive versions of the project.

| Version | What changed | Entry point |
| --- | --- | --- |
| [Phase 1](phase-1/) | User accounts, task updates, one-time and recurring events, and reports | [Command loop](phase-1/main.cpp) |
| [Phase 2](phase-2/) | Shared events, invitations, acceptance, and rejection | [Command loop](phase-2/main.cpp) |
| [Web application](web/) | Browser forms and HTTP handlers for the calendar and invitations | [Route registration](web/server/main.cpp) |

## Following an invitation through the web application

1. The organizer enters the event details and guest names in the [shared event form](web/static/add_join_event.html).
2. The [request handler](web/server/handlers.cpp) converts the form data into a command for the [calendar processor](web/src/CommandProcessor.cpp).
3. The [event manager](web/src/EventManager.cpp) maintains the event data. Guests can visit `/invites` to view [pending invitations](web/template/invites.html) and respond.

## Calendar conventions

The [date model](web/src/Date.cpp) uses a classroom calendar with twelve 30-day months and treats 1404/01/01 as a Saturday. Commands use year/month/day. The [sample holiday file](examples/holidays.csv) instead uses three columns in day, month, year order. The sample dates are illustrative.

## Project layout

Each version has a Makefile targeting `UTrello`. The first argument is a holiday CSV path. The web version also takes an optional port, which defaults to `5000`. Its forms and templates use paths relative to the `web` directory. Use fictional accounts for this classroom application.

The web version builds on the University of Tehran [APHTTP framework](https://github.com/AP-ECE-UT/APHTTP). The server and utility sources retain the [upstream MIT license](web/APHTTP-LICENSE.md).
