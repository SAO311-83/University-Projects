Q3-DynamicCmos 4inputNand
.lib '32nm_bulk.l' tt

.param VDD = 1.0
.param L = 32n
.param Wn = 160n
.param Wp_pre = 64n

VDD vdd 0 DC 1

M0 out  CLK vdd vdd PMOS L=L W=Wp_pre
M1 out  A   X1  0   NMOS L=L W=Wn
M2 X1   B   X2  0   NMOS L=L W=Wn
M3 X2   C   X3  0   NMOS L=L W=Wn
M4 X3   D   X4  0   NMOS L=L W=Wn
M5 X4   CLK 0   0   NMOS L=L w=Wn

VCLK CLK 0 PULSE(0 1 0 1p 1p 1n 2n)
VA A 0 PULSE(0 VDD 0 1p 1p 1n 2n)
VB B 0 PULSE(0 VDD 0 1p 1p 2n 4n)
VC C 0 PULSE(0 VDD 0 1p 1p 4n 8n)
VD D 0 PULSE(0 VDD 0 1p 1p 8n 16n)
.measure	tran	tpLH_D	trig	V(CLK)	val=0.5	fall=1	targ	V(out)    val=0.5	rise=1
.measure	tran	tpHL_D	trig	V(CLK)	val=0.5	rise=1	targ	V(out)    val=0.5	fall=1

.tran 0.1p 20n
.option post=2
.end
