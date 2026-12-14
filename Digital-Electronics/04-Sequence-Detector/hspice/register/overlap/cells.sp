* cells.sp

.param L=32n
.param Wn=32n
.param Wp=64n

* Unit Inverter

.SUBCKT INV in out vdd gnd
MIP out in vdd vdd pmos L=L W=Wp
MIN out in gnd gnd nmos L=L W=Wn
.ENDS INV

* Transmission Gate

.SUBCKT TG in out en enb vdd gnd
MTGN out enb  in gnd nmos L=L W=Wn
MTGP out en   in vdd pmos L=L W=Wp
.ENDS TG

* 1-bit TG-based Register

.SUBCKT REG1B_TG d clk clkb q vdd gnd
* Master latch transparent when clk=0
XTG1  d   x1   clk  clkb vdd gnd TG
C1    x1  gnd  10f
XINV1 x1  x1b  vdd gnd INV

* Slave latch transparent when clk=1
XTG2  x1b x2   clkb clk  vdd gnd TG
C2    x2  gnd  10f
XINV2 x2  q    vdd gnd INV
.ENDS REG1B_TG
