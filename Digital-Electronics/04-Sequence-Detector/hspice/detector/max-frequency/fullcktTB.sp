* regTb.sp
.lib "../../32nm_bulk.pm" tt
.include "cells.sp"

.param VDD = 1.0


Vvdd vdd 0 VDD
******** clk ********

Vclk clk 0 PULSE(0 VDD 0 3p 3p 67.5p 135p)

**********************

VR reset 0 PWL(
+ 0p      0
+ 172p    0
+ 175p    1
+ 1.522n  1
+ 1.525n  0
)

* j sequence: 110101101

Vj j 0 PWL(
+ 1p        1
+ 97.875p   1
+ 101.25p   0

+ 202.5p    0
+ 205.875p  1

+ 438.75p   1
+ 442.125p  0

+ 590.625p  0
+ 594p      1

+ 708.75p   1
+ 712.125p  0

+ 843.75p   0
+ 847.125p  1

+ 1.11375n  1
+ 1.117125n 0

+ 1.24875n  0
+ 1.252125n 1

+ 1.4175n   1
+ 1.4175n   0
)

**********************

XfullINST j reset clk w vdd 0 fullCRK

**********************

.tran 0.1p 1.75n
.option post=2
.op


**************** Probes ****************
.probe v(j) v(w)
.probe v(XfullINST.Ps0) v(XfullINST.Ps1) v(XfullINST.Ns0) v(XfullINST.Ns1)

.end
