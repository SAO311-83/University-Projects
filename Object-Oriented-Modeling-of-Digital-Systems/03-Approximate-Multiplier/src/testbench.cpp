#include <systemc.h>
#include "vam16_multiplier.h"
#include "vam16_multiplier_bfm.h"

SC_MODULE(Testbench) {
    sc_signal<bool> clk, rst;
    sc_signal<bool> startA, readyA;
    sc_signal<sc_uint<16>> opndA, opndB;
    sc_signal<sc_uint<32>> multW;

    VAM16Multiplier* vam16;
    //VAM16Multiplier_BFM* vam16;

    void clk_gen() {
        while (true) {
            clk.write(false);
            wait(5, SC_NS);
            clk.write(true);
            wait(5, SC_NS);
        }
    }

    void stimulus() {
        rst.write(true);
        wait(10, SC_NS);
        rst.write(false);
        wait(10, SC_NS);

        struct Test {
            sc_uint<16> A;
            sc_uint<16> B;
        };

        Test tests[] = {
            {80, 3},
            {4, 3},
            {15, 10},
            {31, 280},
            {0, 123},
            {5, 23},
            {20, 8}
        };

        for (auto& t : tests) {
            opndA.write(t.A);
            opndB.write(t.B);
            startA.write(true);
            wait(10, SC_NS);
            startA.write(false);

            while (!readyA.read()) wait(10, SC_NS);
            sc_uint<16> result = multW.read();
            sc_uint<32> expected = (t.A * t.B) & 0xFFFF; // expected truncated to 16-bit

            std::cout << "[TEST] " << t.A << " * " << t.B
                      << " ≈ " << result << " (expected: " << expected << ")" << std::endl;

            wait(20, SC_NS); // small delay between tests
        }

        sc_stop();
    }

    SC_CTOR(Testbench) {
        vam16 = new VAM16Multiplier("vam16");
        vam16->clk(clk);
        vam16->rst(rst);
        vam16->startA(startA);
        vam16->readyA(readyA);
        vam16->opndA(opndA);
        vam16->opndB(opndB);
        vam16->multW(multW);

        SC_THREAD(clk_gen);
        SC_THREAD(stimulus);
    }

    ~Testbench() {
        delete vam16;
    }
};
