"""Las soluciones de los 31 escenarios: una tecla por vuelta del juego (0 ninguna, 1 abajo, 2 arriba, 3 derecha, 4 izquierda,
5 RETURN), con las seguidas iguales contadas: `0x31 3 0x12`. Las encontro tools/modelo.py y estan jugadas en el cartucho, solo
con el teclado (tests/test_juego.py). Estan en tools/soluciones.txt, una linea por escenario."""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))


def lee():
    out = {}
    with open(os.path.join(AQUI, "soluciones.txt"), encoding="utf-8") as f:
        for ln in f:
            p = ln.split()
            if not p or p[0].startswith("#"):
                continue
            t = bytearray()
            for q in p[1:]:
                k, _, n = q.partition("x")
                t += bytes([int(k)]) * int(n or 1)
            out[int(p[0])] = bytes(t)
    return out


def escribe(sols):
    with open(os.path.join(AQUI, "soluciones.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# escenario y teclas: 0 nada, 1 abajo, 2 arriba, 3 derecha, 4 izquierda, 5 RETURN; `0x31` son 31 vueltas sin tocar nada\n")
        for e in sorted(sols):
            o, t = [], sols[e]
            i = 0
            while i < len(t):
                j = i
                while j < len(t) and t[j] == t[i]:
                    j += 1
                o.append("%d%s" % (t[i], "x%d" % (j - i) if j - i > 1 else ""))
                i = j
            f.write("%02d %s\n" % (e, " ".join(o)))
