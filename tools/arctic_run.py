#!/usr/bin/env python3
"""El cartucho ejecutado: tools/maquina.c compilado y manejado con ctypes. Solo coteja y graba: las imagenes las dibuja
tools/formatos.py desde la ROM.

Uso (como modulo):  g = Arctic(); g.hasta(0x54E9); g.foto().save("x.png")
Las direcciones de la ventana 0x8000 llevan el banco delante: 0x180CE es b01:80CE.
"""
import ctypes as ct
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)

FUENTE, DLL = os.path.join(AQUI, "maquina.c"), os.path.join(RAIZ, "work", "maquina.dll")
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
TECLAS = {"espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "ESC": (7, 2), "RETURN": (7, 7)}
JOY = {"arriba": 0, "abajo": 1, "izquierda": 2, "derecha": 3, "A": 4, "B": 5}


def rom():
    with open(os.path.join(RAIZ, "arctic.rom"), "rb") as f:
        return f.read()


def compila(dll, fuente, *extra):
    if not os.path.exists(dll) or os.path.getmtime(dll) < os.path.getmtime(fuente):
        subprocess.check_call([GCC, "-O2", "-shared", "-o", dll, fuente] + list(extra),
                              env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
    return ct.CDLL(dll)


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Arctic:
    def __init__(self, datos=None):
        d = self.d = compila(DLL, FUENTE)              # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)                # noqa: E731
        self.mem = v("ram", ct.c_uint8 * 65536)
        self.vram = v("vram", ct.c_uint8 * 131072)
        self.vr = v("vr", ct.c_uint8 * 64)
        self.pal = v("pal", (ct.c_uint8 * 3) * 16)
        self.teclas = v("teclas", ct.c_uint8 * 16)
        self.joy = v("joy", ct.c_int)
        self.psg = v("psg", ct.c_uint8 * 16)
        self.rtc = v("rtc", (ct.c_uint8 * 16) * 4)
        self.vistas, self.mide = v("vistas", ct.c_uint32 * 131072), v("mide", ct.c_int)
        self.z = v("z", Z)
        self._paradas, self._np = v("paradas", ct.c_int * 64), v("n_paradas", ct.c_int)
        self._parado, self._mal = v("parado", ct.c_int), v("desconocida", ct.c_int)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        ct.memmove(v("rom", ct.c_uint8 * 131072), datos or rom(), 131072)
        d.prepara()

    @property
    def cuadro(self):
        return self._cuadro.value

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def corre(self, n=1):
        """n cuadros del MSX."""
        self._np.value = 0
        k = self.d.corre(n)
        self._mira()
        return k

    def _mira(self):
        if self._mal.value >= 0:
            raise RuntimeError("no se lo que es: %X (pc %04X, cuadro %d)" % (self._mal.value, self.z.pc, self.cuadro))

    def hasta(self, *dirs, tope=6000):
        """Corre hasta que el programa pase por una de esas direcciones; devuelve cual."""
        for i, a in enumerate(dirs):
            self._paradas[i] = a
        self._np.value = len(dirs)
        self.d.corre(tope)
        self._np.value = 0
        self._mira()
        if self._parado.value <= 0:
            raise RuntimeError("no llega a %s en %d cuadros (pc %04X)" % ([hex(x) for x in dirs], tope, self.z.pc))
        return self._parado.value

    def tecla(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        v = 0x3F
        for q in que:
            v &= ~(1 << JOY[q])
        self.joy.value = v

    def colores(self):
        if self.vr[0] >> 1 & 7 == 7:                    # SCREEN 8: verde 3 bits, rojo 3, azul 2
            return [((i >> 2 & 7) * 255 // 7, (i >> 5) * 255 // 7, (i & 3) * 255 // 3) for i in range(256)]
        return [tuple(c * 255 // 7 for c in p) for p in self.pal]

    def indices(self):
        b = (ct.c_uint8 * (512 * 212))()
        self.d.pantalla(b)
        return bytes(b)

    def foto(self, ancho=512):
        """La pantalla en RGB: 512 x 212 (los puntos de SCREEN 7 son medio punto de ancho)."""
        from PIL import Image
        im = Image.frombytes("P", (512, 212), self.indices())
        im.putpalette([v for c in self.colores() for v in c])
        return im.convert("RGB")

    def sonidos(self):
        """[(ciclo, chip, registro, valor)] desde la ultima vez."""
        n = self._ns.value
        out = [(self._sont[i], self._son[i] >> 16, self._son[i] >> 8 & 255, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return out


BUCLE = 0x180CE          # principio de cada vuelta del juego


def partida(escenario=0, velocidad=None, arranca=True, pinta=False):
    """Del titulo al escenario pedido, solo con teclas: espacio; ESC abre el menu, arriba y derecha eligen, ESC lo empieza.
    Queda parado en la primera vuelta del juego."""
    g = Arctic()
    g.hasta(0x54E9)
    g.tecla("espacio")
    g.hasta(0x180A6)
    g.tecla()
    if escenario or velocidad:
        g.tecla("ESC")
        g.hasta(0x56F7)
        g.tecla()
        for _ in range(escenario):
            g.tecla("arriba")
            g.hasta(0x576C)
            g.tecla()
            g.hasta(0x56F7)
        for _ in range(abs((velocidad or 2) - 2)):
            g.tecla("derecha" if velocidad > 2 else "izquierda")
            g.hasta(0x5746, 0x5732)
            g.tecla()
            g.hasta(0x56F7)
        g.tecla("ESC")
        g.hasta(0x577F)
        g.tecla()
        if pinta:                     # el escenario pintado, sin bolas
            g.hasta(0x18089)
            return g
        g.hasta(0x180A9)
    if not arranca:
        return g
    g.tecla("RETURN")                 # 80B9: el escenario espera RETURN
    g.hasta(0x180C0)
    g.tecla()
    g.hasta(BUCLE)
    return g


def juega(g, tec, mira=None):
    """Juega un escenario desde BUCLE con una tecla por vuelta (0 a 5, como tools/soluciones.py), solo con el teclado. La tecla de
    cada vuelta se aprieta cuando la anterior ya se ha leido (80D4) y la recoge la interrupcion. Llama a mira(vuelta) con todo
    pintado. Devuelve "resuelto", "perdido" o "sigue"."""
    nombre = [None, "abajo", "arriba", "derecha", "izquierda", "RETURN"]
    for i, k in enumerate(tec):
        if i:
            q = g.hasta(BUCLE, 0x18128, 0x18190)
            if q != BUCLE:
                return "resuelto" if q == 0x18128 else "perdido"
        g.hasta(0x180D4)
        sig = tec[i + 1] if i + 1 < len(tec) else 0
        g.tecla(*([nombre[sig]] if sig else []))
        if mira:
            g.hasta(0x180E3)
            mira(i)
    q = g.hasta(BUCLE, 0x18128, 0x18190)
    return {BUCLE: "sigue", 0x18128: "resuelto", 0x18190: "perdido"}[q]


def completa(sols, velocidad=3, cuenta=None):
    """Los 31 escenarios seguidos desde el titulo, sin CONFIG mas que para la velocidad: RETURN empieza cada uno, espacio pasa al
    siguiente. Devuelve [(escenario, tiempo que ensenia)] y el escenario al que va despues del ultimo."""
    g = partida(0, velocidad)
    out = []
    for e in range(31):
        assert g.mem[0xCA27] == e and juega(g, sols[e]) == "resuelto", e
        g.hasta(0x18168)
        out.append((e, "%d%d:%d%d:%d%d" % tuple(g.mem[0xCA2A:0xCA30])))
        if cuenta:
            cuenta(out[-1])
        g.tecla("espacio")
        g.hasta(0x1817A)
        g.tecla()
        g.hasta(0x180A9)
        g.tecla("RETURN")
        g.hasta(0x180C0)
        g.tecla()
        g.hasta(BUCLE)
    return out, g.mem[0xCA27]
