"""El cartucho ejecutado (tools/maquina.c) contra lo que dibujan y calculan tools/dibujos.py y tools/modelo.c desde la ROM. Usa
numpy, PIL y el gcc de msys64; tarda unos minutos."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import arctic_run as A  # noqa: E402
import dibujos as D  # noqa: E402
import formatos as F  # noqa: E402
import soluciones  # noqa: E402

SOL = soluciones.lee()
VISIBLE = 212 * 256


def distintos(a, b, n=131072):
    a, b = bytes(a[:n]), bytes(b[:n])
    return 0 if a == b else sum(x != y for x, y in zip(a, b))


class Pantallas(unittest.TestCase):
    def test_presentacion(self):
        g = A.Arctic()
        g.hasta(0x54E9)
        self.assertEqual(g.vr[0] & 0x0E, 0x0E)
        self.assertEqual(distintos(D.titulo(), g.vram, VISIBLE), 0)

    def test_los_31_escenarios(self):
        """Los 128 KB de VRAM, con el escenario pintado y todavia sin bolas."""
        for e in range(1, 31):
            p = D.Pantalla()
            p.escenario(e)
            p.v[0xFA00:0xFA80] = b"\xD9\0\0\0" * 32
            self.assertEqual(distintos(p.v, A.partida(e, pinta=True).vram), 0, e)
        g = A.Arctic()
        g.hasta(0x54E9)
        g.tecla("espacio")
        g.hasta(0x18089)
        p = D.Pantalla()
        p.escenario(0)
        p.v[0xFA00:0xFA80] = b"\xD9\0\0\0" * 32
        self.assertEqual(distintos(p.v, g.vram), 0)

    def test_lista_de_melodias(self):
        g = A.Arctic()
        g.hasta(0x54E9)
        g.tecla("izquierda")
        for n in range(12):
            g.hasta(0x1829F)
            v = g.indices()
            self.assertEqual(D.lista(n), v[::2], n)
            g.tecla("RETURN")
            g.hasta(0x182AE)
            g.tecla()

    def test_config(self):
        g = A.partida(5, 3, arranca=False)
        g.tecla("ESC")
        g.hasta(0x56F7)
        p = D.Pantalla()
        p.escenario(5)
        p.llegada(5)
        D.config(p, 5, 3)
        self.assertEqual(distintos(p.v, g.vram, VISIBLE), 0)

    def test_paletas(self):
        """A la vista, la paleta se pone (804D) antes de leer la ficha (52BD): es la del ultimo tablero pintado. A oscuras, la suya."""
        for e in (0, 11, 20):
            self.assertEqual(A.partida(e, arranca=False).colores(), F.paleta(0), e)
        g = A.partida(8, 2)
        self.assertEqual(g.colores(), F.paleta(0))
        self.assertEqual(A.juega(g, SOL[8]), "resuelto")
        g.hasta(0x18168)
        g.tecla("espacio")
        g.hasta(0x180A9)
        self.assertEqual((g.mem[0xCA27], F.ficha(9)["paleta"], g.colores()), (9, 0, F.paleta(2)))
        g = A.partida(0, arranca=False)
        g.tecla("ESC")
        g.hasta(0x56F7)
        for _ in range(11):
            g.tecla("arriba")
            g.hasta(0x576C)
            g.tecla()
            g.hasta(0x56F7)
        g.tecla("ESC")                                       # y se deja apretada mientras carga: a oscuras
        g.hasta(0x18047)
        g.tecla()
        g.hasta(0x180A9)
        self.assertEqual((g.mem[0xCA26], g.colores()), (1, F.paleta(2)))


class Partidas(unittest.TestCase):
    def test_los_31_resueltos_y_dibujados(self):
        """Cada solucion, en el cartucho y solo con teclas: acaba resuelta, y en cada vuelta las fichas de las bolas y los 128 KB de
        VRAM son los que salen de tools/modelo.c y tools/dibujos.py."""
        vueltas = 0
        for e in range(31):
            g, p = A.partida(e, 3), D.Partida(e)
            p.suelta()

            def mira(i):
                p.vuelta(SOL[e][i])
                self.assertEqual(p.m.bolas(), [bytes(g.mem[0xCA53 + 15 * k:0xCA53 + 15 * k + 15]) for k in range(p.m.n)], (e, i))
                self.assertEqual(distintos(p.v, g.vram), 0, (e, i))
            self.assertEqual(A.juega(g, SOL[e], mira), "resuelto", e)
            vueltas += len(SOL[e])
        print("%d vueltas iguales" % vueltas)

    def test_la_partida_entera(self):
        """Del titulo al escenario 30, seguidos, solo con teclas; y despues del 30, otra vez el 0."""
        r, sigue = A.completa(SOL)
        self.assertEqual(([e for e, _ in r], sigue), (list(range(31)), 0))
        print(r)

    def test_derrota(self):
        """El 27 sin tocar nada."""
        g, p = A.partida(27, 2), D.Partida(27)
        p.suelta()
        self.assertEqual(A.juega(g, bytes(400), lambda i: p.vuelta(0)), "perdido")
        p.frena(True, lambda: None)
        g.hasta(0x1819B)
        self.assertEqual(distintos(p.v, g.vram), 0)
        D.derrota(p)
        g.hasta(0x181A3)
        self.assertEqual(distintos(p.v, g.vram), 0)
        g.tecla("espacio")
        g.hasta(0x180A9)
        self.assertEqual(g.mem[0xCA27], 27)                    # el mismo escenario

    def test_enhorabuena(self):
        g, p = A.partida(8, 2), D.Partida(8)
        p.suelta()
        A.juega(g, SOL[8], lambda i: p.vuelta(SOL[8][i]))
        p.frena(False, lambda: None)
        g.hasta(0x18133)
        self.assertEqual(distintos(p.v, g.vram), 0)
        g.hasta(0x18154)
        t = "".join(str(g.mem[0xCA2A + i]) for i in range(6))
        self.assertEqual(distintos(D.enhorabuena(t).v, g.vram, VISIBLE), 0)
        self.assertAlmostEqual(int(t), len(SOL[8]) * 7 / 60, delta=1.5)
        q = D.Partida(31)
        D.tiempo(q, t)
        g.hasta(0x18168)
        for i in range(120):
            g.hasta(0x18171)
            q.vuelta(0, frenando=True)
            self.assertEqual(distintos(q.v, g.vram, VISIBLE), 0, i)
            g.hasta(0x18168)


class Mandos(unittest.TestCase):
    def test_el_mando_en_el_titulo(self):
        g = A.Arctic()
        g.hasta(0x54E9)
        g.mando("izquierda")
        self.assertEqual(g.hasta(0x1826A, 0x18024), 0x1826A)
        g = A.Arctic()
        g.hasta(0x54E9)
        g.mando("A")
        self.assertEqual(g.hasta(0x1826A, 0x18024), 0x18024)

    def test_el_mando_no_empieza_el_escenario(self):
        """RETURN y ESC solo estan en el teclado."""
        g = A.partida(0, arranca=False)
        g.mando("A", "B", "arriba")
        g.corre(300)
        self.assertEqual(g.mem[0xCA54] & 4, 0)
        g.mando()
        g.tecla("RETURN")
        g.hasta(A.BUCLE)

    def test_apretada_cambia_en_cada_vuelta(self):
        g = A.partida(0, 2)
        g.tecla("derecha")
        o = []
        for _ in range(6):
            g.hasta(0x180D4)
            o.append(g.mem[0xCC3C])
            g.hasta(A.BUCLE)
        self.assertEqual(o[1:], [1 - x for x in o[:-1]])

    def test_esc_al_cargar_cambia_la_carga(self):
        g = A.partida(0, arranca=False)
        self.assertEqual(g.mem[0xCA26], 0)
        g.tecla("ESC")
        g.hasta(0x56F7)
        g.tecla()
        g.corre(5)
        g.tecla("arriba")
        g.hasta(0x576C)
        g.tecla("ESC")
        g.hasta(0x18047)
        self.assertEqual(g.mem[0xCA26], 1)
        g.tecla()
        g.hasta(0x18086)
        self.assertEqual(g.vr[1] & 0x40, 0)                    # todo pintado y la pantalla aun apagada
        g = A.partida(1, arranca=False)
        g.tecla("ESC")
        g.hasta(0x56F7)
        g.tecla()
        g.tecla("arriba")
        g.hasta(0x576C)
        g.tecla()
        g.hasta(0x56F7)
        g.tecla("ESC")
        g.hasta(0x577F)
        g.tecla()
        g.hasta(0x18069)
        self.assertEqual((g.mem[0xCA26], g.vr[1] & 0x40), (0, 0x40))   # sin ESC se ve pintar

    def test_ritmo(self):
        for v, n in ((1, 9), (2, 7)):
            g = A.partida(4, v)
            c = []
            for _ in range(80):
                c.append(g.cuadro)
                g.hasta(0x180CB + 0x10000 * 0, A.BUCLE)
            d = [b - a for a, b in zip(c[20:], c[21:])]
            self.assertEqual(max(set(d), key=d.count), n)


if __name__ == "__main__":
    unittest.main()
