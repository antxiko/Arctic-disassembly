#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas desde la ROM con tools/dibujos.py. Las de SCREEN 7 salen a 512 x 424 (un punto del VDP mide la
mitad de ancho que de alto) y, las grandes, tambien reducidas a la mitad (_peq).

Uso: imagenes.py <carpeta>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import dibujos as D  # noqa: E402
import formatos as F  # noqa: E402
from formatos import ROM  # noqa: E402

C = None


def guarda(im, nombre, peq=False):
    im.save(os.path.join(C, nombre + ".png"), optimize=True)
    if peq:
        from PIL import Image
        im.resize((im.size[0] // 2, im.size[1] // 2), Image.BOX).save(os.path.join(C, nombre + "_peq.png"), optimize=True)


def pantalla(p, pal, pag=0):
    return p.foto(pal, pag).resize((512, 424), 0)


def colores(e):
    return F.paleta(2 if F.ficha(e)["paleta"] else 0)


def puntos(datos, an, pal, ex=1, ey=2, claro=None):
    """Bytes de SCREEN 7 a imagen; `claro` es el color que se deja transparente."""
    from PIL import Image
    b = b"".join(bytes((v >> 4, v & 15)) for v in datos)
    im = Image.new("RGBA", (2 * an, len(datos) // an))
    im.putdata([(0, 0, 0, 0) if v == claro else tuple(pal[v]) + (255,) for v in b])
    return im.resize((im.size[0] * ex, im.size[1] * ey), 0)


def recorte(p, x, y, an=12, al=12, pag=0):
    return b"".join(bytes(p.v[(pag << 16) + (y + j) * 256 + x:(pag << 16) + (y + j) * 256 + x + an]) for j in range(al))


def fila(ims, hueco=8):
    from PIL import Image
    o = Image.new("RGBA", (sum(i.size[0] + hueco for i in ims) - hueco, max(i.size[1] for i in ims)))
    x = 0
    for i in ims:
        o.paste(i, (x, 0))
        x += i.size[0] + hueco
    return o


def main(carpeta):
    global C
    from PIL import Image
    C = carpeta
    os.makedirs(C, exist_ok=True)
    pal = F.paleta(0)
    # la presentacion, en SCREEN 8
    im = Image.frombytes("P", (256, 212), D.titulo())
    im.putpalette([v for c in D.COLOR8 for v in c])
    im = im.convert("RGB")
    im.save(os.path.join(C, "titulo_real.png"), optimize=True)
    im.resize((512, 424), 0).save(os.path.join(C, "titulo.png"), optimize=True)
    # los dos fondos, con sus paletas
    for n, b, pa in (("fondo_galaxias", 4, 0), ("fondo_galaxias_paleta2", 4, 2), ("fondo_asteroides", 8, 0)):
        p = D.Pantalla()
        p.fondo(b)
        guarda(pantalla(p, F.paleta(pa)), n, True)
    # los escenarios, y la via sola de cada capa
    for e in range(31):
        p = D.Pantalla()
        p.escenario(e)
        p.llegada(e)
        p.bolas(e)
        guarda(pantalla(p, colores(e)), "escenario_%02d" % e, True)
    q = D.enhorabuena("000021")
    q.bolas(31)
    guarda(pantalla(q, colores(31)), "enhorabuena", True)
    p = D.Pantalla()
    p.escenario(5)
    p.llegada(5)
    D.config(p, 5, 2)
    guarda(pantalla(p, colores(5)), "config", True)
    p = D.Pantalla()
    p.v[:] = bytes(131072)
    D.config(p, 0, 2)
    guarda(puntos(recorte(p, 0, 0, 0x58, 0x50), 0x58, pal, 3, 6).convert("RGB"), "config_cuadro")
    # las hojas: normal, sombras, y las dos tenidas
    h = F.hoja()[0]
    guarda(puntos(h, 256, pal, 2, 4), "hoja_casillas")
    for n, t in (("hoja_sombras", D.SOMBRA), ("hoja_capa2", D.COLOR2), ("hoja_capa3", D.COLOR3)):
        if n == "hoja_sombras":
            d = h.translate(t)
        else:
            p = D.Pantalla()
            p.hoja()
            for o, k, fi in ((0, 0xC00, 1), (0x0C30, 0xD0, 12), (0x1800, 0x1800, 1), (0x3C00, 0xC00, 1), (0x486C, 0x18, 12), (0x5400, 0x60, 12), (0x6000, 0xC00, 1)) + (
                    ((0x3060, 0xA0, 12),) if n == "hoja_capa2" else ()):
                p.tinta(1, o, k, fi, t)
            d = bytes(p.v[0x10000:0x10000 + len(h)])
        guarda(puntos(d, 256, pal, 1, 2, 0 if n != "hoja_sombras" else None), n)
    # las figuras sueltas, como las deja b01:8687 debajo de la pantalla
    p = D.Pantalla()
    p.hoja_de_bolas()
    fig = lambda k: puntos(recorte(p, k % 21 * 12, 212 + k // 21 * 12), 12, pal, 3, 6, 0)          # noqa: E731
    tabla = lambda a, k: (ROM[D.b1(a) + 2 * k] // 12) + (ROM[D.b1(a) + 2 * k + 1] - 212) // 12 * 21   # noqa: E731
    for k, n in enumerate(("naranja", "azul", "plateada", "roja")):
        guarda(fig(tabla(0xA20F, k)), "bola_" + n)
    guarda(fila([fig(tabla(0xA20F, k)) for k in range(4)]), "bolas")
    guarda(fila([fig(k) for k in range(4)]), "agujas_rojas")
    guarda(fila([fig(k) for k in range(4, 8)]), "agujas_azules")
    guarda(fila([fig(tabla(0xA453, k)) for k in range(9)]), "luces_apagadas")
    guarda(fila([fig(tabla(0xA40A, k)) for k in range(9)]), "luces_encendidas")
    guarda(fila([fig(tabla(0xA4B6, k)) for k in range(2)] + [fig(tabla(0xA63C, k)) for k in range(2)]), "hoyos_apagados_y_encendidos")
    guarda(fila([fig(tabla(0xA20F, k)) for k in range(4, 16)]), "vias_de_los_cruces")
    # piezas de via de la hoja que ningun escenario lleva
    p.hoja()
    guarda(fila([puntos(recorte(p, (k & 15) * 12, (k >> 4) * 12, pag=1), 12, pal, 3, 6, 0) for k in (0x49, 0x4A, 0x4B, 0x5E, 0x72, 0x73)]), "piezas_sin_usar")
    # cifras, rotulos y carteles
    guarda(fila([puntos(ROM[0xEEDA + 80 * k:0xEEDA + 80 * k + 80], 8, pal, 3, 6, 15) for k in range(10)], 4), "cifras")
    guarda(puntos(ROM[0xF1FA:0xFF0E], 0x6C, pal, 2, 4, 15), "rotulo")
    guarda(puntos(ROM[0x14000:0x14B8E], 0x57, pal, 2, 4, 15), "cartel_derrota")
    guarda(puntos(ROM[0x14B8E:0x14E8E], 0x40, pal, 2, 4, 15), "rotulo_tiempo")
    # las letras y la lista de melodias
    im = Image.new("P", (16 * 8, 6 * 8))
    for c in range(96):
        for y, f in enumerate(D.letra(0x20 + c)):
            for x in range(8):
                if f >> x & 1:
                    im.putpixel((c % 16 * 8 + x, c // 16 * 8 + y), 1)
    im.putpalette([0, 0, 0, 255, 255, 255])
    guarda(im.convert("RGB").resize((512, 192), 0), "letras")
    im = Image.new("RGB", (256, 12 * 16))
    for n in range(12):
        v = Image.frombytes("P", (256, 212), D.lista(n))
        v.putpalette([c for q in F.paleta(3) for c in q])
        im.paste(v.convert("RGB").crop((0, 76, 256, 92)), (0, 16 * n))
    guarda(im.resize((512, 384), 0), "lista_titulos")
    v = Image.frombytes("P", (256, 212), D.lista(0))
    v.putpalette([c for q in F.paleta(3) for c in q])
    guarda(v.convert("RGB").resize((512, 424), 0), "lista_melodias")
    # las paletas
    im = Image.new("RGB", (16 * 32, 4 * 32))
    for k in range(4):
        for i, c in enumerate(F.paleta(k)):
            im.paste(c, (32 * i, 32 * k, 32 * i + 31, 32 * k + 31))
    guarda(im, "paletas")
    # los restos de dibujos anteriores que quedaron en la ROM
    d = F.resto(0x17477, 0x18000)
    guarda(puntos(d[:len(d) // 128 * 128], 128, pal, 2, 4).convert("RGB"), "resto_fondo")
    d = F.resto(0x9FD9, 0xA68B)
    d = bytes(-len(d) % 256) + d
    guarda(puntos(d, 256, pal, 2, 4).convert("RGB"), "resto_hoja")
    print(len(os.listdir(C)), "ficheros en", C)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
