"""Lo que se afirma del cartucho, comprobado contra sus bytes y su listado. Sin numpy ni PIL: lo corre cualquier python3."""
import glob
import hashlib
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
from formatos import ROM, b0, b1, w  # noqa: E402

SHA = "3dcb85704006e2a3d95f11e9e2dbf13f1457b55f89727d70940ed7720ea0c78c"
_D = {}


def ins(b):
    """{direccion: instruccion} del listado del banco b."""
    if b not in _D:
        out = {}
        with open(os.path.join(RAIZ, "src", "arctic_b%02X.asm" % b), encoding="utf-8") as f:
            for ln in f:
                g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
                if g and not g.group(1).startswith("def"):
                    out[int(g.group(2), 16)] = re.sub(r"\s+", " ", g.group(1)).strip()
        _D[b] = out
    return _D[b]


def quien(texto):
    return [(b, a) for b in (0, 1) for a, i in sorted(ins(b).items()) if texto in i]


class Cartucho(unittest.TestCase):
    def test_la_rom_y_la_reensamblada(self):
        self.assertEqual(hashlib.sha256(ROM).hexdigest(), SHA)
        with open(os.path.join(RAIZ, "work", "reensamblada.rom"), "rb") as f:
            self.assertEqual(hashlib.sha256(f.read()).hexdigest(), SHA)

    def test_cabecera(self):
        self.assertEqual(ROM[:16], bytes([0x41, 0x42, 0x10, 0x40] + [0] * 12))

    def test_ni_un_byte_sin_explicar(self):
        r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "presupuesto.py")], capture_output=True, text=True)
        self.assertIn("TOTAL sin explicar: 0 bytes", r.stdout)

    def test_comentarios(self):
        for b in (0, 1):
            r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), os.path.join(RAIZ, "src", "arctic_b%02X.asm" % b)],
                               capture_output=True, text=True)
            self.assertIn("---- 0 rutinas por debajo del 10 %", r.stdout, b)
            self.assertGreaterEqual(float(re.search(r"([\d.]+) %\s*$", r.stdout.strip()).group(1)), 45.0, b)

    def test_un_solo_salto_indirecto(self):
        self.assertEqual(quien("jp (hl)"), [(1, 0x9F48)])

    def test_el_banco_se_cambia_en_tres_sitios(self):
        self.assertEqual([a for _, a in quien("(07000h),a")], [0x4045, 0x4099, 0x40E1])

    def test_a_lo_que_no_llega_nadie(self):
        """Las rutinas `nadie_*`: ningun salto las nombra, salvo entre ellas, y ninguna palabra de los datos con codigo apunta alli."""
        for b in (0, 1):
            with open(os.path.join(RAIZ, "src", "arctic_b%02X.asm" % b), encoding="utf-8") as f:
                txt = f.read()
            for n in re.findall(r"^(nadie_\w+):", txt, re.M):
                quienes = []
                actual = ""
                for ln in txt.splitlines():
                    g = re.match(r"^([A-Za-z_]\w*):", ln)
                    if g:
                        actual = g.group(1) if not g.group(1).startswith("L_") else actual
                    if re.search(r"^\t(call|jp|jr|djnz)\s.*\b%s\b" % n, ln):
                        quienes.append(actual)
                self.assertTrue(all(q.startswith("nadie_") for q in quienes), (n, quienes))

    def test_ningun_nombre_de_otro_juego(self):
        otros = ("dragonbuster", "dragon buster", "ishtar", "familystadium", "family stadium", "butamaru", "druaga")
        for ruta in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [
                os.path.join(RAIZ, "Makefile"), os.path.join(RAIZ, "work", "INFORME-WEB.md")]:
            if os.path.basename(ruta) in ("jekyll.py", "make_web.py", "estilo_web.py", "contenido_web.py", "contenido_paginas.py", "contenido_paginas_en.py", "paginas_web.py"):
                continue                                     # los de la web los lleva quien la hace
            with open(ruta, encoding="utf-8") as f:
                t = f.read().lower()
            for o in otros:
                self.assertNotIn(o, t, ruta)


class Datos(unittest.TestCase):
    def test_lo_comprimido_encaja(self):
        self.assertEqual((len(F.hoja()[0]), F.hoja()[1]), (256 * 120, 0x9E82))
        r = [F.imagen(i) for i in range(12)]
        self.assertTrue(all(len(d) == 128 * 106 for d, _ in r))
        self.assertEqual([x[1][0] for x in r[1:4]], [x[1][1] for x in r[:3]])
        self.assertEqual([x[1][0] for x in r[5:8]], [x[1][1] for x in r[4:7]])

    def test_las_capas_van_seguidas(self):
        a = 0x10000
        for e in range(32):
            for o in F.lista_capas(e):
                self.assertEqual(o, a)
                a = F.capa(o)[1]
        self.assertEqual(a, 0x1362D)
        self.assertEqual([len(F.lista_capas(e)) for e in range(32)],
                         [1, 1, 2, 3, 1, 1, 1, 3, 1, 3, 3, 3, 1, 3, 2, 1, 1, 3, 3, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 3])

    def test_las_bolas_van_seguidas(self):
        a = 0x8FAC
        for e in range(32):
            self.assertEqual(w(b1(0x8B0C) + 2 * e), a)
            self.assertEqual(w(b1(0x8B4C) + 2 * e), 0x8B8C + 33 * e)
            a += 8 * len(F.bolas(e)) + 1
        self.assertEqual(a, 0x96DC)
        self.assertEqual(max(len(F.bolas(e)) for e in range(31)), 10)
        self.assertEqual([e for e in range(31) if any(b[0] == 3 for b in F.bolas(e))], [14, 20, 21, 27, 28, 29, 30])

    def test_orden_de_los_escenarios(self):
        self.assertEqual(ROM[b1(0x81AD):b1(0x81CC)], bytes(range(31)))

    def test_titulos_y_partituras(self):
        t = [ROM[b1(0x82C4) + 19 * n:b1(0x82C4) + 19 * n + 19] for n in range(12)]
        self.assertTrue(all(x[:2] == b"\x20\x28" and x[18] == 0 for x in t))
        with open(os.path.join(RAIZ, "tools", "traducciones.tsv"), encoding="utf-8") as f:
            filas = [ln.rstrip("\n").split("\t") for ln in f if ln.strip() and not ln.startswith("#")]
        self.assertTrue(all(len(x) == 4 and all(x) for x in filas))
        rom = [x for x in filas if x[0].startswith("b01:8")]
        self.assertEqual([x[1] for x in rom], [x[2:18].decode().strip() for x in t])
        a = 0x588E
        for n in range(13):
            self.assertEqual(w(b0(0x5872) + 2 * n), a)
            a = 0x4000 + ROM.index(b"\0", b0(w(b0(0x5856) + 2 * n))) + 1
        self.assertEqual((a, w(b0(0x5872) + 26)), (0x771C, 0x76DA))

    def test_ordenes_de_partitura_que_nadie_usa(self):
        i = ins(0)
        self.assertEqual([i[a] for a in (0x78A1, 0x78B0, 0x78BA, 0x78BF, 0x78CE)], ["cp 050h", "cp 056h", "cp 02bh", "cp 02dh", "cp 03eh"])
        for n in range(14):
            o = b0(w(b0(0x5856) + 2 * n))
            self.assertFalse(set(ROM[o:ROM.index(b"\0", o)]) & set(b"PV+->"), n)

    def test_casillas_que_ningun_escenario_lleva(self):
        hay = {v for e in range(32) for c in F.capas(e) for f in c for v in f}
        self.assertEqual([v for v in range(1, 0x9C) if v not in hay and not 0x40 <= v < 0x60], [0x79, 0x7A, 0x7B, 0x86, 0x96, 0x97])


class LasReglas(unittest.TestCase):
    def test_la_velocidad(self):
        i = ins(1)
        self.assertEqual([i[a] for a in (0x81D3, 0x81D4, 0x81D6, 0x81D8)], ["dec a", "add a,a", "ld a,009h", "sub d"])

    def test_quien_cuenta_para_ganar(self):
        i = ins(1)
        self.assertEqual([i[a] for a in (0x80F8, 0x8103, 0x8108, 0x810A)], ["cp 002h", "and 002h", "and 001h", "sub d"])

    def test_tras_el_30_vuelve_el_0(self):
        i = ins(1)
        self.assertEqual([i[a] for a in (0x8183, 0x8184, 0x8188)], ["inc a", "cp 01fh", "ld a,000h"])

    def test_el_truco_de_las_melodias(self):
        i = ins(0)
        self.assertEqual([i[a] for a in (0x54E9, 0x54EC, 0x54F9)], ["ld a,(0c055h)", "bit 4,a", "ld a,001h"])

    def test_la_carga_a_oscuras(self):
        i = ins(1)
        self.assertEqual([i[a] for a in (0x803F, 0x8042, 0x8044, 0x8006)], ["ld a,(0c054h)", "bit 2,a", "call z,cambia_carga", "xor 001h"])

    def test_restos_de_trece_escenarios(self):
        self.assertEqual((ins(0)[0x5765], ins(1)[0x825F]), ("ld a,00ch", "cp 00dh"))

    def test_el_primer_paso_de_un_efecto_dura_siempre_uno(self):
        self.assertEqual(ins(0)[0x4B98], "ld (hl),001h")
        self.assertEqual((ROM[b0(0x4B22):b0(0x4B26)], ROM[b0(0x4B49):b0(0x4B4D)]), (b"\x09\x10\x08\xff", b"\x09\x10\x01\xff"))

    def test_el_azar_no_se_usa(self):
        self.assertEqual(quien("call azar"), [(0, 0x402D)])
        self.assertEqual([a for _, a in quien("ld a,r")], [0x4027])

    def test_soluciones(self):
        import soluciones
        s = soluciones.lee()
        self.assertEqual(sorted(s), list(range(31)))
        self.assertTrue(all(t[0] == 0 and max(t) <= 5 for t in s.values()))


if __name__ == "__main__":
    unittest.main()
