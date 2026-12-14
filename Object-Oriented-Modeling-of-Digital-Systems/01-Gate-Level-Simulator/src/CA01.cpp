#include <iostream>
#include <fstream>
#include <sstream>
#include <map>
#include <vector>
#include <string>
#include <algorithm>

using namespace std;

class Wire {
public:
    char state = 'X';
    Wire() = default;
    explicit Wire(char s) : state(s) {}
    void set(char s) { state = s; }
    char get() const { return state; }
};

class Gate {
public:
    Wire *input1, *input2, *output;
public:
    int delay = 1;
    int lastUpdate = 0;
    char prevOutput = 'X';
    bool updated = false;

    Gate(Wire* a, Wire* b, Wire* out) : input1(a), input2(b), output(out) {}
    virtual ~Gate() = default;
    virtual string type() const = 0;
    virtual void evaluate() = 0;
};

class AndGate : public Gate {
public:
    AndGate(Wire* a, Wire* b, Wire* out, int d) : Gate(a, b, out) { delay = d; }

    void evaluate() override {
        updated = true;
        if (input1->get() == '0' || input2->get() == '0') output->set('0');
        else if (input1->get() == '1' && input2->get() == '1') output->set('1');
        else output->set('X');

        if (prevOutput == output->get()) updated = false;
        prevOutput = output->get();
    }

    string type() const override { return "AND"; }
};

class OrGate : public Gate {
public:
    OrGate(Wire* a, Wire* b, Wire* out, int d) : Gate(a, b, out) { delay = d; }

    void evaluate() override {
        updated = true;
        if (input1->get() == '1' || input2->get() == '1') output->set('1');
        else if (input1->get() == '0' && input2->get() == '0') output->set('0');
        else output->set('X');

        if (prevOutput == output->get()) updated = false;
        prevOutput = output->get();
    }

    string type() const override { return "OR"; }
};

class XorGate : public Gate {
public:
    XorGate(Wire* a, Wire* b, Wire* out, int d) : Gate(a, b, out) { delay = d; }

    void evaluate() override {
        updated = true;
        if (input1->get() == input2->get()) output->set('0');
        else if ((input1->get() == '1' && input2->get() == '0') || (input1->get() == '0' && input2->get() == '1')) output->set('1');
        else output->set('X');

        if (prevOutput == output->get()) updated = false;
        prevOutput = output->get();
    }

    string type() const override { return "XOR"; }
};

vector<Gate*> buildCircuitFromVerilog(const string& fileName, map<string, Wire*>& wires, int& maxGateDelay, vector<string>& outputNames) {
    vector<Gate*> circuit;
    ifstream file(fileName);
    string line;

    if (!file) {
        cerr << "Cannot open Verilog file.\n";
        return circuit;
    }

    while (getline(file, line)) {
        line.erase(remove_if(line.begin(), line.end(), ::isspace), line.end());
        if (line.empty() || line.rfind("//", 0) == 0 || line.find("endmodule") != string::npos)
            continue;

        if (line.find("module") == 0) {
            size_t pos = line.find("output");
            size_t end = line.find(")", pos);
            string outList = line.substr(pos + 6, end - pos - 6);
            replace(outList.begin(), outList.end(), ',', ' ');
            stringstream ss(outList);
            string w;
            while (ss >> w) outputNames.push_back(w);
            continue;
        }

        string kind;
        if (line.find("and") == 0) kind = "and";
        else if (line.find("or") == 0) kind = "or";
        else if (line.find("xor") == 0) kind = "xor";
        else continue;

        int d = stoi(line.substr(line.find("#(") + 2, line.find(")") - line.find("#(") - 2));
        maxGateDelay = max(maxGateDelay, d);

        size_t argsStart = line.find("(", line.find(")") + 1);
        size_t argsEnd = line.find(")", argsStart);
        string args = line.substr(argsStart + 1, argsEnd - argsStart - 1);
        replace(args.begin(), args.end(), ',', ' ');

        stringstream ss(args);
        string out, in1, in2;
        ss >> out >> in1 >> in2;

        for (const auto& name : {out, in1, in2})
            if (!wires.count(name)) wires[name] = new Wire();

        if (kind == "and")
            circuit.push_back(new AndGate(wires[in1], wires[in2], wires[out], d));
        else if (kind == "or")
            circuit.push_back(new OrGate(wires[in1], wires[in2], wires[out], d));
        else
            circuit.push_back(new XorGate(wires[in1], wires[in2], wires[out], d));
    }
    return circuit;
}

void loadInputs(const string& fileName, map<string, Wire*>& wires) {
    ifstream file(fileName);
    if (!file) {
        cerr << "Cannot open input file.\n";
        return;
    }

    string wName;
    char val;
    while (file >> wName >> val) {
        if (wires.count(wName))
            wires[wName]->set(val);
        else
            cerr << "Warning: Wire \"" << wName << "\" not found.\n";
    }
}

void runSimulation(vector<Gate*>& circuit, map<string, Wire*>& wires, int maxDelay, const vector<string>& outputs) {
    int time = 0, lastUpdate = 0;
    map<Wire*, int> lastChange;
    for (const auto& [_, w] : wires)
        lastChange[w] = 0;

    bool changed;
    do {
        time++;
        changed = false;
        for (auto* g : circuit) {
            if ((time - g->lastUpdate) >= g->delay) {
                if ((time - lastChange[g->input1] >= g->delay) && (time - lastChange[g->input2] >= g->delay)) {
                    g->evaluate();
                    g->lastUpdate = time;
                    if (g->updated) {
                        lastChange[g->output] = time;
                        changed = true;
                        lastUpdate = time;
                    }
                }
            }
        }

        cout << "Time: " << time << " -> " << endl << "            ";
        for (const auto& name : outputs)
            cout << name << " = " << wires[name]->get() << " ";
        cout << endl;

    } while (changed || (time - lastUpdate <= maxDelay));
}

int main() {
    map<string, Wire*> circuitWires;
    vector<Gate*> circuitElements;
    vector<string> outputSignals;
    int highestDelay = 0;

    circuitElements = buildCircuitFromVerilog("ver.v", circuitWires, highestDelay, outputSignals);
    loadInputs("inputs.txt", circuitWires);
    runSimulation(circuitElements, circuitWires, highestDelay, outputSignals);

    cout << "\nFinal Values:\n";
    for (const auto& name : outputSignals)
        cout << name << ": " << circuitWires[name]->get() << endl;

    for (auto* g : circuitElements) delete g;
    for (auto& [_, w] : circuitWires) delete w;

    return 0;
}
