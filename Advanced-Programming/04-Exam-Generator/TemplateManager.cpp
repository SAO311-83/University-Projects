#include "TemplateManager.h"
using namespace std;

bool TemplateManager::createTemplate(const string &name, const vector<TemplateEntry> &entries) {
    if (templateExists(name))
        return false;

    Template temp(name);
    for (const auto &entry : entries) {
        temp.addEntry(entry.subject, entry.difficulty, entry.count);
    }

    templates[name] = temp;
    return true;
}

Template *TemplateManager::getTemplate(const string &name) {
    auto it = templates.find(name);
    if (it != templates.end())
        return &(it->second);
    return nullptr;
}

bool TemplateManager::templateExists(const string &name) const {
    return templates.find(name) != templates.end();
}
