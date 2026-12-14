* Q3_VTC_multi_in_one_plot.sp
.lib "mm018.l" 180nm

M1 Vout Vin 0   0   NMOS W=0.6u L=180n
M2 Vout Vin VDD VDD PMOS W=2.1u L=180n

VDD_src VDD 0 DC 1.8
Vvin     Vin 0 DC 0

.DC Vvin 0 1.8 0.01

.option post=2
.end
