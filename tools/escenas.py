#!/usr/bin/env python3
"""Los GIF: cada cuadro lo dibuja tools/dibujos.py desde la ROM, con las reglas de tools/modelo.c; el cartucho no interviene (los
tests comparan esos mismos cuadros con su VRAM). Ritmo: a velocidad 2, siete cuadros de 1/60 s por vuelta (b01:81CC).

Uso: escenas.py <carpeta> [nombre ...]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import dibujos as D  # noqa: E402
import formatos as F  # noqa: E402
import soluciones  # noqa: E402

VUELTA = 7                 # cuadros por vuelta a velocidad 2: 11 - 2 x 2


def colores(e):
    return F.paleta(2 if F.ficha(e)["paleta"] else 0)


class Rollo:
    """Va juntando imagenes con su duracion en cuadros de 1/60 s y escribe el GIF; el tiempo se redondea acumulado."""

    def __init__(self):
        self.im, self.t = [], []

    def pon(self, indices, pal, cuadros, zona=None, escala=1):
        from PIL import Image
        m = Image.frombytes("P", (512, 212), indices).resize((512, 424), 0)
        if zona:
            m = m.crop(zona)
        if escala != 1:
            m = m.resize((m.size[0] * escala, m.size[1] * escala), 0)
        m.putpalette([v for c in pal for v in c] + [0] * (768 - 3 * len(pal)))
        if self.im and self.im[-1].tobytes() == m.tobytes() and self.im[-1].getpalette() == m.getpalette():
            self.t[-1] += cuadros
            return
        self.im.append(m)
        self.t.append(cuadros)

    def guarda(self, ruta):
        dur, ac, puesto = [], 0.0, 0
        for c in self.t:
            ac += c * 100 / 60
            dur.append(max(2, round(ac) - puesto) * 10)
            puesto += dur[-1] // 10
        # lo que no cambia respecto a la imagen anterior va transparente (color 16): el fichero queda en la quinta parte
        import numpy as np
        from PIL import Image
        sale, ant = [], None
        for m in self.im:
            v = np.frombuffer(m.tobytes(), np.uint8).reshape(m.size[1], m.size[0])
            if ant is None or ant[1] != m.getpalette():
                n = m.copy()
            else:
                n = Image.fromarray(np.where(v == ant[0], 16, v).astype(np.uint8), "P")
                n.putpalette(m.getpalette())
            sale.append(n)
            ant = (v, m.getpalette())
        sale[0].save(ruta, save_all=True, append_images=sale[1:], duration=dur, loop=0, optimize=False, disposal=1, transparency=16)
        print("%-34s %4d imagenes %6.1f s %5d KB" % (os.path.basename(ruta), len(self.im), sum(dur) / 1000, os.path.getsize(ruta) // 1024), flush=True)


def juega(e, tec, r, zona=None, escala=1, desde=0, hasta=None, cuadros=VUELTA):
    """Mete en el rollo las vueltas de una partida."""
    p, pal = D.Partida(e), colores(e)
    if not desde:
        r.pon(p.indices(), pal, 40, zona, escala)
    p.suelta()
    res = 0
    for i, k in enumerate(tec):
        res = p.vuelta(k)
        if i >= desde and (hasta is None or i < hasta):
            r.pon(p.indices(), pal, cuadros, zona, escala)
        if res:
            break
    return p, res


def fundido(r, p, pal, sale, paso=7):
    """b01:83ED y 8458: siete pasos; al salir, cada componente baja uno hasta 0; al entrar suben los que llegan al tope."""
    for k in range(1, 8):
        q = [tuple(max(0, round(c * 7 / 255) - k) * 255 // 7 for c in t) if sale else tuple(max(0, round(c * 7 / 255) - 7 + k) * 255 // 7 for c in t) for t in pal]
        r.pon(p.indices(), q, paso)


def solucion(e, ruta):
    r = Rollo()
    p, res = juega(e, soluciones.lee()[e], r)
    assert res == 1, (e, res)
    r.pon(p.indices(), colores(e), 60)
    r.guarda(ruta)


def derrota(ruta):
    """El escenario 27 sin tocar nada: en la vuelta 138 la azul choca con una roja, todas las de color se vuelven rojas y frenan."""
    r = Rollo()
    p, res = juega(27, bytes(400), r, desde=90)
    assert res == 2
    pal = colores(27)
    p.frena(True, lambda: r.pon(p.indices(), pal, VUELTA))
    D.derrota(p)
    r.pon(p.indices(), pal, 180)
    r.guarda(ruta)


def victoria(ruta):
    """El final del escenario 8: frenan, anochece, y la pantalla de la enhorabuena con el tiempo."""
    r, t = Rollo(), soluciones.lee()[8]
    p, res = juega(8, t, r, desde=len(t) - 25)
    pal = colores(8)
    p.frena(False, lambda: r.pon(p.indices(), pal, VUELTA))
    fundido(r, p, pal, True)
    q = D.Partida(31)
    D.tiempo(q, "000021")                      # lo que marca el cartucho ejecutado con esa partida, a velocidad 2
    pal = colores(31)
    fundido(r, q, pal, False)
    for _ in range(150):
        q.vuelta(0, frenando=True)
        r.pon(q.indices(), pal, VUELTA)
    r.guarda(ruta)


def carga(ruta):
    """Como se pinta un escenario a la vista (el 2): los tiempos, medidos en el cartucho ejecutado."""
    e, pal, r, p = 2, colores(2), Rollo(), D.Pantalla()
    f = lambda c: r.pon(p.indices(), pal, c)          # noqa: E731
    f(20)
    for i, o in enumerate((0, 0x80, 0x6A00, 0x6A80)):
        d, _ = F.imagen((8 if F.ficha(e)["fondo"] else 4) + i)
        for y in range(0, 106):
            p.v[o + 256 * y:o + 256 * y + 128] = d[128 * y:128 * y + 128]
            if y % 27 == 26 or y == 105:
                f(75 if y == 105 else 4)
    p.tablero(e)
    f(20)
    p.ver = lambda y: f(7) if y % 5 == 4 else None        # 81 cuadros las sombras y 70 las vias, con dos capas
    p.vias(e)
    q = D.Partida(e)
    r.pon(q.indices(), pal, 120)
    r.guarda(ruta)


def suceso(que):
    """(escenario, vuelta, x, y en puntos de 256 x 212) de la primera vez que pasa algo en las soluciones, lejos del final."""
    for e, tec in sorted(soluciones.lee().items()):
        p = D.Partida(e)
        p.suelta()
        ant = p.m.bolas()
        for i, k in enumerate(tec):
            p.vuelta(k)
            b = p.m.bolas()
            sitios = []
            if que == "hoyo":
                sitios = [(8 * x, 8 * y) for c, x, y in p.parpadeo[0]]
            elif que == "flecha":
                sitios = [(8 * x, 8 * y) for c, x, y in p.luces[0] if c < 8]
            elif que == "tope":
                sitios = [(8 * x, 8 * y) for c, x, y in p.luces[0] if c == 8]
            elif que == "agujas" and k in (3, 4):
                r = F.rejilla(e)
                sitios = [(8 * x, 8 * y) for y in range(28) for x in range(32) if 0x20 <= r[y][x] < 0x40]
            elif que == "choque":
                for m in range(len(b)):
                    for n in range(m):
                        if abs(b[m][9] - b[n][9]) < 14 and abs(b[m][10] - b[n][10]) < 14 and all((b[q][3] - ant[q][3]) % 16 == 8 and not b[q][1] & 2 for q in (m, n)):
                            sitios.append((b[m][9], b[m][10]))
            ant = b
            sitios = [q for q in sitios if 40 < q[0] < 216 and 30 < q[1] < 180]
            if sitios and 12 < i < len(tec) - 25 and not (que == "hoyo" and set(tec[i:i + 20]) & {1, 2, 5}):
                return (e, i) + sitios[0]
    raise RuntimeError(que)


def detalle(que):
    def f(ruta):
        e, i, x, y = suceso(que)
        r = Rollo()
        juega(e, soluciones.lee()[e], r, (2 * x - 80, 2 * y - 60, 2 * x + 80, 2 * y + 60), 3, i - 10, i + 18)
        r.guarda(ruta)
        print("   mapa %d, vuelta %d" % (e, i))
    return f


def config(ruta):
    r, p = Rollo(), D.Pantalla()
    p.escenario(5)
    p.llegada(5)
    pal = colores(5)
    for n, v in [(5, 2)] * 2 + [(k, 2) for k in range(6, 13)] + [(12, 3)] * 2 + [(12, 2), (12, 1)] + [(12, 1)] * 2:
        q = D.Pantalla()
        q.v[:] = p.v
        D.config(q, n, v)
        r.pon(q.indices(), pal, 18, (0, 0, 176, 160), 3)
    r.guarda(ruta)


OTRAS = {"derrota": derrota, "victoria": victoria, "carga": carga, "config": config, "detalle_hoyo": detalle("hoyo"), "detalle_flecha": detalle("flecha"),
         "detalle_tope": detalle("tope"), "detalle_agujas": detalle("agujas"), "detalle_choque": detalle("choque")}


if __name__ == "__main__":
    c, quiero = sys.argv[1], sys.argv[2:]
    os.makedirs(c, exist_ok=True)
    for e in sorted(soluciones.lee()):
        if not quiero or "%02d" % e in quiero:
            solucion(e, os.path.join(c, "solucion_%02d.gif" % e))
    for n, f in OTRAS.items():
        if not quiero or n in quiero:
            f(os.path.join(c, n + ".gif"))
