#include "vam16_multiplier_bfm.h"

void VAM16Multiplier_BFM::bfm_process() {
    readyA.write(false);
    wait();

    while (true) {
        if (startA.read()) {
            readyA.write(false);

            sc_uint<16> A = opndA.read();
            sc_uint<16> B = opndB.read();

            int msbA = find_msb_index(A);
            int msbB = find_msb_index(B);

            sc_uint<4> shiftA = (msbA >= 8) ? (msbA - 7) : 0;
            sc_uint<4> shiftB = (msbB >= 8) ? (msbB - 7) : 0;

            sc_uint<8> extractedA = (A >> shiftA) & 0xFF;
            sc_uint<8> extractedB = (B >> shiftB) & 0xFF;

            sc_uint<16> result = extractedA * extractedB;
            sc_uint<32> final_result = (sc_uint<32>)result << (shiftA + shiftB);

            wait(8);

            multW.write(final_result);
            readyA.write(true);
        }

        wait();
    }
}
