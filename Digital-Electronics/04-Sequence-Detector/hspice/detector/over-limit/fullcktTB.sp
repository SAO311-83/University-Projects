* regTb.sp
.lib "../../32nm_bulk.pm" tt
.include "cells.sp"

.param VDD = 1.0


Vvdd vdd 0 VDD
******** clk ********

Vclk clk 0 PULSE(0 VDD 0 2p 2p 50p 100p)

**********************

VR reset 0 PWL(
+ 0p      0
+ 127.5p  0
+ 130p    1
+ 1.1275n 1
+ 1.13n   0
)

* j sequence: 110101101
Vj j 0 PWL(
+ 0p       1
+ 72.5p    1
+ 75p      0

+ 150p     0
+ 152.5p   1

+ 325p     1
+ 327.5p   0

+ 437.5p   0
+ 440p     1

+ 525p     1
+ 527.5p   0

+ 625p     0
+ 627.5p   1

+ 825p     1
+ 827.5p   0

+ 925p     0
+ 927.5p   1

+ 1.05n    1
+ 1.05n    0
)


**********************

XfullINST j reset clk w vdd 0 fullCRK

**********************

.tran 0.1p 1.25n
.option post=2
.op


**************** Probes ****************
.probe v(j) v(w)
.probe v(XfullINST.Ps0) v(XfullINST.Ps1) v(XfullINST.Ns0) v(XfullINST.Ns1)

.end
