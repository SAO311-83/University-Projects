* regTb.sp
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
Vclk clk 0 PULSE(0 VDD 0 100p 100p 2n 4n)

* Generate clkb using ONE inverter (per assignment)
XCLKINV clk clkb vdd 0 INV

**************** Data stimulus (temporary) ****************
Vd d 0 PULSE(0 VDD 0.5n 100p 100p 3n 6n)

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
