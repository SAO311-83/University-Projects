*******************************************************
* Q2 - OAI21 GATE  (Clean + Multiple Transitions Test)
*******************************************************

*************** LIBRARY ***************
.lib 'mm018.l' TT

*************** PARAMETERS ***************
.param Lch = 180n
.param Wn  = 220n
.param Wp  = 440n
.param vdd = 1.8

*************** TRANSISTOR NETWORK ***************

M1 n1 A 0 0 NMOS L='Lch' W='Wn'
M2 n1 B 0 0 NMOS L='Lch' W='Wn'
M3 out C n1 0 NMOS L='Lch' W='Wn'

M4 n2 A VDD VDD PMOS L='Lch' W='Wp'
M5 out B n2 VDD PMOS L='Lch' W='Wp'
M6 out C VDD VDD PMOS L='Lch' W='Wp'

*************** SUPPLY ***************
VDD VDD 0 1.8

*************** INPUT SIGNALS ***************
*  Multiple transitions chosen to let you clearly see delay
*  Each input toggles several times, with 0.1n edges


*************** INPUT SIGNALS ***************
* Smooth ramps (~1ns) with intermediate points

* ----- Input A -----
* Replaced edges to enforce:
*  - 26–27ns:  a: 0->1 while B=0, C=1
*  - 48–49ns:  a: 1->0 while B=0, C=1
VA A 0 PWL(
+   0n     0
+   4n     0
+   4.2n   0.3
+   4.5n   0.9
+   4.8n   1.5
+   5n     1.8
+   19n    1.8
+   19.2n  1.5
+   19.5n  0.9
+   19.8n  0.3
+   20n    0
+   26n    0
+   26.2n  0.3
+   26.5n  0.9
+   26.8n  1.5
+   27n    1.8
+   48n    1.8
+   48.2n  1.5
+   48.5n  0.9
+   48.8n  0.3
+   49n    0
+   80n    0
)

* ----- Input B -----
VB B 0 PWL(
+   0n     0
+   9n     0
+   9.2n   0.3
+   9.5n   0.9
+   9.8n   1.5
+   10n    1.8
+   24n    1.8
+   24.2n  1.5
+   24.5n  0.9
+   24.8n  0.3
+   25n    0
+   49n    0
+   49.2n  0.3
+   49.5n  0.9
+   49.8n  1.5
+   50n    1.8
+   64n    1.8
+   64.2n  1.5
+   64.5n  0.9
+   64.8n  0.3
+   65n    0
+   80n    0
)

* ----- Input C (with 111→110 glitch right after 15ns) -----
VC C 0 PWL(
+   0n     0
+   14n    0
+   14.2n  0.3
+   14.5n  0.9
+   14.8n  1.5
+   15n    1.8
+   16n    1.8
+   16.2n  1.5
+   16.5n  0.9
+   16.8n  0.3
+   17n    0
+   18n    0
+   18.2n  0.3
+   18.5n  0.9
+   18.8n  1.5
+   19n    1.8
+   29n    1.8
+   29.2n  1.5
+   29.5n  0.9
+   29.8n  0.3
+   30n    0
+   39n    0
+   39.2n  0.3
+   39.5n  0.9
+   39.8n  1.5
+   40n    1.8
+   54n    1.8
+   54.2n  1.5
+   54.5n  0.9
+   54.8n  0.3
+   55n    0
+   80n    0
)




*************** SIMULATION CONTROL ***************
.op
.tran 0.1n 80n
.option post=2
.temp 100
.measure tran P_avg AVG 'V(VDD)*I(VDD)' FROM=0n TO=80n
.print tran v(A) v(B) v(C) v(out)
.end
