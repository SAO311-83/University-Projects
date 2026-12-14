* overlapTB.sp
**************** Models (TT Corner) ****************
.lib "../../32nm_bulk.pm" tt

**************** Cells ****************
.include "cells.sp"

**************** Options ****************
.option post=2
.op
**************** Params ****************
.param VDD = 1.0

**************** Supplies ****************
Vvdd vdd 0 VDD
Vss  0   0 0

**************** Clock ****************
* PULSE(v1 v2 td tr tf pw per)
Vclk clk 0 PULSE(0 VDD 0 20p 20p 2n 4n)

* Generate clkb using ONE inverter (per assignment)
* 201-stage inverter delay chain: clk -> clkb (odd, so clkb = ~clk with large delay)

XCLKINV1   clk    clkb1    vdd 0 INV
XCLKINV2   clkb1  clkb2    vdd 0 INV
XCLKINV3   clkb2  clkb3    vdd 0 INV
XCLKINV4   clkb3  clkb4    vdd 0 INV
XCLKINV5   clkb4  clkb5    vdd 0 INV
XCLKINV6   clkb5  clkb6    vdd 0 INV
XCLKINV7   clkb6  clkb7    vdd 0 INV
XCLKINV8   clkb7  clkb8    vdd 0 INV
XCLKINV9   clkb8  clkb9    vdd 0 INV
XCLKINV10  clkb9  clkb10   vdd 0 INV
XCLKINV11  clkb10 clkb11   vdd 0 INV
XCLKINV12  clkb11 clkb12   vdd 0 INV
XCLKINV13  clkb12 clkb13   vdd 0 INV
XCLKINV14  clkb13 clkb14   vdd 0 INV
XCLKINV15  clkb14 clkb15   vdd 0 INV
XCLKINV16  clkb15 clkb16   vdd 0 INV
XCLKINV17  clkb16 clkb17   vdd 0 INV
XCLKINV18  clkb17 clkb18   vdd 0 INV
XCLKINV19  clkb18 clkb19   vdd 0 INV
XCLKINV20  clkb19 clkb20   vdd 0 INV
XCLKINV21  clkb20 clkb21   vdd 0 INV
XCLKINV22  clkb21 clkb22   vdd 0 INV
XCLKINV23  clkb22 clkb23   vdd 0 INV
XCLKINV24  clkb23 clkb24   vdd 0 INV
XCLKINV25  clkb24 clkb25   vdd 0 INV
XCLKINV26  clkb25 clkb26   vdd 0 INV
XCLKINV27  clkb26 clkb27   vdd 0 INV
XCLKINV28  clkb27 clkb28   vdd 0 INV
XCLKINV29  clkb28 clkb29   vdd 0 INV
XCLKINV30  clkb29 clkb30   vdd 0 INV
XCLKINV31  clkb30 clkb31   vdd 0 INV
XCLKINV32  clkb31 clkb32   vdd 0 INV
XCLKINV33  clkb32 clkb33   vdd 0 INV
XCLKINV34  clkb33 clkb34   vdd 0 INV
XCLKINV35  clkb34 clkb35   vdd 0 INV
XCLKINV36  clkb35 clkb36   vdd 0 INV
XCLKINV37  clkb36 clkb37   vdd 0 INV
XCLKINV38  clkb37 clkb38   vdd 0 INV
XCLKINV39  clkb38 clkb39   vdd 0 INV
XCLKINV40  clkb39 clkb40   vdd 0 INV
XCLKINV41  clkb40 clkb41   vdd 0 INV
XCLKINV42  clkb41 clkb42   vdd 0 INV
XCLKINV43  clkb42 clkb43   vdd 0 INV
XCLKINV44  clkb43 clkb44   vdd 0 INV
XCLKINV45  clkb44 clkb45   vdd 0 INV
XCLKINV46  clkb45 clkb46   vdd 0 INV
XCLKINV47  clkb46 clkb47   vdd 0 INV
XCLKINV48  clkb47 clkb48   vdd 0 INV
XCLKINV49  clkb48 clkb49   vdd 0 INV
XCLKINV50  clkb49 clkb50   vdd 0 INV
XCLKINV51  clkb50 clkb51   vdd 0 INV
XCLKINV52  clkb51 clkb52   vdd 0 INV
XCLKINV53  clkb52 clkb53   vdd 0 INV
XCLKINV54  clkb53 clkb54   vdd 0 INV
XCLKINV55  clkb54 clkb55   vdd 0 INV
XCLKINV56  clkb55 clkb56   vdd 0 INV
XCLKINV57  clkb56 clkb57   vdd 0 INV
XCLKINV58  clkb57 clkb58   vdd 0 INV
XCLKINV59  clkb58 clkb59   vdd 0 INV
XCLKINV60  clkb59 clkb60   vdd 0 INV
XCLKINV61  clkb60 clkb61   vdd 0 INV
XCLKINV62  clkb61 clkb62   vdd 0 INV
XCLKINV63  clkb62 clkb63   vdd 0 INV
XCLKINV64  clkb63 clkb64   vdd 0 INV
XCLKINV65  clkb64 clkb65   vdd 0 INV
XCLKINV66  clkb65 clkb66   vdd 0 INV
XCLKINV67  clkb66 clkb67   vdd 0 INV
XCLKINV68  clkb67 clkb68   vdd 0 INV
XCLKINV69  clkb68 clkb69   vdd 0 INV
XCLKINV70  clkb69 clkb70   vdd 0 INV
XCLKINV71  clkb70 clkb71   vdd 0 INV
XCLKINV72  clkb71 clkb72   vdd 0 INV
XCLKINV73  clkb72 clkb73   vdd 0 INV
XCLKINV74  clkb73 clkb74   vdd 0 INV
XCLKINV75  clkb74 clkb75   vdd 0 INV
XCLKINV76  clkb75 clkb76   vdd 0 INV
XCLKINV77  clkb76 clkb77   vdd 0 INV
XCLKINV78  clkb77 clkb78   vdd 0 INV
XCLKINV79  clkb78 clkb79   vdd 0 INV
XCLKINV80  clkb79 clkb80   vdd 0 INV
XCLKINV81  clkb80 clkb81   vdd 0 INV
XCLKINV82  clkb81 clkb82   vdd 0 INV
XCLKINV83  clkb82 clkb83   vdd 0 INV
XCLKINV84  clkb83 clkb84   vdd 0 INV
XCLKINV85  clkb84 clkb85   vdd 0 INV
XCLKINV86  clkb85 clkb86   vdd 0 INV
XCLKINV87  clkb86 clkb87   vdd 0 INV
XCLKINV88  clkb87 clkb88   vdd 0 INV
XCLKINV89  clkb88 clkb89   vdd 0 INV
XCLKINV90  clkb89 clkb90   vdd 0 INV
XCLKINV91  clkb90 clkb91   vdd 0 INV
XCLKINV92  clkb91 clkb92   vdd 0 INV
XCLKINV93  clkb92 clkb93   vdd 0 INV
XCLKINV94  clkb93 clkb94   vdd 0 INV
XCLKINV95  clkb94 clkb95   vdd 0 INV
XCLKINV96  clkb95 clkb96   vdd 0 INV
XCLKINV97  clkb96 clkb97   vdd 0 INV
XCLKINV98  clkb97 clkb98   vdd 0 INV
XCLKINV99  clkb98 clkb99   vdd 0 INV
XCLKINV100 clkb99 clkb100  vdd 0 INV
XCLKINV101 clkb100 clkb  vdd 0 INV


**************** Data stimulus (temporary) ****************
*Vd d 0 PULSE(0 VDD n 50p 50p 3n 6n)
VA d 0 PWL(
+   0n     0
+   3n     0
+   3.1n   1
+   6n     1
+   6.1n   0
+   7.4n   0
+   7.5n   1
+   8.2n   1
+   8.25n  0.5
+   8.3n   0
+   10n    0
+   10.1n  1
+   15n    1
+   15.1n  0
+   19.9n  0
+   20n    1
)
**************** DUT ****************
XREG d clk clkb q vdd 0 REG1B_TG

**************** Transient ****************
.tran 0.1p 24n

**************** measure ****************


.measure tran t_setup  trig V(d) td=6.0n  val=0.5 cross=1  targ V(xreg.x1) td=6.0n  val=0.5 cross=1
.measure tran t_hold   trig V(clk) td=7.5n  val=0.5 cross=1  targ V(clkb) td=7.5n  val=0.5 cross=1
.measure tran t_clk2Q   trig V(clk) td=7.5n  val=0.5 cross=1  targ V(q) td=7.5n  val=0.5 cross=1
.measure tran t_rise   trig V(q) td=7.5n  val=0.1 cross=1  targ V(q) td=7.5n  val=0.9 cross=1
.measure tran t_fall   trig V(q) td=11.5n  val=0.1 cross=1  targ V(q) td=11.5n  val=0.9 cross=1



**************** Probes ****************
.probe v(clk) v(clkb) v(d) v(q)
.probe v(xreg.x1) v(xreg.x2) v(xreg.x1b)

.end
