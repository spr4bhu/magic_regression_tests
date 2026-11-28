# Units of the "r" and "c" device parameters

A resistor or capacitor device in the tech file can ask for its value as an
"r" or "c" parameter, either named ("r=r", written as "r=<value>") or not
("r=", written as the bare value, as CDL wants it).  These values were 1000
times too large for resistors and 1e18 times too large for capacitors, and
the flat writer gave a value-only capacitor the value 0 (GitHub #481).

The test adds the parameters to the rmetal1 resistor and to a MiM capacitor
of 2000 aF/um^2 in a copy of the sky130A tech file, then draws a 20-square
resistor and a 10um x 10um capacitor.  For both kinds of parameter, both
writers (`ext2spice hierarchy off` and `on`) and both formats (`ngspice` and
`cdl`), the netlist must have 20 times the metal1 sheet resistance and 200fF.
