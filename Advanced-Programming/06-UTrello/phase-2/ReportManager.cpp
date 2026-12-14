#include "ReportManager.hpp"

ReportManager::ReportManager() {
    from = Date(1, 1, 1404);
    to = Date(1, 1, 1404);
}
ReportManager::ReportManager(shared_ptr<TaskManager> taskManager,
                             shared_ptr<EventManager> eventManager, Date from_, Date to_,
                             string type_) {
    taskM = taskManager;
    eventM = eventManager;
    from = from_;
    to = to_;
    type = type_;
}

void ReportManager::setReportManager(shared_ptr<TaskManager> taskManager,
                                     shared_ptr<EventManager> eventManager, Date to_,
                                     optional<Date> from_, optional<string> type_) {
    taskM = taskManager;
    eventM = eventManager;
    if (from_.has_value())
        from = from_.value();
    else
        from = Date(1, 1, 1404);
    to = to_;
    if (type_.has_value()) {
        type = type_.value();
        if (!(type == "task" || type == "event" || type == "periodic_event" ||
              type == "join_event"))
            throw invalid_argument("Bad Request");
    } else
        type = "all";
}
void ReportManager::creatListForReport() {
    for (const auto task : taskM->getTasksVector())
        all.push_back(task);
    for (const auto event : eventM->getEventsVector())
        all.push_back(event);
    sort(all.begin(), all.end(), [](Template *a, Template *b) {
        if (a->getDate() < b->getDate()) {
            // cout << "in" << endl;
            return true;
        } else if (a->getDate() == b->getDate() && a->getStartHour() < b->getStartHour()) {
            // cout << "in2" << endl;
            return true;
        } else if (a->getDate() == b->getDate() && a->getStartHour() == b->getStartHour() &&
                   a->getTypePriority() < b->getTypePriority()) {
            // cout << "in3" << endl;
            return true;
        } else if (a->getDate() == b->getDate() && a->getStartHour() == b->getStartHour() &&
                   a->getTypePriority() == b->getTypePriority())
            return a->getId() < b->getId();
        return false;
    });
}

void ReportManager::print() {
    creatListForReport();
    bool check = false;
    for (auto each : all) {
        if (each->getDate() >= from && each->getDate() <= to &&
            (type == "all" || type == each->getType())) {
            check = true;
            each->print();
        }
    }
    all.clear();
    if (!check)
        throw runtime_error("Empty");
}

void ReportManager::clear() { all.clear(); }
