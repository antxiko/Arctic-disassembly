#!/usr/bin/env python3
"""Visor compacto de un listado: las instrucciones de un tramo, una por linea, con su direccion y el comentario que
ya tengan. Herramienta de mano: no escribe nada. Tambien lo usa tools/anota.py (lineas()).

Uso:  ver.py <banco hex> <desde hex> <hasta hex>
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RE_INS = re.compile(r"^\t(\S[^;]*?)\s*;([0-9a-fA-F]{4})\b(.*)$")
RE_ETI = re.compile(r"^([A-Za-z_][A-Za-z_0-9]*):")


def lineas(b):
    """[(direccion o None, instruccion o linea, comentario)] del listado del banco b, en orden."""
    out = []
    for ln in open(os.path.join(RAIZ, "src", "arctic_b%02X.asm" % b), encoding="utf-8"):
        m = RE_INS.match(ln)
        if m and not ln.startswith("\tdef"):
            out.append((int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1)), m.group(3).strip(" ;")))
        else:
            out.append((None, ln.rstrip("\n"), ""))
    return out


def main(argv):
    b, desde, hasta = int(argv[1], 16), int(argv[2], 16), int(argv[3], 16)
    ruta = os.path.join(RAIZ, "src", "arctic_b%02X.asm" % b)
    etiqueta = None
    for ln in open(ruta, encoding="utf-8"):
        m = RE_ETI.match(ln)
        if m:
            etiqueta = m.group(1)
            continue
        m = RE_INS.match(ln)
        if not m:
            continue
        a = int(m.group(2), 16)
        if desde <= a < hasta:
            if etiqueta:
                print("%s:" % etiqueta)
                etiqueta = None
            ins = re.sub(r"\s+", " ", m.group(1))
            com = m.group(3).strip(" ;")
            print("%04X %-24s%s" % (a, ins, (" ; " + com) if com else ""))
        else:
            etiqueta = None


if __name__ == "__main__":
    main(sys.argv)
