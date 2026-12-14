* regTb.sp
.lib "../../32nm_bulk.pm" tt
.include "cells.sp"

.param VDD = 1.0


Vvdd vdd 0 VDD

* state boundaries: 0,2,4,6,8,10,12,14,16 ns

VPs1 Ps1 0 PWL(
+  0n   0
+  2n   0
+  3.99n   0
+  4n   1
+  6n   1
+  7.99n   1
+  8n   0
+ 10n   0
+ 11.99n   0
+ 12n   1
+ 14n   1
+ 15.99n   1
+ 16n   0
)

VPs0 Ps0 0 PWL(
+  0n   0
+  1.99n   0
+  2n   1
+  3.99n   1
+  4n   0
+  5.99n   0
+  6n   1
+  7.99n   1
+  8n   0
+  9.99n   0
+ 10n   1
+ 11.99n   1
+ 12n   0
+ 13.99n   0
+ 14n   1
+ 15.99n   1
+ 16n   0
)

Vj j 0 PWL(
+   0n      0
+   7.99n   0
+   8n      1
+   18n     1
+   18.1n   0
)


****** inv of inputs *****
*
*XinvG1 Ps0 Ps0b vdd 0 INV
*XinvG2 Ps1 Ps1b vdd 0 INV
*XinvG3 j jb vdd 0 INV
*
****** calc W *****
*XnorG Ps0b Ps1b w vdd 0 NOR2
*
****** calc Ns0 *****
*XinvNs0 jb Ns0 vdd 0 INV
*
****** calc Ns1 *****
*
**PUN
*
*MP1 n1  Ps0     vdd vdd pmos L=L W=Wp3
*MP2 n2  jb      n1  vdd pmos L=L W=Wp3
*MP3 Ns1 Ps1b    n2  vdd pmos L=L W=Wp3
*MP4 n3  j       vdd vdd pmos L=L W=Wp2
*MP5 Ns1 Ps0b    n3  vdd pmos L=L W=Wp2
*
*
**PDN
*MN1 Ns1 j       x1  gnd nmos L=L W=Wn2
*MN2 Ns1 Ps0b    x1  gnd nmos L=L W=Wn2
*MN3 x1 Ps0  gnd  gnd nmos L=L W=Wn2
*MN4 x1 Ps1b gnd  gnd nmos L=L W=Wn2
*MN5 x1 jb   gnd  gnd nmos L=L W=Wn2
*
**********************

XCOMINST j Ps0 Ps1 Ns0 Ns1 w vdd 0 combPart

**********************

.tran 0.1p 24n
.option post=2
.op


**************** Probes ****************
.probe v(j) v(Ps0) v(Ps1) v(Ns0) v(Ns1) v(w)

.end
