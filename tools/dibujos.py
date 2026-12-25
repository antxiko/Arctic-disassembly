#!/usr/bin/env python3
"""Las pantallas de Arctic dibujadas desde la ROM: transcripcion de las rutinas que las pintan, sobre una VRAM propia de dos
paginas de 256 lineas x 256 bytes (SCREEN 7: cada byte, dos puntos). No ejecuta el cartucho; tests/test_juego.py coteja el
resultado con la VRAM del cartucho ejecutado.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from formatos import ROM, b0, b1, w  # noqa: E402

SOMBRA = bytes((0x30 if v >> 4 else 0) | (3 if v & 15 else 0) for v in range(256))           # b00:5176
# b00:50ED: la figura de la hoja para las casillas 0x80 a 0x9C
FIG80 = ROM[b0(0x50ED):b0(0x510A)]
# b01:8663: figura (columna de la hoja) de cada estado de una aguja: parejas (sin cambiar, cambiada)
AGUJAS = ROM[b1(0x8663):b1(0x8687)]


def _nibles(alto, bajo):
    """Tabla de un cambio de color, nible a nible (b01:8951 y 8A1C)."""
    return bytes(alto.get(v >> 4, v >> 4) << 4 | bajo.get(v & 15, v & 15) for v in range(256))


# b01:8951: segunda capa; b01:8A1C: tercera
COLOR2 = _nibles({8: 5, 0xA: 2, 0xB: 0xD, 0xD: 7, 0xC: 5}, {8: 5, 0xA: 2, 0xB: 0xD, 0xD: 7, 0xC: 5})
COLOR3 = _nibles({8: 0xA, 0xB: 0xC, 0xE: 6, 0xC: 0xA}, {8: 0xA, 0xB: 0xC, 0xE: 6, 0xC: 0xA})


class Pantalla:
    def __init__(self):
        self.v = bytearray(131072)

    # -- lo que hace el VDP
    def tiras(self, pag, datos, tabla=None):
        self.v[pag << 16:(pag << 16) + len(datos)] = datos.translate(tabla) if tabla else datos

    def copia(self, x, sy, dx, dy, an=12, al=12):
        """HMMM, en bytes."""
        for j in range(al):
            self.v[(dy + j) * 256 + dx:(dy + j) * 256 + dx + an] = self.v[(sy + j) * 256 + x:(sy + j) * 256 + x + an]

    def calca(self, sx, sy, dx, dy, an=12, al=12):
        """LMMM con TIMP: el color 0 no pinta."""
        v = self.v
        an = min(an, 256 - dx, 256 - sx)
        for j in range(al):
            o, d = (sy + j) * 256 + sx, (dy + j) * 256 + dx
            for i in range(an):
                s = v[o + i]
                if s:
                    a, b = s & 0xF0, s & 15
                    k = v[d + i]
                    v[d + i] = (a or k & 0xF0) | (b or k & 15)

    def tinta(self, pag, desde, cuantos, filas, tabla):
        for j in range(filas):
            o = (pag << 16) + desde + 256 * j
            self.v[o:o + cuantos] = self.v[o:o + cuantos].translate(tabla)

    # -- las rutinas del juego
    def fondo(self, base):
        """Cuatro imagenes de 128 x 106 bytes desde la ROM: el titulo (0) o los fondos (4 y 8)."""
        for i, o in enumerate((0, 0x80, 0x6A00, 0x6A80)):
            d, _ = F.imagen(base + i)
            for y in range(106):
                self.v[o + 256 * y:o + 256 * y + 128] = d[128 * y:128 * y + 128]

    def recuadro(self, o, an, al):
        """b00:5426/5401: borde de color 3 y relleno de color 1."""
        for j in range(al):
            self.v[o + 256 * j:o + 256 * j + an] = b"\x33" * an if j in (0, al - 1) else b"\x33" + b"\x11" * (an - 2) + b"\x33"

    def dibujo(self, dir_, o, an, al):
        """b00:523C: un dibujo sin comprimir; el color 15 es transparente."""
        for j in range(al):
            for i in range(an):
                s, k = ROM[dir_ + an * j + i], self.v[o + 256 * j + i]
                self.v[o + 256 * j + i] = (k & 0xF0 if s >> 4 == 15 else s & 0xF0) | (k & 15 if s & 15 == 15 else s & 15)

    def tablero(self, e):
        """b00:529A: fondo, recuadros y rotulo."""
        f = F.ficha(e)
        self.fondo(8 if f["fondo"] else 4)
        for i, fila in enumerate(f["recuadros"]):
            al, o = 0x2D if i < 4 else 0x20, i * 0x2D00
            if fila[0]:
                self.recuadro(o, 0x0F, al)
                self.recuadro(o + 0x0F + 5 * 0x2D, 0x10, al)
            for k in range(1, 6):
                if fila[k]:
                    self.recuadro(o + 0x0F + (k - 1) * 0x2D, 0x2D, al)
        if f["rotulo"][0]:
            x, y = f["rotulo"]
            self.dibujo(0x0F1FA, (y * 256 + x) * 8, 0x6C, 0x1F)

    def casilla(self, v, x, y):
        """b00:50A0: la casilla v en el byte x, linea y."""
        if not v:
            return
        if v >= 0x80:
            v = FIG80[v - 0x80]
        elif v >= 0x60:
            v -= 0x30
        elif v >= 0x20:
            v = (v & 15) + 0x20
        self.calca((v & 15) * 12, 256 + (v >> 4) * 12, x, y)

    ver = None                      # si se pone, se llama despues de cada fila de casillas (la carga a la vista, en escenas.py)

    def pinta_capa(self, c, dx, dy, filas):
        for y in range(filas):
            for x in range(32):
                self.casilla(c[y][x], dx + 8 * x, dy + 8 * y)
            if self.ver:
                self.ver(y)

    def hoja(self, tabla=None):
        self.tiras(1, F.hoja()[0], tabla)

    def vias(self, e):
        """b00:4FE9 (las sombras) y 4E6E (las capas; la segunda y la tercera, de otro color)."""
        cs = F.capas(e)
        self.hoja(SOMBRA)
        for c in cs:
            self.pinta_capa(c, 6, 6, 25)
        self.hoja()
        for k, c in enumerate(cs[:3]):
            if k == 1:                                     # b01:88F8
                for o, n, fi in ((0, 0xC00, 1), (0x0C30, 0xD0, 12), (0x1800, 0x1800, 1), (0x3060, 0xA0, 12), (0x3C00, 0xC00, 1),
                                 (0x486C, 0x18, 12), (0x5400, 0x60, 12), (0x6000, 0xC00, 1)):
                    self.tinta(1, o, n, fi, COLOR2)
            if k == 2:                                     # b01:89CC
                self.hoja()
                for o, n, fi in ((0, 0xC00, 1), (0x0C30, 0xD0, 12), (0x1800, 0x1800, 1), (0x3C00, 0xC00, 1), (0x486C, 0x18, 12),
                                 (0x5400, 0x60, 12), (0x6000, 0xC00, 1)):
                    self.tinta(1, o, n, fi, COLOR3)
            self.pinta_capa(c, 0, 0, 26)

    def hoja_de_bolas(self):
        """b01:8687: debajo de la pantalla (linea 212) deja las casillas y las bolas que se mueven, y copia las 512 lineas... de
        la pagina 0 a la 1: el original limpio de donde se recuperan los sitios por los que pasa una bola."""
        self.hoja()
        x, y, p = 0, 212, b1(0x871A)
        while ROM[p] != 0xFF:
            v = ROM[p]
            self.copia((v & 15) * 12, 256 + (v >> 4) * 12, x, y)
            x, p = x + 12, p + 1
            if x == 252:
                x, y = 0, y + 12
        self.tinta(0, 0xE0CC, 0x30, 12, COLOR2)
        self.tinta(0, 0xEC00, 0x30, 12, COLOR3)
        self.copia(0, 0, 0, 256, 255, 212)

    def sprite(self, tabla, n, x, y, pag=0):
        """Una figura de la hoja de debajo de la pantalla: tabla de parejas (columna, linea) en el banco 1."""
        d, l = ROM[b1(tabla) + 2 * n], ROM[b1(tabla) + 2 * n + 1]
        self.calca(d, l, x, y + 256 * pag)

    def agujas(self, e, izq=0, der=0):
        """b00:4F34 y 4F68: las agujas, en las dos paginas; izq y der, el estado de cada familia."""
        r = F.rejilla(e)
        for y in range(28):
            for x in range(32):
                v, est = r[y][x], None
                if 0x20 <= v < 0x30 or v == 0x91:
                    i = b1(0x8683) if v == 0x91 else b1(0x8663) + 2 * (v - 0x20)
                    est = ROM[i + izq] + 4
                elif 0x30 <= v < 0x50 or v == 0x90:
                    i = b1(0x8685) if v == 0x90 else b1(0x8663) + 2 * (v - 0x30)
                    est = ROM[i + der]
                if est is not None and x:
                    for p in (0, 1):
                        self.calca(est * 12, 0xD4, 8 * x, 8 * y + 256 * p)

    def escenario(self, e):
        self.tablero(e)
        self.vias(e)
        self.hoja_de_bolas()
        self.agujas(e)

    def llegada(self, e):
        """b01:9708 y 809A: antes de empezar, los hoyos de las bolas de color parpadean: apagado y encendido encima."""
        for t, _, d, _, _, x, y, _ in F.bolas(e):
            if t < 2:
                x, y = {0: (x, y + 1), 8: (x, y - 1), 4: (x - 1, y)}.get(d, (x + 1, y))
                k = (F.rejilla(e)[y][x] & 1) ^ 1
                for tabla in (0xA4B6, 0xA63C):
                    for p in (0, 1):
                        self.sprite(tabla, k, 8 * x, 8 * y, p)

    def bolas(self, e):
        """b01:A10B: las bolas donde empiezan, por encima de todo."""
        for t, _, _, _, _, x, y, _ in F.bolas(e):
            self.sprite(0xA20F, t, 8 * x, 8 * y)

    # -- salida
    def indices(self, pag=0):
        o = bytearray()
        for b in self.v[pag << 16:(pag << 16) + 212 * 256]:
            o += bytes((b >> 4, b & 15))
        return bytes(o)

    def foto(self, pal, pag=0):
        from PIL import Image
        im = Image.frombytes("P", (512, 212), self.indices(pag))
        im.putpalette([v for c in pal for v in c])
        return im.convert("RGB")


class Partida(Pantalla):
    """Un escenario jugado, dibujado vuelta a vuelta como b01:80CE: las reglas las pone tools/modelo.c y aqui se pinta. No
    interviene el cartucho; tests/test_juego.py compara las dos paginas con las del cartucho en cada vuelta."""

    def __init__(self, e, modelo=None):
        super().__init__()
        import ctypes as ct
        import modelo as M
        self.e, self.m = e, modelo or M.Modelo(e)
        d = self.m.d
        self._luz, self._nl = ((ct.c_uint8 * 3) * 64).in_dll(d, "luz"), ct.c_int.in_dll(d, "n_luz")
        self._hoyo, self._nh = ((ct.c_uint8 * 3) * 64).in_dll(d, "hoyo"), ct.c_int.in_dll(d, "n_hoyo")
        self.escenario(e)
        self.v[0xFA00:0xFA80] = b"\xD9\0\0\0" * 32             # b00:4A29, los sprites fuera
        self.luces = [[] for _ in range(5)]                    # CC8C (la ultima), CD5C, CD89, CDB6, CDE3
        self.parpadeo = [[] for _ in range(12)]                # CF1E, CE10, CF4B, CE3D, CF78, CE6A, CFA5, CE97, CFD2, CEC4, CFFF, CEF1
        self.antes = None
        self.agujas_ahora = (0, 0)
        self.pinta_bolas()

    def _hoyos(self):
        return [tuple(self._hoyo[i]) for i in range(self._nh.value)]

    def las_dos(self, tabla, k, x, y):
        for p in (0, 1):
            self.sprite(tabla, k, 8 * x, 8 * y, p)

    def suelta(self):
        """80C8-80CB: al empezar se apagan los hoyos de salida."""
        self.m.d.hoyos_salida()
        for k, x, y in self._hoyos():
            self.las_dos(0xA4B6, k, x, y)

    def pinta_bolas(self):
        """b01:A10B y A22F: cada bola, en su sitio; si va por debajo de otra via, la via encima."""
        nuevo = []
        for i, b in enumerate(self.m.bolas()):
            x, y, v = b[9] - 4, b[10] - 4, b[5]
            if self.antes is not None and self.antes[i] != (x, y):          # el fondo, de la pagina 1
                ax, ay = self.antes[i]
                self.copia(ax, 256 + ay, ax, ay)
            nuevo.append((x, y))
            self.sprite(0xA20F, b[0], x, y)
            if v >= 0xC0:
                k = v & 15
                if b[3] in ROM[b1(0xA17A) + 2 * k:b1(0xA17A) + 2 * k + 2]:
                    self.sprite(0xA20F, 3 + k + {0: 0, 0x10: 4}.get(v & 0x30, 8), 8 * b[7], 8 * b[8])
        self.antes = nuevo

    def frena(self, perdido, foto):
        """b01:8A81 (y 8AEF si se ha perdido): el tope de velocidad baja de 7 a 2; con cada tope, una vuelta mas que con el anterior."""
        a = self.m.act
        if perdido:
            for i in range(self.m.n):
                if a[15 * i] < 2:
                    a[15 * i] = 3
        for tope in range(7, 1, -1):
            for i in range(self.m.n):
                a[15 * i + 2] = min(a[15 * i + 2], tope)
            for _ in range(8 - tope):
                self.vuelta(0, frenando=True)
                foto()

    def vuelta(self, tecla=0, frenando=False):
        d = self.m.d
        d.solo_teclas(tecla)
        ag = self.m.agujas()
        if ag != self.agujas_ahora:
            self.una_familia(0, ag) if ag[0] != self.agujas_ahora[0] else self.una_familia(1, ag)
            self.agujas_ahora = ag
        h = self._hoyos()
        if h:                                                  # A465: se vacian hoyos
            color = {1: 1, 2: 0}.get(tecla, 2)
            if color == 2:
                self.parpadeo = [[] for _ in range(12)]
            else:
                self.parpadeo = [[(2 if q[0] == color else q[0],) + tuple(q[1:]) for q in li] for li in self.parpadeo]
            for k, x, y in h:
                self.las_dos(0xA4B6, k, x, y)
        r = d.solo_bolas()
        luz, h = [tuple(self._luz[i]) for i in range(self._nl.value)], self._hoyos()
        if frenando:                                           # 8AAE: al frenar no se llama a A52E
            h = None
        # A52E: el parpadeo de los hoyos que se llenan
        P = self.parpadeo
        for i in (1, 5, 7, 9) if h is not None else ():
            for k, x, y in P[i]:
                if k != 2:
                    self.las_dos(0xA4B6, k, x, y)
        if h is not None:
            P = self.parpadeo = [h] + P[:11]
        for i in (0, 1, 5, 7, 9, 11) if h is not None else ():
            for k, x, y in P[i]:
                if k != 2:
                    self.las_dos(0xA63C, k, x, y)
        self.pinta_bolas()
        # A345: las flechas y los topes, encendidos cuatro vueltas
        L = self.luces
        for li in L[:4]:
            for k, x, y in li:
                self.las_dos(0xA453, k, x, y)
        self.luces = L = [luz] + L[:4]
        for li in L[:4]:
            for k, x, y in li:
                self.las_dos(0xA40A, k, x, y)
        return r

    def una_familia(self, der, ag):
        r = F.rejilla(self.e)
        for y in range(28):
            for x in range(1, 32):
                v = r[y][x]
                if not der and (0x20 <= v < 0x30 or v == 0x91):
                    k = ROM[(b1(0x8683) if v == 0x91 else b1(0x8663) + 2 * (v - 0x20)) + ag[0]] + 4
                elif der and (0x30 <= v < 0x50 or v == 0x90):
                    k = ROM[(b1(0x8685) if v == 0x90 else b1(0x8663) + 2 * (v - 0x30)) + ag[1]]
                else:
                    continue
                for p in (0, 1):
                    self.calca(k * 12, 0xD4, 8 * x, 8 * y + 256 * p)


# ------------------------------------------------------------------------------------------------ las demas pantallas
def titulo():
    """b00:5494: la presentacion, 256 x 212 bytes de SCREEN 8 (3 bits de verde, 3 de rojo y 2 de azul)."""
    p = Pantalla()
    p.fondo(0)
    return bytes(p.v[:212 * 256])


COLOR8 = [((i >> 2 & 7) * 255 // 7, (i >> 5) * 255 // 7, (i & 3) * 255 // 3) for i in range(256)]


def cifra(p, n, o):
    """b00:57FF: la cifra n en la direccion o de la VRAM."""
    p.dibujo(0x0EEDA + w(b0(0x5829) + 2 * n), o, 8, 10)


def config(p, escenario, velocidad):
    """b00:56C7: el cuadro de CONFIG con sus dos numeros, encima de lo que haya."""
    p.dibujo(0x0D35A, 0, 0x58, 0x50)
    for o, n in ((0x141A, escenario), (0x2E1A, velocidad)):
        cifra(p, n // 10, o)
        cifra(p, n % 10, o + 5)


def derrota(p):
    """b00:545A: el cartel, encima de lo que haya."""
    p.dibujo(0x14000, 0x5F54, 0x57, 0x22)


def tiempo(p, hhmmss):
    """b00:550F: el rotulo y HH MM SS."""
    p.dibujo(0x14B8E, 0x7854, 0x40, 0x0C)
    o = 0x7977
    for i in range(3):
        cifra(p, int(hhmmss[2 * i]), o)
        cifra(p, int(hhmmss[2 * i + 1]), o + 5)
        o += 0x0D


def enhorabuena(hhmmss):
    """b01:8136: el escenario 31 y el tiempo."""
    p = Pantalla()
    p.escenario(31)
    tiempo(p, hhmmss)
    return p


def letra(c):
    """Los ocho bytes de la letra de codigo c (b00:4268)."""
    o = b0(0x4442) + 8 * (c - 0x20 if c else 0)
    return ROM[o:o + 8]


def lista(n):
    """b01:8284: la pantalla de la melodia n (0 a 11): 256 x 212 indices de color de SCREEN 5."""
    t = b1(0x82C4) + 19 * n
    v = bytearray(256 * 212)
    o, texto = w(t), ROM[t + 2:ROM.index(b"\0", t + 2)]
    for k, c in enumerate(texto):
        for j, f in enumerate(letra(c)):
            for i in range(8):
                if f >> i & 1:                       # el bit 0 es el punto de la izquierda (b00:435B)
                    v[((o >> 7) + j) * 256 + (o & 127) * 2 + 8 * k + i] = 2
    return bytes(v)
