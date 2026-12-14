***************************************
* Q1 - OAI21 Gate (Parameterized)
***************************************
.lib 'mm018.l' TT
***************************************
* PARAMETERS
***************************************
.param Lch = 180n
.param Wn  = 220n
.param Wp  = 440n
***************************************
* CIRCUIT DESCRIPTION
***************************************
M1 n1 A 0 0 NMOS L='Lch' W='Wn'
M2 n1 B 0 0 NMOS L='Lch' W='Wn'
M3 out C n1 0 NMOS L='Lch' W='Wn'

M4 n2 A VDD VDD PMOS L='Lch' W='Wp'
M5 out B n2 VDD PMOS L='Lch' W='Wp'
M6 out C VDD VDD PMOS L='Lch' W='Wp'

***************************************
* POWER SUPPLY
***************************************
VDD VDD 0 1.8
***************************************
* ANALYSIS
***************************************
.op
.tran 1p 100n
.probe v(A) v(B) v(C) v(out)
.end
