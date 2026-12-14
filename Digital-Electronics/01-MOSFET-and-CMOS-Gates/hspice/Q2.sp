Q3-Inverter
.lib	'mm018.l'	180nm
***********Inverter Gate***********
M1	Vx	A	0	0	NMOS	L=180n	W=0.3u
M2	Vout	B	Vx	0	NMOS	L=180n	W=0.3u
M3	Vout	A	Vdd	Vdd	PMOS	L=180n	W=0.3u
M4	Vout	B   Vdd	Vdd	PMOS	L=180n	W=0.3u
Vsupply	Vdd	0	1.2
VA	A	0	PULSE	0	1.2	0	0.5n	0.5n	40n	80n
VB	B	0	PULSE	0	1.2	10n	0.5n	0.5n	20n	40n
***********Simulation***********
.op
.tran 1n 160n
.OPTIONS post=2
.end
