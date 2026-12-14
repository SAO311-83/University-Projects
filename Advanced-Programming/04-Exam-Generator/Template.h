#ifndef TEMPLATE_H
#define TEMPLATE_H

#include "TemplateEntry.h"
#include <vector>
#include <string>

using namespace std;

class Template {
  public:
    Template() = default;
    Template(const string &name);

    const string &getName() const;
    void addEntry(const string &subject, const string &difficulty, int count);
    const vector<TemplateEntry> &getEntries() const;

  private:
    string name;
    vector<TemplateEntry> entries;
};

#endif
