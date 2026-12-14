#include "Template.h"

using namespace std;

Template::Template(const string &name) : name(name) {}

const string &Template::getName() const { return name; }

void Template::addEntry(const string &subject, const string &difficulty, int count) {
    entries.push_back({subject, difficulty, count});
}

const vector<TemplateEntry> &Template::getEntries() const { return entries; }
