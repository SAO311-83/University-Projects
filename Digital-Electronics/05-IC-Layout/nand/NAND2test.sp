
.inc '0.5micron.lib'	0.5um
Cpar1 Out 0 C=181.674f
Cpar2 2 0 C=79.848f
Cpar3 GND 0 C=217.242f
Cpar4 VDD 0 C=258.363f

M1 Out A VDD VDD PMOS L=3u W=9u AD=72p PD=25u AS=72p PS=34u
M2 VDD B Out VDD PMOS L=3u W=9u AD=72p PD=34u AS=72p PS=25u
M3 2 A GND GND NMOS L=3u W=9u AD=72p PD=25u AS=72p PS=34u
M4 Out B 2 GND NMOS L=3u W=9u AD=72p PD=34u AS=72p PS=25u

.param vdd = 1.0
Vvdd VDD 0 vdd
Vd1 A 0 PULSE(0 vdd 0 0 0 2u 4u)
Vd2 B 0 PULSE(0 vdd 0 0 0 4u 8u)

.tran 0.1n 10u

.probe v(B) v(A) v(Out) v(VDD)
.option post=2
.op
.END
