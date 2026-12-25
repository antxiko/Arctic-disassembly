#!/usr/bin/env python3
"""Compila las notas a mano, work/mNN*.txt (con `4014 texto` como abreviatura de `C 0x4014 texto`), a src/bNN.mano y
comprueba que cada direccion sea una instruccion del listado y que no haya nombres repetidos."""
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ver  # noqa: E402

mal, visto, out, hechos = 0, {}, {}, set()
for f in sorted(glob.glob("work/m0?*.txt")):
    b = int(os.path.basename(f)[1:3], 16)
    ins = {a for a, _, _ in ver.lineas(b) if a is not None}
    for ln in open(f, encoding="utf-8"):
        ln = ln.rstrip("\n")
        if re.match(r"^[0-9a-f]{4} ", ln):
            ln = "C 0x" + ln[:4].upper() + ln[4:]
        p = ln.split(None, 3)
        if len(p) > 1 and p[0] in ("L", "C"):
            a = int(p[1], 16)
            if a not in ins:
                print("b%02X: no es instruccion: %s" % (b, ln[:80]))
                mal += 1
            if (b, p[0], a) in hechos:
                print("b%02X: repetido: %s" % (b, ln[:80]))
                mal += 1
            hechos.add((b, p[0], a))
        if len(p) > 3 and p[0] in ("L", "D"):
            n = p[2] if p[0] == "L" else p[3].split()[0]
            if n in visto:
                print("b%02X: nombre repetido (%s): %s" % (b, visto[n], n))
                mal += 1
            visto[n] = "b%02X" % b
        out.setdefault(b, []).append(ln)
for b, ls in out.items():
    with open("src/b%02X.mano" % b, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(ls) + "\n")
sys.exit(1 if mal else 0)
