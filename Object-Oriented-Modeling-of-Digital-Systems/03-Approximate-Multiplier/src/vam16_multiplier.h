#ifndef VAM16_MULTIPLIER_H
#define VAM16_MULTIPLIER_H

#include <systemc.h>
#include "radix2_multiplier.h"

SC_MODULE(VAM16Multiplier) {
    sc_in<bool> clk, rst;
    sc_in<bool> startA;
    sc_out<bool> readyA;

    sc_in<sc_uint<16>> opndA, opndB;
    sc_out<sc_uint<32>> multW;

    sc_signal<bool> startB_sig, readyB_sig;
    sc_signal<sc_uint<8>> inA_sig, inB_sig;
    sc_signal<sc_uint<32>> outW_sig;

    Radix2Multiplier* base_multiplier;

    void controller();

    SC_CTOR(VAM16Multiplier) {
        base_multiplier = new Radix2Multiplier("base_multiplier");
        base_multiplier->clk(clk);
        base_multiplier->rst(rst);
        base_multiplier->startB(startB_sig);
        base_multiplier->readyB(readyB_sig);
        base_multiplier->inA(inA_sig);
        base_multiplier->inB(inB_sig);
        base_multiplier->outW(outW_sig);

        SC_CTHREAD(controller, clk.pos());
        async_reset_signal_is(rst, true);
    }

    ~VAM16Multiplier() {
        delete base_multiplier;
    }
};

#endif
