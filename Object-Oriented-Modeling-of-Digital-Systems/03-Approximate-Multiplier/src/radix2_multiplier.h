#ifndef RADIX2_MULTIPLIER_H
#define RADIX2_MULTIPLIER_H

#include <systemc.h>

SC_MODULE(Radix2Multiplier) {
    sc_in<bool> clk, rst;
    sc_in<bool> startB;
    sc_out<bool> readyB;

    sc_in<sc_uint<8>> inA, inB;
    sc_out<sc_uint<16>> outW;

    sc_signal<sc_uint<8>> multiplicand, multiplier;
    sc_signal<sc_uint<16>> product;
    sc_signal<sc_uint<4>> count;
    sc_signal<bool> busy;

    void process();

    SC_CTOR(Radix2Multiplier) {
        SC_METHOD(process);
        sensitive << clk.pos();
        async_reset_signal_is(rst, true);
    }
};

#endif
