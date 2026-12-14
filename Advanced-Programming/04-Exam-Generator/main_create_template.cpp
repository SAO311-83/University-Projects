#include "TemplateManager.h"
#include <iostream>
#include <sstream>
#include <vector>

std::vector<TemplateEntry> parseTemplateArgs(const std::vector<std::string> &args) {
    std::vector<TemplateEntry> entries;

    for (const auto &arg : args) {
        std::stringstream ss(arg);
        std::string subject, difficulty, countStr;

        std::getline(ss, subject, ':');
        std::getline(ss, difficulty, ':');
        std::getline(ss, countStr);

        int count = std::stoi(countStr);
        entries.push_back({subject, difficulty, count});
    }

    return entries;
}

int main() {
    TemplateManager manager;

    std::string templateName = "Saturday mornings";
    std::vector<std::string> args = {"Maths:easy:2", "Physics:hard:3"};

    auto entries = parseTemplateArgs(args);

    // Create the first template.
    if (manager.createTemplate(templateName, entries)) {
        std::cout << "Template '" << templateName << "' was created successfully.\n";
    } else {
        std::cout << "Duplicate name: '" << templateName << "'\n";
    }

    // A duplicate template name should fail.
    if (!manager.createTemplate(templateName, entries)) {
        std::cout << "Duplicate name: '" << templateName << "'\n";
    }

    return 0;
}
