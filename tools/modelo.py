#!/usr/bin/env python3
"""tools/modelo.c desde Python: las reglas del juego sin el cartucho, y el buscador de soluciones."""
import ctypes as ct
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from arctic_run import AQUI, RAIZ, compila  # noqa: E402

NADA, ABAJO, ARRIBA, DERECHA, IZQUIERDA, RETURN = range(6)
NOMBRE = [None, "abajo", "arriba", "derecha", "izquierda", "RETURN"]
_d = None


def lib():
    global _d
    if _d is None:
        _d = compila(os.path.join(RAIZ, "work", "modelo.dll"), os.path.join(AQUI, "modelo.c"))
    return _d


class Modelo:
    def __init__(self, e):
        self.d, self.e = lib(), e
        self.n = len(F.bolas(e))
        r = b"".join(bytes(f) for f in F.rejilla(e))
        self.d.carga(F.ROM[0x4000:0x8000], r, b"".join(bytes(b) for b in F.bolas(e)), self.n)
        self.act = (ct.c_uint8 * (11 * 15 + 4)).in_dll(self.d, "act")

    def vuelta(self, tecla=0):
        return self.d.da_vuelta(tecla)

    def bolas(self):
        return [bytes(self.act[15 * i:15 * i + 15]) for i in range(self.n)]

    def agujas(self):
        return self.act[11 * 15 + 1], self.act[11 * 15 + 2]

    def _tanda(self, meta, sitios, ancho=1500, vueltas=900, soltar=100, cadencia=3, ruido=30, cupos=3, semilla=0, cita=300, peso=2):
        """Desde donde este la partida, hasta que haya `meta` bolas en casa contando los hoyos `sitios`: marcas o None."""
        d = self.d
        for n, v in (("meta", meta), ("g_citas", 1), ("g_cita", cita), ("g_peso", peso)):
            ct.c_int.in_dll(d, n).value = v
        cuenta = (ct.c_uint8 * 1024).in_dll(d, "cuenta")
        ct.memset(cuenta, 0, 1024)
        for x, y in sitios:
            cuenta[32 * y + x] = 1
        if d.cuantas_en_casa() >= meta:
            return []
        sal, info = (ct.c_uint8 * (vueltas + 1))(), (ct.c_int * 4)()
        n = d.busca(ancho, vueltas, soltar, cadencia, ruido, cupos, semilla, 22, sal, info)
        return None if n < 0 else list(sal[:n])

    def resuelve(self, azar, primero=()):
        """Una solucion del escenario, bola a bola (primero, los hoyos `primero`): una tecla por vuelta, o None si se atasca.
        `azar` es un random.Random: cada intento cambia los ajustes del buscador."""
        d = self.d
        d.citas(azar.randrange(999))
        d.desde_aqui()
        hoyos = [(b[5], b[6]) for b in F.bolas(self.e) if b[0] < 2]
        plan = [(k, primero) for k in range(1, len(primero) + 1)] + [(k, hoyos) for k in range(len(primero) + 1, len(hoyos) + 1)]
        camino = []
        for meta, sitios in plan:
            for _ in range(4):
                r = self._tanda(meta, sitios, azar.choice([500, 1500, 3000]), 900, azar.choice([20, 100, 300]), azar.choice([1, 3, 7]),
                                azar.choice([0, 30, 100, 300]), azar.choice([1, 3]), azar.randrange(99999), azar.choice([100, 300, 1000]), azar.choice([1, 2, 4]))
                if r is not None:
                    break
            if r is None:
                return None
            camino += r
            for b in r:
                d.aplica(b)
            d.desde_aqui()
        t = teclas([(b & 15, b >> 4) for b in camino])
        r = juega(self.e, t) if t else (0, 0)
        return t[:r[1]] if r[0] == 1 else None


# En el 23, los cuatro hoyos de los circuitos de dentro van antes: para entrar en ellos hace falta otra bola que choque.
PRIMERO = {23: ((10, 7), (14, 20), (14, 7), (10, 20))}


def teclas(pasos):
    """De posturas y sueltas a una tecla por vuelta, con las menos posibles: programacion dinamica sobre las dos familias de
    agujas (bit 0 izquierda, bit 1 derecha); en la primera vuelta, ninguna. None si no hay manera."""
    SUELTA = {1: ABAJO, 2: ARRIBA, 3: RETURN}
    f, atras = {0: 0}, []
    for n, (m, s) in enumerate(pasos):
        g, de = {}, {}
        for p, c in f.items():
            for q, k, x in ([(p, SUELTA[s], 1)] if s else [(p, NADA, 0)] + ([(p ^ 1, IZQUIERDA, 1), (p ^ 2, DERECHA, 1)] if n else [])):
                if m >> q & 1 and c + x < g.get(q, 1 << 30):
                    g[q], de[q] = c + x, (p, k)
        if not g:
            return None
        f = g
        atras.append(de)
    p = min(f, key=f.get)
    out = []
    for de in reversed(atras):
        p, k = de[p]
        out.append(k)
    return bytes(reversed(out))


def juega(e, tec):
    """Aplica una tecla por vuelta; devuelve (resultado, vueltas usadas)."""
    m = Modelo(e)
    for i, k in enumerate(tec):
        r = m.vuelta(k)
        if r:
            return r, i + 1
    return 0, len(tec)


if __name__ == "__main__":
    # modelo.py <escenario> [semilla]: busca una solucion
    import random
    e, azar = int(sys.argv[1]), random.Random(int(sys.argv[2]) if len(sys.argv) > 2 else 1)
    while True:
        t = Modelo(e).resuelve(azar, PRIMERO.get(e, ()))
        if t:
            print(e, len(t), "vueltas,", sum(map(bool, t)), "teclas", "".join(map(str, t)))
            break
