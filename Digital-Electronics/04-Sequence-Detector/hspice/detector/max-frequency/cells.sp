* cells.sp

.param L=32n
.param Wn=32n
.param Wn2=64n
.param Wp=64n
.param Wp2=128n
.param Wp3=192n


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


* 2-input NOR2 (static CMOS)
.SUBCKT NOR2 a b out vdd gnd

MP1 out a n1  vdd pmos L=L W=Wp2
MP2 n1  b vdd vdd pmos L=L W=Wp2

MN1 out a gnd gnd nmos L=L W=Wn
MN2 out b gnd gnd nmos L=L W=Wn
.ENDS NOR2


* 2-input NAND2 (static CMOS)
.SUBCKT NAND2 a b out vdd gnd

MP1 out a vdd  vdd pmos L=L W=Wp2
MP2 out b vdd vdd pmos L=L W=Wp2

MN1 out a n1 gnd nmos L=L W=Wn
MN2 n1 b gnd gnd nmos L=L W=Wn
.ENDS NAND2


* 1-bit TG-based Register

.SUBCKT REG1B_TG d reset clk clkb q vdd gnd
* Master latch transparent when clk=0
XTG1  d   x1   clk  clkb vdd gnd TG
C1    x1  gnd  0.1f
XNANDG x1 reset  x1bR  vdd gnd NAND2

* Slave latch transparent when clk=1
XTG2  x1bR x2   clkb clk  vdd gnd TG
C2    x2  gnd  0.1f
XINV  x2  q vdd gnd INV
.ENDS REG1B_TG


.SUBCKT combPart j Ps0 Ps1 Ns0 Ns1 w vdd gnd
***** inv of inputs *****

XinvG1 Ps0 Ps0b vdd 0 INV
XinvG2 Ps1 Ps1b vdd 0 INV
XinvG3 j jb vdd 0 INV

***** calc W *****
XnorG Ps0b Ps1b w vdd 0 NOR2

***** calc Ns0 *****
XinvNs0 jb Ns0 vdd 0 INV

***** calc Ns1 *****
*PUN
MP1 n1  Ps0     vdd vdd pmos L=L W=Wp3
MP2 n2  jb      n1  vdd pmos L=L W=Wp3
MP3 Ns1 Ps1b    n2  vdd pmos L=L W=Wp3
MP4 n3  j       vdd vdd pmos L=L W=Wp2
MP5 Ns1 Ps0b    n3  vdd pmos L=L W=Wp2
*PDN
MN1 Ns1 j       x1  gnd nmos L=L W=Wn2
MN2 Ns1 Ps0b    x1  gnd nmos L=L W=Wn2
MN3 x1 Ps0  gnd  gnd nmos L=L W=Wn2
MN4 x1 Ps1b gnd  gnd nmos L=L W=Wn2
MN5 x1 jb   gnd  gnd nmos L=L W=Wn2

.ENDS combPart


.SUBCKT fullCRK j reset clk w vdd gnd

XINVclk clk clkb vdd gnd INV

XCOMINST j Ps0 Ps1 Ns0 Ns1 w vdd gnd combPart

XregNs0 Ns0 reset clk clkb Ps0 vdd gnd REG1B_TG
XregNs1 Ns1 reset clk clkb Ps1 vdd gnd REG1B_TG

.ENDS fullCRK
