#!/usr/bin/env python3
"""Los formatos de Arctic, leidos de la ROM: dibujos comprimidos, casillas, escenarios, bolas y melodias. Aqui no se ejecuta
nada del cartucho: cada funcion dice que rutina transcribe. Las direcciones de datos son LINEALES (0 a 0x1FFFF, la posicion en
la ROM), como las usa el juego (b00:40B1 parte la direccion en banco y ventana).
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "arctic.rom"), "rb") as _f:
    ROM = _f.read()

N_ESC = 32                       # 31 que se juegan (0 a 30) y el 31, el de la enhorabuena


def b0(a):                       # banco 0, en la ventana 0x4000
    return a - 0x4000


def b1(a):                       # banco 1, en la ventana 0x8000
    return a - 0x4000


def w(o):
    return ROM[o] | ROM[o + 1] << 8


# ------------------------------------------------------------------------------------------------ compresion
def tiras(o, mas=0):
    """b00:5119 / 5585 / 4DE6: control c; 0 acaba, 1-127 repite el byte siguiente c + mas veces, 128-255 copia (c - 128) + mas
    bytes. Devuelve (bytes, posicion tras el 0)."""
    out = bytearray()
    while True:
        c = ROM[o]
        o += 1
        if c == 0:
            return bytes(out), o
        if c < 128:
            out += bytes([ROM[o]]) * (c + mas)
            o += 1
        else:
            n = (c & 127) + mas
            out += ROM[o:o + n]
            o += n


def resto(o, fin):
    """Un trozo comprimido que se corta en `fin`, sin su 0 final."""
    out = bytearray()
    while o < fin and ROM[o]:
        c, o = ROM[o], o + 1
        if c < 128:
            out += bytes([ROM[o]]) * c
            o += 1
        else:
            out += ROM[o:min(fin, o + (c & 127))]
            o += c & 127
    return bytes(out)


def imagen(n):
    """b00:553C: el cuarto de pantalla n (0 a 11), 128 x 106 bytes por filas. Tabla en 567F: orden, ancho, alto, direccion."""
    t = b0(0x567F) + 6 * n
    orden, an, al = ROM[t:t + 3]
    d, fin = tiras(w(t + 3) + (ROM[t + 5] << 16))
    if orden == 0:                                      # 5579: por columnas
        d = bytes(d[x * al + y] for y in range(al) for x in range(an))
    return d, (w(t + 3) + (ROM[t + 5] << 16), fin)


def hoja():
    """b00:510A: la hoja de casillas y bolas, 256 bytes por linea (512 puntos de 16 colores)."""
    return tiras(0x8000)


# ------------------------------------------------------------------------------------------------ escenarios
def lista_capas(e):
    """Las direcciones de las capas del escenario e: b00:4CC9 lleva a una lista que acaba en 0xFFFF (y la ROM es la segunda mitad)."""
    p, out = w(b0(0x4CC9) + 2 * e), []
    while ROM[b0(p) + 1] != 0xFF:
        out.append(0x10000 + w(b0(p)))
        p += 2
    return out


def capa(o):
    """b00:4DBA: 32 x 30 casillas (C869 y C86A). El primer byte dice el orden: con el bit 7, por columnas."""
    d, fin = tiras(o + 1, 1)
    d = d[:960].ljust(960, b"\0")
    if ROM[o] & 0x80:
        d = bytes(d[x * 30 + y] for y in range(30) for x in range(32))
    return [d[32 * y:32 * y + 32] for y in range(30)], fin


def capas(e):
    """Las capas del escenario, sin sus dos primeras filas (el juego las lee desde C4E6)."""
    return [capa(o)[0][2:] for o in lista_capas(e)]


def rejilla(e):
    """b00:5079: la casilla de cada sitio (32 x 28). Donde se cruzan dos capas, 0xC0 + 0x10 x capa + la figura de la de arriba."""
    out, base = [[0] * 32 for _ in range(28)], 0xC0
    for c in capas(e):
        for y in range(28):
            for x in range(32):
                v = c[y][x]
                if v:
                    out[y][x] = (v & 15) + base if out[y][x] else v
        base = (base + 0x10) & 0xFF
    return out


def bolas(e):
    """b01:852C, tabla 8B0C: [tipo, estado, direccion, medida, altura, x, y, velocidad]"""
    p, out = b1(w(b1(0x8B0C) + 2 * e)), []
    while ROM[p] != 0xFF:
        out.append(list(ROM[p:p + 8]))
        p += 8
    return out


def ficha(e):
    """b00:529A, tabla b01:8B4C: 33 bytes: marcas (bit 0, paleta; bit 1, fondo), 30 recuadros y el sitio del rotulo en casillas."""
    p = b1(w(b1(0x8B4C) + 2 * e))
    f = ROM[p:p + 33]
    return dict(dir=p, paleta=f[0] & 1, fondo=f[0] >> 1 & 1, recuadros=[f[1 + 6 * i:7 + 6 * i] for i in range(5)], rotulo=(f[31], f[32]))


def reglas(v):
    """b01:99BD: lo que hace la casilla v: [(paso, direccion u orden, direccion nueva)]"""
    p, out = b1(w(b1(0x99BD) + 2 * v)), []
    while ROM[p] != 0xFF:
        out.append(tuple(ROM[p:p + 3]))
        p += 3
    return out


def paleta(n):
    """b01:84AC + 32 n: 16 parejas (rojo y azul, verde). La 0 y la 1, las de las partidas; la 2 (84EC); la 3, la de las melodias."""
    p = b1(0x84AC) + 32 * n
    return [((ROM[p + 2 * i] >> 4) * 255 // 7, (ROM[p + 2 * i + 1] & 7) * 255 // 7, (ROM[p + 2 * i] & 7) * 255 // 7) for i in range(16)]


if __name__ == "__main__":
    for i in range(12):
        d, r = imagen(i)
        print("imagen %2d %05X-%05X %d" % (i, r[0], r[1], len(d)))
    d, f = hoja()
    print("hoja 08000-%05X %d" % (f, len(d)))
    for e in range(N_ESC):
        print(e, [("%05X-%05X" % (o, capa(o)[1])) for o in lista_capas(e)], bolas(e), ficha(e)["fondo"], ficha(e)["paleta"], ficha(e)["rotulo"])
