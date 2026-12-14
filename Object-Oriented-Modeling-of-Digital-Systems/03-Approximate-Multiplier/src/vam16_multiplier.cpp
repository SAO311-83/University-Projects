#include "vam16_multiplier.h"
#include <iostream>

int find_msb_index(sc_uint<16> val) {
    for (int i = 15; i >= 0; --i)
        if (val[i] == 1) return i;
    return 0;
}

void VAM16Multiplier::controller() {
    readyA.write(false);
    startB_sig.write(false);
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

            sc_uint<16> tempA = A >> shiftA;
            sc_uint<16> tempB = B >> shiftB;
            sc_uint<8> extractedA = tempA.range(7, 0);
            sc_uint<8> extractedB = tempB.range(7, 0);

            inA_sig.write(extractedA);
            inB_sig.write(extractedB);
            startB_sig.write(true);
            wait();
            startB_sig.write(false);

            do {
                wait();
            } while (!readyB_sig.read());

            wait();
            sc_uint<16> res = outW_sig.read();
            sc_uint<16> final_res = res << (shiftA + shiftB);
            multW.write(final_res);
            readyA.write(true);

            std::cout << "[VAM16 DEBUG] A = " << A << ", shiftA = " << shiftA
                      << ", extractedA = " << extractedA << std::endl;
            std::cout << "[VAM16 DEBUG] B = " << B << ", shiftB = " << shiftB
                      << ", extractedB = " << extractedB << std::endl;
            std::cout << "[VAM16 DEBUG] raw result = " << res
                      << ", shifted = " << final_res << std::endl;
        }

        wait();
    }
}
