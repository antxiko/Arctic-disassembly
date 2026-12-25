#!/usr/bin/env python3
"""Traza el cartucho entero, banco a banco, resolviendo las llamadas que cruzan el mapper.

Cada llamada de un modulo a otra ventana va al banco que se puso antes en esa misma rutina (`ld a,n / ld (REG),a`), al de cartucho.BANCO_A_MANO o al que tiene de casa el modulo (cartucho.CASA). Se
repite hasta que no aparece ninguna entrada nueva.

Uso:  bancos.py            traza y escribe work/<mod>.{blocks,trace.json} y work/<mod>.auto.entries
      bancos.py llamadas   cada llamada que cruza el mapper, con su banco y como se ha sabido
      bancos.py externos   los destinos fuera de todo modulo (BIOS, RAM)
      bancos.py ciegos     los saltos indirectos
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import z80trace as Z  # noqa: E402


def rom():
    with open(os.path.join(RAIZ, "arctic.rom"), "rb") as f:
        return f.read()


def bytes_de(d, m):
    a, n, _ = C.MODULOS[m]
    return d[a:a + n]


def lee_entradas(ruta):
    ents, saltos, ajenos = [], {}, set()
    if not os.path.exists(ruta):
        return ents, saltos, ajenos
    for ln in open(ruta, encoding="utf-8"):
        ln = ln.split("#")[0].strip()
        if not ln:
            continue
        p = ln.split()
        if p[0].lower() == "!skip":
            saltos[int(p[1], 0)] = int(p[2], 0)
        elif p[0].lower() == "!ajeno":
            ajenos.add(int(p[1], 0))
        else:
            ents.append(int(p[0], 0))
    return ents, saltos, ajenos


def lee_nocode(ruta):
    out = []
    if os.path.exists(ruta):
        for ln in open(ruta, encoding="utf-8"):
            ln = ln.split("#")[0].strip()
            if ln:
                a, b = ln.split()[:2]
                out.append((int(a, 0), int(b, 0)))
    return out


def dueno(dst, banco=None):
    """El modulo que lleva la direccion dst, con `banco` en su ventana; None si es BIOS, RAM o no se sabe."""
    if 0x4000 <= dst < 0x8000:
        return C.nombre(banco or 0)
    if 0x8000 <= dst < 0xC000 and banco is not None:
        return C.nombre(banco)
    return None


def traza(d, m, extra, datos=()):
    org = C.MODULOS[m][2]
    ents, saltos, ajenos = lee_entradas(os.path.join(RAIZ, "src", "%s.entries" % m))
    nocode = lee_nocode(os.path.join(RAIZ, "src", "%s.nocode" % m)) + list(datos)
    t = Z.Tracer(bytes_de(d, m), org, nocode=nocode, saltos=saltos, ajenos=ajenos,
                 inline=C.DESPACHA.get(m, set()), cadenas=C.CADENAS.get(m))
    t.trace(ents + sorted(extra))
    return t


def banco_de(m, t, pc, dst):
    """(banco, como) de la ventana de dst en la instruccion pc de m."""
    if (m, pc) in C.BANCO_A_MANO:
        return C.BANCO_A_MANO[(m, pc)], "a mano"
    v = dst & 0xC000
    if v == C.MODULOS[m][2]:
        return int(m[1:], 16), "el mismo"
    previas = sorted(a for a in t.starts if pc - 0x60 <= a < pc)
    for k in range(len(previas) - 1, -1, -1):
        a = previas[k]
        op = t.byte(a)
        if op == 0x32 and C.REGISTRO.get(t.word(a + 1)) == v:
            j = k - 1
            while j >= 0 and previas[j + 1] - previas[j] == 1 and t.byte(previas[j]) == 0xF3:   # `di` por medio
                j -= 1
            if j >= 0 and t.byte(previas[j]) == 0x3E:
                return t.byte(previas[j] + 1), "puesto en %04X" % a
            if j >= 0 and t.byte(previas[j]) == 0xAF:
                return 0, "puesto en %04X" % a
            return None, "calculado en %04X" % a
        if op in (0xCD, 0xC3) and v in C.PONEN.get((m, t.word(a + 1)), {}):
            return C.PONEN[(m, t.word(a + 1))][v], "puesto por %04X" % t.word(a + 1)
        if op in (0xC9, 0xC3, 0x18, 0xE9):
            break
    return C.CASA.get(m, {}).get(v), "el de casa"


def todo():
    d = rom()
    extra = {m: set() for m in C.ORDEN}
    datos = {m: set() for m in C.ORDEN}
    for m, a, n in C.TABLAS:
        datos[m].add((a, a + 2 * n))
        for i in range(n):
            o = C.MODULOS[m][0] + a - C.MODULOS[m][2] + 2 * i
            w = d[o] | d[o + 1] << 8
            dm = m if C.MODULOS[m][2] == w & 0xC000 else dueno(w, C.CASA.get(m, {}).get(w & 0xC000))
            if dm:
                extra[dm].add(w)
    while True:
        ts = {m: traza(d, m, extra[m], datos[m]) for m in C.ORDEN}
        nuevas = 0
        for m in C.ORDEN:
            t = ts[m]
            for pc, dst in t.externos:
                dm = dueno(dst, banco_de(m, t, pc, dst)[0])
                if dm and dm != m and dst not in extra[dm]:
                    extra[dm].add(dst)
                    nuevas += 1
        if not nuevas:
            return d, ts, extra, datos


def main(argv):
    d, ts, extra, datos = todo()
    if len(argv) > 1 and argv[1] == "llamadas":
        for m in C.ORDEN:
            for pc, dst in sorted(ts[m].externos):
                if 0x4000 <= dst < 0xC000:
                    bb, como = banco_de(m, ts[m], pc, dst)
                    print("%s:%04X -> b%s:%04X   (%s)" % (m, pc, "??" if bb is None else "%02X" % bb, dst, como))
        return
    if len(argv) > 1 and argv[1] == "externos":
        for m in C.ORDEN:
            for pc, dst in sorted(ts[m].externos):
                if not 0x4000 <= dst < 0xC000:
                    print("%s:%04X -> %04X" % (m, pc, dst))
        return
    if len(argv) > 1 and argv[1] == "ciegos":
        for m in C.ORDEN:
            for a, k in ts[m].blind:
                print("%s:%04X %s" % (m, a, k))
        return
    for m in C.ORDEN:
        t = ts[m]
        pre = os.path.join(RAIZ, "work", m)
        with open(pre + ".auto.entries", "w") as f:
            for a in sorted(extra[m]):
                f.write("%#06x  # llamada desde otro modulo\n" % a)
        bl = t.blocks()
        Z.write_z80dasm_blocks(bl, pre + ".blocks")
        r = t.report()
        with open(pre + ".trace.json", "w") as f:
            json.dump(dict(report=r, entries=sorted(t.entries), blind=[[hex(a), k] for a, k in t.blind],
                           params=[[a, b2] for a, b2 in t.params], externos=[[a, b2] for a, b2 in t.externos],
                           blocks=[[k, a, b2] for k, a, b2 in bl]), f, indent=1)
        print("%-6s org %#06x  codigo %5d (%5.1f %%)  ciegos %d  entradas de fuera %d" % (
            m, C.MODULOS[m][2], r["code_bytes"], r["coverage"] * 100, r["blind_jumps"], len(extra[m])))


if __name__ == "__main__":
    main(sys.argv)
