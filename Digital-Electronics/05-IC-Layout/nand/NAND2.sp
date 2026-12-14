* Circuit Extracted by Tanner Research's L-Edit Version 8.30 / Extract Version 8.30 ;
* TDB File:  Layout1.tdb
* Cell:  Cell0	Version 1.02
* Extract Definition File:  ..\..\..\..\..\..\..\..\..\SorL_edit\APP\L-Edit & S-Edit\L-Edit\Tech\Part1\MHP_N05.EXT
* Extract Date and Time:  01/13/2026 - 14:51
* Warning:  Layers with Unassigned AREA Capacitance.
*   <poly wire>
*   <subs>
*   <n well wire>
*   <P Diff Resistor>
*   <N Well Resistor>
*   <N Diff Resistor>
*   <Poly Resistor>
*   <allsubs>
*   <LPNP collector>
*   <LPNP emitter>
*   <Metal1>
*   <Metal1-Tight>
*   <Metal2>
*   <Metal2-Tight>
* Warning:  Layers with Unassigned FRINGE Capacitance.
*   <pdiff>
*   <ndiff>
*   <poly wire>
*   <subs>
*   <n well wire>
*   <P Diff Resistor>
*   <N Well Resistor>
*   <N Diff Resistor>
*   <Poly Resistor>
*   <Pad Comment>
*   <AllMetal1>
*   <allsubs>
*   <LPNP collector>
*   <LPNP emitter>
*   <AllMetal2>
*   <Metal3>
*   <Metal1>
*   <Metal1-Tight>
*   <Metal2>
*   <Metal2-Tight>
* Warning:  Layers with Zero Resistance.
*   <poly wire>
*   <subs>
*   <n well wire>
*   <NMOS Capacitor>
*   <PMOS Capacitor>
*   <cap using Cap-Well>
*   <Pad Comment>
*   <allsubs>
*   <LPNP collector>
*   <LPNP emitter>
*   <Metal1>
*   <Metal1-Tight>
*   <Metal2>
*   <Metal2-Tight>

Cpar1 Out 0 C=181.674f
Cpar2 2 0 C=79.848f
Cpar3 GND 0 C=217.242f
Cpar4 VDD 0 C=258.363f
* Warning: Node B has zero nodal parasitic capacitance.
* Warning: Node A has zero nodal parasitic capacitance.

M1 Out A VDD VDD PMOS L=3u W=9u AD=72p PD=25u AS=72p PS=34u
* M1 DRAIN GATE SOURCE BULK (14.5 8.5 17.5 17.5)
M2 VDD B Out VDD PMOS L=3u W=9u AD=72p PD=34u AS=72p PS=25u
* M2 DRAIN GATE SOURCE BULK (33.5 8.5 36.5 17.5)
M3 2 A GND GND NMOS L=3u W=9u AD=72p PD=25u AS=72p PS=34u
* M3 DRAIN GATE SOURCE BULK (14.5 -16 17.5 -7)
M4 Out B 2 GND NMOS L=3u W=9u AD=72p PD=34u AS=72p PS=25u
* M4 DRAIN GATE SOURCE BULK (33.5 -16 36.5 -7)

* Total Nodes: 6
* Total Elements: 8
* Total Number of Shorted Elements not written to the SPICE file: 0
* Extract Elapsed Time: 0 seconds

.END
