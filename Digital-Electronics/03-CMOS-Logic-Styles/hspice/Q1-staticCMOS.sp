Q1-static CMOS

.lib	'32nm_bulk.l'	tt


.param VDD = 1.0
.param L = 32n
.param Wn = 96n
.param Wp2 = 64n
.param Wp4 = 128n

VDD vdd 0 DC VDD

M1 X3 A 0   0 NMOS L=L W=Wn
M2 X3 B 0   0 NMOS L=L W=Wn
M3 X2 C X3  0 NMOS L=L W=Wn
M4 Y  D X2  0 NMOS L=L W=Wn

M5 X1   A   vdd vdd PMOS L=L W=Wp4
M6 Y    B   X1  vdd PMOS L=L W=Wp4
M7 Y    C   vdd vdd PMOS L=L W=Wp2
M8 Y    D   vdd vdd PMOS L=L W=Wp2

VA A 0 PULSE(0 VDD 0 50p 50p 1n 2n)
VB B 0 PULSE(0 VDD 0 50p 50p 2n 4n)
VC C 0 PULSE(0 VDD 0 50p 50p 4n 8n)
VD D 0 PULSE(0 VDD 0 50p 50p 8n 16n)

*.measure	tran	tpLH_D	trig	V(A)	td=2.5n	val=0.5	fall=1	targ	V(Y)	td=2.5n	val=0.5	rise=1
*.measure	tran	tpHL_D	trig	V(A)	td=15n	    val=0.5	rise=1	targ	V(Y)	td=15n	val=0.5	fall=1
*.measure tran avg_power AVG PAR('V(VDD)*-I(VDD)') FROM=0 TO=2000n

.measure tran StaticPower  AVG PAR('V(VDD)*-I(VDD)') FROM=160.2n TO=160.8n


.op
.tran 1p 2000n
.option post = 2
.end
