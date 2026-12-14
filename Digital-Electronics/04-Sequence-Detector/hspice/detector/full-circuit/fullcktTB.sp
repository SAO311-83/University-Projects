* regTb.sp
.lib "../../32nm_bulk.pm" tt
.include "cells.sp"

.param VDD = 1.0


Vvdd vdd 0 VDD
******** clk ********

Vclk clk 0 PULSE(0 VDD 0 50p 50p 2n 4n)

**********************

VR reset 0 PWL(
+ 0.0n   0
+ 5.1n   0
+ 5.2n   1
+ 45.1n  1
+ 45.2n  0
)

* j sequence: 110101101  (each bit ~3ns), start after reset release
* change edges 0.1ns after boundaries to avoid race with clk edges
Vj j 0 PWL(
+ 0.0n    1
+ 2.9n    1
+ 3.0n    0
+ 6.0n    0
+ 6.1n    1
+13.0n    1
+13.1n    0
+17.5n    0
+17.6n    1
+21.0n    1
+21.1n    0
+25.0n    0
+25.1n    1
+33.0n    1
+33.1n    0
+37.0n    0
+37.1n    1
+42.0n    1
+42.0n    0
)

**********************

XfullINST j reset clk w vdd 0 fullCRK

**********************

.tran 0.1p 50n
.option post=2
.op


**************** Probes ****************
.probe v(j) v(w)
.probe v(XfullINST.Ps0) v(XfullINST.Ps1) v(XfullINST.Ns0) v(XfullINST.Ns1)

.end
