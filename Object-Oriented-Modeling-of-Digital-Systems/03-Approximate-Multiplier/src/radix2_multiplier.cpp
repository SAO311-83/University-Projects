#include "radix2_multiplier.h"


void Radix2Multiplier::process() {
    if (rst.read()) {
        product = 0;
        count = 0;
        busy = false;
        readyB.write(false);
    } else {
        if (startB.read() && !busy.read()) {
            multiplicand = inA.read();
            multiplier = inB.read();
            product = 0;
            count = 8;
            busy = true;
            readyB.write(false);
        } else if (busy.read()) {
            if (count.read() == 0) {
                outW.write(product.read());
                readyB.write(true);
                busy = false;
            } else {
                if (multiplier.read() & 1)
                    product = product.read() + multiplicand.read();
                multiplier = multiplier.read() >> 1;
                multiplicand = multiplicand.read() << 1;
                count = count.read() - 1;
            }
        }
    }
}

/*
void Radix2Multiplier::process() {
    if (rst.read()) {
        product = 0;
        count = 0;
        busy = false;
        readyB.write(false);
    } else {
        if (startB.read() && !busy.read()) {
            multiplicand = inA.read();
            multiplier = inB.read();
            product = 0;
            count = 8;
            busy = true;
            readyB.write(false);
        } else if (busy.read()) {
            if (multiplier.read() & 1)
                product = product.read() + multiplicand.read();
            multiplier = multiplier.read() >> 1;
            multiplicand = multiplicand.read() << 1;
            count = count.read() - 1;

            if (count.read() == 1) {
                outW.write(product.read());
                readyB.write(true);
                busy = false;
            }
        }
    }
}
*/
