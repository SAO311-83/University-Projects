#ifndef TEMPLATE_MANAGER_H
#define TEMPLATE_MANAGER_H

#include "Template.h"
#include <unordered_map>
#include <string>

using namespace std;
class TemplateManager {
  public:
    // Return false if the template name already exists.
    bool createTemplate(const string &name, const vector<TemplateEntry> &entries);

    // Look up a template by name.
    Template *getTemplate(const string &name);

    // Check for a duplicate name.
    bool templateExists(const string &name) const;

  private:
    unordered_map<string, Template> templates; // map: name → Template
};

#endif
