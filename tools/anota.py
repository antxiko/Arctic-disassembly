#!/usr/bin/env python3
"""Anota lo que ya esta identificado, en todas las instrucciones donde aparece:

- RUTINAS: cada `call`/`jp` a una rutina con nombre (directiva L de lo escrito a mano) lleva su nombre y la primera
  frase de lo que hace, con el banco si es de otro (el que dice tools/bancos.py).
- PARAMETROS: el `ld` del registro que se le pasa a una rutina conocida (PARAMS), en las 4 instrucciones de antes.
- FICHA: cada `(ix+n)` / `(iy+n)` con el nombre del campo, en los tramos de RANGOS donde se sabe a que apunta.
- RAM: cada direccion de VARIABLES que aparece como operando.
- MODISMOS: secuencias que se repiten igual y hacen siempre lo mismo.

Lo escrito a mano va en src/bNN.mano; --escribe compone src/bNN.notes = src/bNN.mano + una seccion con los
automaticos. Donde ya hay un comentario a mano (una C en el .mano) no pone nada.

Uso:  anota.py           cuenta los que pondria en cada banco
      anota.py --escribe  y los escribe
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import bancos as B  # noqa: E402
import cartucho as C  # noqa: E402
import variables as V  # noqa: E402
import ver  # noqa: E402

INI = "# --- AUTO (tools/anota.py): no tocar a mano, se reescribe ---"
RE_IX = re.compile(r"\((i[xy])([+-])0?([0-9a-f]+)h\)")
RE_DIR = re.compile(r"\b0?([0-9a-f]{4})h\b")
RE_LDP = re.compile(r"^ld (a|b|c|d|e|h|l|hl|de|bc|ix|iy),0?([0-9a-f]{1,4})h$")
RE_SALTO = re.compile(r"^(call|jp|jr|djnz)\s+(?:(?:n?z|n?c|p[oe]?|m),)?(\w+)$")


def notas(b):
    mano = os.path.join(RAIZ, "src", "b%02X.mano" % b)
    lineas = open(mano, encoding="utf-8").read().splitlines() if os.path.exists(mano) else []
    return os.path.join(RAIZ, "src", "b%02X.notes" % b), lineas


def nombres():
    """{(banco, dir): (nombre, primera frase)} de todas las L a mano."""
    out = {}
    for b in C.BANCOS:
        for ln in notas(b)[1]:
            p = ln.split(None, 3)
            if len(p) >= 3 and p[0] == "L":
                desc = p[3] if len(p) > 3 else ""
                out[(b, int(p[1], 0))] = (p[2], re.split(r"[:;(]", desc)[0].strip()[:70])
    return out


def campos(b, ad):
    for bb, desde, hasta, fix, fiy in V.RANGOS:
        if bb == b and desde <= ad < hasta:
            return fix, fiy
    return V.FICHA_IX.get(b), V.FICHA_IY.get(b)


def banco_destino(b, dst, ventana, ad):
    if 0x4000 <= dst < 0xC000:
        if C.ORG[b] == dst & 0xC000:
            return b
        return ventana.get((b, ad))
    return None


# Entradas con el numero de funcion en C: (banco, direccion) -> {funcion: lo que hace}
FUNCIONES = {}


def propuestas(b, nom, ventana):
    por_nombre = {n: (bb, a) for (bb, a), (n, _) in nom.items()}
    ruta, lineas = notas(b)
    hechos = set()
    for ln in lineas:
        p = ln.split(None, 2)
        if len(p) >= 2 and p[0] == "C":
            hechos.add(int(p[1], 0))
    lin = [x for x in ver.lineas(b) if x[0] is not None]
    out = {}
    for i, (ad, ins, _c) in enumerate(lin):
        if ad in hechos:
            continue
        txt = None
        mm = RE_SALTO.match(ins)
        if mm:
            t = mm.group(2)
            dst = bd = None
            if re.match(r"^L_[0-9A-F]{4}$", t):
                dst = int(t[2:], 16)
            elif re.match(r"^0?[0-9a-f]{4}h$", t):
                dst = int(t.rstrip("h"), 16)
            elif t in por_nombre:
                bd, dst = por_nombre[t]
            if dst is not None and bd is None:
                bd = banco_destino(b, dst, ventana, ad)
            if dst is not None and dst < 0x4000 and dst in V.BIOS:
                txt = V.BIOS[dst]
            nm = nom.get((bd, dst)) if dst is not None else None
            if nm:
                txt = nm[0] + (": " + nm[1] if nm[1] else "")
                if bd != b and bd not in (0,):
                    txt = "b%02X " % bd + txt
            fu = FUNCIONES.get((bd, dst))
            if fu:
                txt = "b%02X %s" % (bd, nm[0] if nm else "")
                for k in range(i - 1, max(-1, i - 9), -1):
                    a2, ins2, _ = lin[k]
                    if re.match(r"^(call|ret|jr|jp)", ins2):
                        break
                    g = re.match(r"^ld c,0*([0-9a-f]+)h$", ins2)
                    if g:
                        n = int(g.group(1), 16)
                        txt += ": " + fu.get(n, "funcion %d" % n)
                        if a2 not in hechos:
                            out[a2] = "funcion %d: %s" % (n, fu.get(n, "?"))
                        break
        if txt is None:
            m = RE_IX.search(ins)
            if m:
                fix, fiy = campos(b, ad)
                dd = fix if m.group(1) == "ix" else fiy
                n = int(m.group(3), 16) * (1 if m.group(2) == "+" else -1)
                if dd and n in dd:
                    txt = "%+d %s" % (n, dd[n]) if n < 0 else "+0x%02X %s" % (n, dd[n])
        if txt is None:
            locales = {}
            for bb, desde, hasta, dic in V.VARIABLES_TRAMO:
                if bb == b and desde <= ad < hasta:
                    locales = dic
                    break
            for m in RE_DIR.finditer(ins):
                v = int(m.group(1), 16)
                nombre = locales.get(v, V.VARIABLES.get(v))
                if nombre and not ins.startswith(("jp", "call", "jr", "djnz")):
                    txt = "0x%04X %s" % (v, nombre)
                    break
        if txt:
            out[ad] = txt
    # bits de las variables de marcas
    hl = va = None
    for ad, ins, _c in lin:
        g = re.match(r"^(bit|set|res) ([0-7]),(\(hl\)|a)$", ins)
        if g:
            v = hl if g.group(3) == "(hl)" else va
            bs = V.BITS.get(v, ())
            n = int(g.group(2))
            if n < len(bs) and bs[n] and ad not in hechos and ad not in out:
                out[ad] = ("%s" if g.group(1) != "res" else "ya no: %s") % bs[n]
            continue
        g = re.match(r"^ld (hl|a),\(?0?([0-9a-f]{4})h\)?$", ins)
        if g and (g.group(1) == "a") == ("(" in ins):
            if g.group(1) == "hl":
                hl = int(g.group(2), 16)
            else:
                va = int(g.group(2), 16)
            continue
        if ins == "ld a,(hl)":
            va = hl
        elif re.match(r"^(inc|dec|add|pop) hl|^ld [hl],|^ex ", ins):
            hl = None
        elif re.match(r"^(call|jp|jr|ret)$|^call|^(xor|sub|add|adc|sbc|rlca|rrca|rla|sla|srl|inc a|dec a|cp|pop af)", ins):
            if not ins.startswith("cp"):
                va = None
            if ins.startswith("call"):
                hl = None
    # ordenes del VDP: tras poner R#17 con autoincremento, cada out va al registro siguiente
    reg = None
    for i, (ad, ins, _c) in enumerate(lin):
        if ins == "ld a,091h" and i >= 2:
            g = re.match(r"^ld a,0?(20|24)h$", lin[i - 2][1])
            if g:
                reg = int(g.group(1), 16)
                salta = 1
                for a2, t in ((lin[i - 2][0], "R#%d: primer registro de la orden" % reg), (ad, "R#17: seguidos")):
                    if a2 not in hechos and a2 not in out:
                        out[a2] = t
            continue
        if reg is None:
            continue
        if re.match(r"^call (vdp_tamano|0a626h|L_A626)", ins):
            reg += 4
        elif re.match(r"^out \(c\),", ins):
            if salta:
                salta = 0
                continue
            if ad not in hechos and ad not in out:
                out[ad] = "R#%d: %s" % (reg, V.VDP_ORDEN[reg])
            reg += 1
            if reg > 46:
                reg = None
        elif re.match(r"^(dec c|ret|jp)", ins):
            reg = None
    # modismos
    i = 0
    while i < len(lin):
        for pat in V.MODISMOS:
            if i + len(pat) > len(lin):
                continue
            if all(re.fullmatch(rx, lin[i + k][1]) for k, (rx, _) in enumerate(pat)):
                for k, (_, com) in enumerate(pat):
                    a2 = lin[i + k][0]
                    if com and a2 not in hechos and a2 not in out:
                        g = re.fullmatch(pat[k][0], lin[i + k][1])
                        out[a2] = com.format(*g.groups()) if g.groups() else com
                i += len(pat) - 1
                break
        i += 1
    # parametros
    for i, (ad, ins, _c) in enumerate(lin):
        m = re.match(r"^call (?:(?:n?z|n?c),)?(\w+)$", ins)
        if not m:
            continue
        for reg, fmt in V.PARAMS.get(m.group(1), ()):
            for k in range(i - 1, max(-1, i - 5), -1):
                a2, ins2, _ = lin[k]
                if re.match(r"^(call|jp|jr|ret|djnz)", ins2):
                    break
                mm = RE_LDP.match(ins2)
                if mm and mm.group(1) == reg:
                    v = int(mm.group(2), 16)
                    if a2 not in hechos:
                        n = fmt.count("%")
                        out[a2] = fmt % (v >> 8, v & 0xFF) if n == 2 else (fmt % v if n else fmt)
                    break
    return ruta, lineas, out


def main(argv):
    d, ts, extra, datos = B.todo()
    ventana = {}
    for m in C.ORDEN:
        b = int(m[1:], 16)
        for pc, dst in ts[m].externos:
            if 0x4000 <= dst < 0xC000:
                ventana[(b, pc)] = B.banco_de(m, ts[m], pc, dst)[0]
    nom = nombres()
    total = 0
    for b in C.BANCOS:
        ruta, lineas, out = propuestas(b, nom, ventana)
        total += len(out)
        if out or "--escribe" in argv:
            print("b%02X: %d comentarios automaticos" % (b, len(out)))
        if "--escribe" in argv:
            with open(ruta, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(lineas + [INI] + ["C %#06x %s" % (a, t) for a, t in sorted(out.items())]) + "\n")
    print("total %d" % total)


if __name__ == "__main__":
    main(sys.argv)
