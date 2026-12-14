* regTb.sp
.lib "../../32nm_bulk.pm" tt
.include "cells.sp"

.param VDD = 1.0


Vvdd vdd 0 VDD

* state boundaries: 0,2,4,6,8,10,12,14,16 ns

* Scenario windows:
* A: 0–3ns -> (j,ps0,ps1)=(1,0,1)
* B: 3–6ns -> (1,1,1)
* gap: 6–9ns -> (0,0,0)
* C: 9–12ns -> (1,1,1)
* D: 12–15ns -> (0,1,0)

Vj j 0 PWL(
+ 0.00n 0
+ 0.01n 1
+ 3.00n 1
+ 3.01n 1
+ 3.10n 1
+ 6.00n 1
+ 6.01n 0
+ 9.00n 0
+ 9.01n 1
+12.00n 1
+12.01n 0
)

VPs0 Ps0 0 PWL(
+ 0.00n 0
+ 3.00n 0
+ 3.01n 1
+ 6.00n 1
+ 6.01n 0
+ 9.00n 0
+ 9.01n 1
+15.00n 1
+15.01n 0
)

VPs1 Ps1 0 PWL(
+ 0.00n 0
+ 0.01n 1
+ 6.00n 1
+ 6.01n 0
+ 9.00n 0
+ 9.01n 1
+12.00n 1
+12.01n 0
)

**********************

XCOMINST j Ps0 Ps1 Ns0 Ns1 w vdd 0 combPart

**********************

.measure tran t_HL   trig V(Ps0) td=1n  val=0.5 cross=1  targ V(Ns1) td=1n  val=0.5 cross=1
.measure tran t_LH   trig V(Ps1) td=10n  val=0.5 cross=1  targ V(Ns1) td=10n  val=0.5 cross=1

**********************

.tran 0.1p 15.5n
.option post=2
.op


**************** Probes ****************
.probe v(j) v(Ps0) v(Ps1) v(Ns0) v(Ns1) v(w)

.end
