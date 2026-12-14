#include <systemc.h>
#include "testbench.cpp"

int sc_main(int argc, char* argv[]) {
    Testbench tb("tb");
    sc_start();
    return 0;
}
