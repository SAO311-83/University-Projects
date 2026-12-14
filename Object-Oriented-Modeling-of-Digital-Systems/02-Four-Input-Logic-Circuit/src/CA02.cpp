#include <iostream>
#include <string>
#include <vector>
#include <fstream>

using namespace std;

class wire {
public:
    char value;
    wire(char c) : value(c) {}
    wire() {}
    void put(char a) { value = a; }
    void get(char& a) { a = value; }
};

class gates {
public:
    wire* i1;
    wire* i2;
    wire* o1;
    int lastChanged;
    char lastValue;

    gates(wire& a, wire& w) : i1(&a), o1(&w), lastChanged(1), lastValue('x') {}
    gates(wire& a, wire& b, wire& w) : i1(&a), i2(&b), o1(&w), lastChanged(1), lastValue('x') {}
    ~gates() {};
    virtual void ev1() {}
};

class AndGate : public gates {
public:
    AndGate(wire& a, wire& b, wire& w) : gates(a, b, w) {}
    void ev1() override {
        char a = i1->value;
        char b = i2->value;
        char result;
        if(a == '1' && b == '1')
            result = '1';
        else if (a == '0' || b == '0')
            result = '0';
        else
            result = 'x';
        lastChanged = (o1->value != result);
        o1->value = result;
    }
};

class OrGate : public gates {
public:
    OrGate(wire& a, wire& b, wire& w) : gates(a, b, w) {}
    void ev1() override {
        char a = i1->value;
        char b = i2->value;
        char result;
        if(a == '1' || b == '1')
            result = '1';
        else if (a == '0' && b == '0')
            result = '0';
        else
            result = 'x';
        lastChanged = (o1->value != result);
        o1->value = result;
    }
};

class XorGate : public gates {
public:
    XorGate(wire& a, wire& b, wire& w) : gates(a, b, w) {}
    void ev1() override {
        char a = i1->value;
        char b = i2->value;
        char result;
        if((a == '1' && b == '0') || (a == '0' && b == '1'))
            result = '1';
        else if ((a == '1' && b == '1') || (a == '0' && b == '0'))
            result = '0';
        else
            result = 'x';
        lastChanged = (o1->value != result);
        o1->value = result;
    }
};

class Circuit {

public:
    wire *i1, *i2, *i3, *i4, *o1;
    wire w1, w2, w3, w4;
    wire i11, i22, i33, i44, o11;

    XorGate *xor1;
    OrGate *or1, *or2;
    AndGate *and1, *and2;

    Circuit();
    Circuit(wire& a, wire& b, wire& c, wire& d, wire& o) :
            i1(&a), i2(&b), i3(&c), i4(&d), o1(&o) , w1('x'), w2('X') , w3('X') , w4('X') {
                xor1 = new XorGate(i33, i44, w2);
                and1 = new AndGate(i11, i33, w1);
                and2 = new AndGate(i22, i44, w3);
                or1 = new OrGate(w1, w2, w4);
                or2 = new OrGate(w3, w4, o11);
            }
    void evl() {
        i11 = *i1;
        i22 = *i2;
        i33 = *i3;
        i44 = *i4;
        bool changed;
        do {
            changed = false;
            xor1->ev1();
            if (xor1->lastChanged)
                    changed = true;
            and1->ev1();
            if (and1->lastChanged)
                    changed = true;
            and2->ev1();
            if (and2->lastChanged)
                    changed = true;
            or1->ev1();
            if (or1->lastChanged)
                    changed = true;
            or2->ev1();
            if (or2->lastChanged)
                    changed = true;
        } while (changed);
        *o1 = o11;
    }
};

int main() {
    string a;
    ifstream finp ("input.txt");
    finp >> a;

    wire *A = new wire(a[0]);
    wire *B = new wire(a[1]);
    wire *C = new wire(a[2]);
    wire *D = new wire(a[3]);

    wire* W0 = new wire('X');

    Circuit circuit(*A, *B, *C, *D, *W0);
    circuit.evl();

    cout << W0->value << endl;


    return 0;
}
