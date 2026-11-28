#!/bin/bash
#
# The "r" and "c" parameters of a resistor or capacitor device must be written
# to the netlist in ohms and farads.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A

RC=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.magicrc
TECH=$(flat_tech ${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech)
status=0
cd ${WORK}

# Sheet resistance of metal1 (milliohms per square) in the default style
rsheet=$(awk '$1 == "resist" && $2 == "(allm1)/metal1" { print $3; exit }' \
	${TECH})
require_value "the metal1 sheet resistance" "${rsheet}"
rexpect=$(awk -v r=${rsheet} 'BEGIN { print 20 * r / 1000 }')

# make_tech <name> <resistor parameter> <capacitor parameter>
make_tech() {
    awk -v rp="$2" -v cp="$3" '
	$1 == "device" && $2 == "resistor" && $4 == "rmetal1" { $0 = $0 " " rp }
	$1 == "device" && $2 == "csubcircuit" && $4 == "*mimcap" {
	    $0 = " device capacitor " $3 " *mimcap *m3 2000 " cp
	}
	{ print }
    ' ${TECH} > $1.tech
}

make_tech value "r=" "c="
make_tech named "r=r" "c=c"

for tech in value named; do
    for hier in off on; do
	for format in ngspice cdl; do
	    name=${tech}_hier${hier}_${format}
	    mkdir -p ${name}
	    pushd ${name} > /dev/null
	    TECH=${WORK}/${tech}.tech FORMAT=${format} HIER=${hier} \
		run_magic -rcfile ${RC} ${TESTDIR}/layout.tcl > ${name}.log
	    result=$(python3 ${TESTDIR}/check.py out.spice ${rexpect} 200e-15 \
		2>&1 | tail -1)
	    popd > /dev/null
	    printf '  %-24s %s\n' "${name}:" "${result}"
	    [[ ${result} == ok* ]] || status=1
	done
    done
done

finish ${status}
