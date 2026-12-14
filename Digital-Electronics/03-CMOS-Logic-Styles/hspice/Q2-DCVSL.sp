Q2-DCVSL

.lib	'32nm_bulk.l'	tt

.param VDD = 1.0
.param L = 32n
.param Wn3 = 96n
.param Wn2 = 64n
.param Wn = 32n
.param Wp2 = 64n

VDD VDD 0 DC VDD

M1	A-NOT	A	0	0	NMOS	L=L	W=Wn
M2	A-NOT	A	VDD	VDD	PMOS	L=L	W=Wp2
M3	B-NOT	B	0	0	NMOS	L=L	W=Wn
M4	B-NOT	B	VDD	VDD	PMOS	L=L	W=Wp2
M5	C-NOT	C	0	0	NMOS	L=L	W=Wn
M6	C-NOT	C	VDD	VDD	PMOS	L=L	W=Wp2
M7	D-NOT	D	0	0	NMOS	L=L	W=Wn
M8	D-NOT	D	VDD	VDD	PMOS	L=L	W=Wp2

M9	X3	    A	    0	0	NMOS	L=L	W=Wn3
M10	X3	    B	    0	0	NMOS	L=L	W=Wn3
M11	X2	    C	    X3	0	NMOS	L=L	W=Wn3
M12	Y	    D	    X2	0	NMOS	L=L	W=Wn3
M13	Y-NOT	D-NOT	0	0	NMOS	L=L	W=Wn
M14	Y-NOT	C-NOT	0	0	NMOS	L=L	W=Wn
M15	Y-NOT	A-NOT	X1	0	NMOS	L=L	W=Wn2
M16	X1	    B-NOT	0	0	NMOS	L=L	W=Wn2
M17	Y-NOT	Y	    VDD	VDD	PMOS	L=L	W=Wp2
M18	Y	    Y-NOT	VDD	VDD	PMOS	L=L	W=Wp2

* Input Sources
VA A 0 PULSE(0 VDD 0 50p 50p 1n 2n)
VB B 0 PULSE(0 VDD 0 50p 50p 2n 4n)
VC C 0 PULSE(0 VDD 0 50p 50p 4n 8n)
VD D 0 PULSE(0 VDD 0 50p 50p 8n 16n)


*.measure	tran	tpLH_D	trig	V(A)	td=2.5n	val=0.5	fall=1	targ	V(Y)	td=2.5n	val=0.5	rise=1*
*.measure	tran	tpHL_D	trig	V(A)	td=15n	    val=0.5	rise=1	targ	V(Y)	td=15n	val=0.5	fall=1*
*.measure tran avg_power AVG PAR('V(VDD)*-I(VDD)') FROM=0 TO=2000n
.measure tran StaticPower  AVG PAR('V(VDD)*-I(VDD)') FROM=160.2n TO=160.8n

.op
.tran 1p 2000n
.option post = 2
.end
