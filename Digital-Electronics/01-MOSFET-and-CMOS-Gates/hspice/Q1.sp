* Q1
.lib "mm018.l" 180nm

.model myNMOS NMOS (LEVEL=1 VTO=0.132 KP=90.9e-6 LAMBDA=0.325)

M1 drain gate 0 0 NMOS W=3u L=180n
M2 drain gate 0 0 myNMOS W=3u L=180n

* Sources
Vd  drain 0 DC 0
Vg  gate  0 DC 0.4

* Sweep VDS from 0 to 1.2 V with 10 mV step
.DC Vd 0 1.2 0.01

.print DC V(drain) V(gate) ID(M1) ID(M2)

.alter VG_0p6
Vg gate 0 DC 0.6

.alter VG_0p8
Vg gate 0 DC 0.8

.alter VG_1p0
Vg gate 0 DC 1.0

.option post=2
.end
