# layout.tcl --- Draw a 20um x 1um rmetal1 resistor between ports A and B and
# a 10um x 10um MiM capacitor between ports TOP and BOT, using the tech file
# $env(TECH).  Write the netlist with $env(FORMAT) and $env(HIER).

crashbackups stop
drc off
tech load $env(TECH) -noprompt
cellname create rc
load rc

proc rect {x0 y0 x1 y1 type} {
    box values ${x0}um ${y0}um ${x1}um ${y1}um
    paint $type
}
proc pin {name x0 y0 x1 y1 type} {
    box values ${x0}um ${y0}um ${x1}um ${y1}um
    label $name c $type
    port make
}

rect -2 0 22 1 m1
rect 0 0 20 1 rmetal1
pin A -2 0 -1 1 m1
pin B 21 0 22 1 m1

rect 0 10 14 24 m3
rect 2 12 12 22 mimcap
rect 4 14 10 20 mimcc
rect 3 13 11 21 m4
pin TOP 3 13 4 14 m4
pin BOT 0 10 1 11 m3
save rc

extract all
ext2spice format $env(FORMAT)
ext2spice cthresh infinite
ext2spice rthresh infinite
ext2spice hierarchy $env(HIER)
ext2spice -o out.spice
quit -noprompt
