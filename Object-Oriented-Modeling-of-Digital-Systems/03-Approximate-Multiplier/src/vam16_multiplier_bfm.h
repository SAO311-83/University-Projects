#ifndef VAM16_MULTIPLIER_BFM_H
#define VAM16_MULTIPLIER_BFM_H

#include <systemc.h>

SC_MODULE(VAM16Multiplier_BFM) {
    sc_in<bool> clk, rst;
    sc_in<bool> startA;
    sc_out<bool> readyA;

    sc_in<sc_uint<16>> opndA, opndB;
    sc_out<sc_uint<32>> multW;

    void bfm_process();

    SC_CTOR(VAM16Multiplier_BFM) {
        SC_CTHREAD(bfm_process, clk.pos());
        async_reset_signal_is(rst, true);
    }

    int find_msb_index(sc_uint<16> val) {
        for (int i = 15; i >= 0; --i)
            if (val[i] == 1) return i;
        return 0;
    }
};

#endif
