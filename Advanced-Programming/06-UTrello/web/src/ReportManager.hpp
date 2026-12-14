#ifndef ReportManager_HPP
#define ReportManager_HPP

#include "Template.hpp"
#include "EventManager.hpp"
#include "TaskManager.hpp"
#include <optional>
#include <memory>
using namespace std;

class ReportManager {
  public:
    ReportManager();
    ReportManager(shared_ptr<TaskManager> taskManager, shared_ptr<EventManager> eventManager,
                  Date from_, Date to_, string type_);
    void setReportManager(shared_ptr<TaskManager> taskManager,
                          shared_ptr<EventManager> eventManager, Date to_, optional<Date> from_,
                          optional<string> type_);
    void creatListForReport();
    void print(ostream &out);
    void clear();

  private:
    vector<Template *> all;
    shared_ptr<TaskManager> taskM;
    shared_ptr<EventManager> eventM;
    Date to;
    Date from;
    string type;
};
#endif
