#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <queue>

using namespace std;

// ----------------------------------- ENUMS & DEFINITIONS ----------------------------------

enum Value { ZERO = 0, ONE = 1, UNDEFINED = -1 };

// ----------------------------------- CLASS FORWARD DECLARATIONS ---------------------------

class Gate;

// ----------------------------------- CLASS WIRE -------------------------------------------

class Wire {
public:
    string name;
    Value value = UNDEFINED;
    vector<Gate*> drivers;
    vector<Gate*> loads;

    Wire(const string& n) : name(n) {}

    void setValue(Value v) {
        value = v;
    }

    void addDriver(Gate* g) {
        drivers.push_back(g);
    }

    void addLoad(Gate* g) {
        loads.push_back(g);
    }

    void reset() {
        value = UNDEFINED;
    }
};

// ----------------------------------- CLASS GATE -------------------------------------------

class Gate {
public:
    string name;
    int delay;
    vector<Wire*> inputs;
    Wire* output;

    Gate(const string& n, int d) : name(n), delay(d), output(nullptr) {}

    virtual Value evaluate() = 0;
    virtual string getType() = 0;

    void connectInput(Wire* w) {
        inputs.push_back(w);
        w->addLoad(this);
    }

    void connectOutput(Wire* w) {
        output = w;
        w->addDriver(this);
    }

    virtual ~Gate() {}
};

// ----------------------------------- GATE TYPES -------------------------------------------

class AndGate : public Gate {
public:
    AndGate(const string& n, int d) : Gate(n, d) {}

    Value evaluate() override {
        for (auto in : inputs) {
            if (in->value == ZERO) return ZERO;
            if (in->value == UNDEFINED) return UNDEFINED;
        }
        return ONE;
    }

    string getType() override { return "AND"; }
};

class OrGate : public Gate {
public:
    OrGate(const string& n, int d) : Gate(n, d) {}

    Value evaluate() override {
        for (auto in : inputs) {
            if (in->value == ONE) return ONE;
            if (in->value == UNDEFINED) return UNDEFINED;
        }
        return ZERO;
    }

    string getType() override { return "OR"; }
};

class NotGate : public Gate {
public:
    NotGate(const string& n, int d) : Gate(n, d) {}

    Value evaluate() override {
        if (inputs[0]->value == UNDEFINED) return UNDEFINED;
        return (inputs[0]->value == ONE) ? ZERO : ONE;
    }

    string getType() override { return "NOT"; }
};

class NandGate : public Gate {
public:
    NandGate(const string& n, int d) : Gate(n, d) {}

    Value evaluate() override {
        for (auto in : inputs) {
            if (in->value == ZERO) return ONE;
            if (in->value == UNDEFINED) return UNDEFINED;
        }
        return ZERO;
    }

    string getType() override { return "NAND"; }
};

class NorGate : public Gate {
public:
    NorGate(const string& n, int d) : Gate(n, d) {}

    Value evaluate() override {
        for (auto in : inputs) {
            if (in->value == ONE) return ZERO;
            if (in->value == UNDEFINED) return UNDEFINED;
        }
        return ONE;
    }

    string getType() override { return "NOR"; }
};

class XorGate : public Gate {
public:
    XorGate(const string& n, int d) : Gate(n, d) {}

    Value evaluate() override {
        int ones = 0;
        for (auto in : inputs) {
            if (in->value == UNDEFINED) return UNDEFINED;
            if (in->value == ONE) ones++;
        }
        return (ones % 2 == 1) ? ONE : ZERO;
    }

    string getType() override { return "XOR"; }
};

// ----------------------------------- CLASS EVENT ------------------------------------------

struct Event {
    int time;
    Wire* wire;
    Value value;

    Event(int t, Wire* w, Value v) : time(t), wire(w), value(v) {}

    bool operator<(const Event& e) const {
        return time > e.time;  // smallest time has highest priority
    }
};

// ----------------------------------- CLASS SIMULATOR --------------------------------------

class Simulator {
private:
    int currentTime = 0;
    priority_queue<Event> eventQueue;

public:
    map<string, Wire*> wires;
    vector<Gate*> gates;

    Wire* getOrCreateWire(const string& name) {
        if (wires.find(name) == wires.end()) {
            wires[name] = new Wire(name);
        }
        return wires[name];
    }

    void addGate(Gate* g) {
        gates.push_back(g);
    }

    void scheduleEvent(int time, Wire* wire, Value value) {
        if (wire->value != value) {
            eventQueue.emplace(time, wire, value);
        }
    }

    void run() {
        while (!eventQueue.empty()) {
            Event e = eventQueue.top();
            eventQueue.pop();
            currentTime = e.time;

            // Update signal value
            if (e.wire->value == e.value) continue;

            e.wire->setValue(e.value);

            // Notify connected gates
            for (auto gate : e.wire->loads) {
                Value outVal = gate->evaluate();
                scheduleEvent(currentTime + gate->delay, gate->output, outVal);
            }
        }
    }

    void reset() {
        while (!eventQueue.empty()) eventQueue.pop();
        currentTime = 0;
        for (auto& pair : wires)
            pair.second->reset();
    }
};

// ----------------------------------- MAIN -------------------------------------------------

int main() {
    Simulator sim;

    // Build the circuit A AND B -> OUT by hand.
    Wire* a = sim.getOrCreateWire("A");
    Wire* b = sim.getOrCreateWire("B");
    Wire* out = sim.getOrCreateWire("OUT");

    AndGate* g1 = new AndGate("G1", 2);
    g1->connectInput(a);
    g1->connectInput(b);
    g1->connectOutput(out);
    sim.addGate(g1);

    // Set the inputs and schedule the events.
    sim.scheduleEvent(0, a, ONE);
    sim.scheduleEvent(0, b, ZERO);

    // Run the simulation.
    sim.run();

    cout << "OUT = " << out->value << endl;  // The expected output is zero.

    // Free memory. The full project needs complete memory management.
    delete g1;
    for (auto& pair : sim.wires) delete pair.second;

    return 0;
}
