#!/usr/bin/env python3
#
# check.py --- Check the value of the one resistor and the one capacitor in a
# netlist, given either as the token after the two nodes or as "r=" or "c=".
#
# Usage:  check.py <file.spice> <expected ohms> <expected farads>

import re
import sys

sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0] + '/../../common')
from spicenet import parse_value

expect = {'R': float(sys.argv[2]), 'C': float(sys.argv[3])}
found = {}
count = {'R': 0, 'C': 0}
with open(sys.argv[1]) as f:
    for line in f:
        tok = line.split()
        if not tok or tok[0][0] not in expect:
            continue
        count[tok[0][0]] += 1
        m = re.search(r'\b%s=(\S+)' % tok[0][0].lower(), line)
        try:
            found[tok[0][0]] = parse_value(m.group(1) if m else tok[3])
        except (ValueError, IndexError):
            found[tok[0][0]] = None

bad = []
for dev in ('R', 'C'):
    if count[dev] != 1:
        bad.append('%d %s devices (expected 1)' % (count[dev], dev))
    elif found[dev] is None or abs(found[dev] - expect[dev]) > 0.001 * expect[dev]:
        bad.append('%s = %s (expected %.4g)' % (dev,
                'no value' if found[dev] is None else '%.4g' % found[dev],
                expect[dev]))

if bad:
    print('FAIL:  ' + ';  '.join(bad))
else:
    print('ok:  R = %.4g, C = %.4g' % (found['R'], found['C']))
