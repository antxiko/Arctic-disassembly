#!/usr/bin/env python3
"""Las musicas y los efectos, sacados ejecutando los dos motores del cartucho: b00:7748 pide una melodia y 7802 la hace sonar un
cuadro; b00:4AFF y 4B26 piden los efectos y 4BA0 los hace sonar. Lo que escriben al PSG (el unico chip que tocan) va a
tools/psg_sintesis.py. Una melodia que da vueltas se corta con fundido tras la segunda (o al empezarla, si dura mas de un minuto); la vuelta es el cuadro en que se
repite el estado entero del motor (las tres fichas de 42 bytes desde 0xC978 y las pilas de repeticiones desde 0xC9F6).

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

# numero que se le pasa a 7748 -> (fichero, titulo de la lista de b01:82C4)
MUSICAS = {1: ("musica_01_main", "ARCTIC MAIN BGM"), 2: ("musica_02_game", "ARCTIC GAME BGM"), 3: ("musica_03_game_over", "GAME OVER BGM"),
           4: ("musica_04_winner", "WINNER BGM"), 5: ("musica_05_ran_ran_ran", "RAN RAN RAN"), 6: ("musica_06_one_night_king", "ONE NIGHT KING"),
           7: ("musica_07_fighting_ball", "FIGHTING BALL!"), 8: ("musica_08_nori_nori", "NORI! NORI!"),
           9: ("musica_09_city_route_201", "CITY ROUTE 201"), 10: ("musica_10_final_touch_down", "FINAL TOUCH DOWN"),
           11: ("musica_11_children_plaza", "CHILDREN PLAZA"), 12: ("musica_12_pri_pri_hips", "PRI PRI HIPS !"),
           13: ("musica_13_abre_config", None), 14: ("musica_14_cierra_config", None)}
EFECTOS = {0x4AFF: "efecto_flecha", 0x4B26: "efecto_hoyo_y_choque"}
SITIO = 0xE000                      # RAM que el juego no usa, para el trocito que llama al motor


def _maquina(cod, para):
    from arctic_run import Arctic
    g = Arctic()
    g.hasta(0x4240)
    for i, b in enumerate(cod):
        g.mem[SITIO + i] = b
    g.z.pc, g.z.sp, g.z.iff = SITIO, 0xDF00, 0
    g.vr[1] &= 0xDF                 # sin la interrupcion del juego: los cuadros los da el bucle
    g.sonidos()
    g.hasta(SITIO + para)
    return g


def _saca(g):
    out = g.sonidos()
    assert all(c == 0 for _, c, _, _ in out)
    return [(r, v) for _, _, r, v in out]


def captura(n, tope=60 * 400):
    """(cuadros de escrituras al PSG, cuadro donde empieza la vuelta o None)."""
    # ld a,n / call 7748 / <PARA> nop / call 7802 / jr PARA
    g = _maquina([0x3E, n, 0xCD, 0x48, 0x77, 0x00, 0xCD, 0x02, 0x78, 0x18, 0xFA], 5)
    out, visto = [_saca(g)], {}
    for k in range(1, tope):
        g.hasta(SITIO + 5)
        out.append(_saca(g))
        if g.mem[0xC970] == 0xFF:   # 7822: nadie toca ya
            return out + [[]] * 20, None
        e = bytes(g.mem[0xC971:0xCA28])
        if e in visto:
            return out, visto[e]
        visto[e] = k
    raise RuntimeError("no acaba: %d" % n)


def captura_efecto(rutina):
    # call 4B4D / call 4BA0 / call rutina / <PARA> nop / call 4BA0 / jr PARA
    g = _maquina([0xCD, 0x4D, 0x4B, 0xCD, 0xA0, 0x4B, 0xCD, rutina & 255, rutina >> 8, 0x00, 0xCD, 0xA0, 0x4B, 0x18, 0xFA], 9)
    out = [_saca(g)]
    for _ in range(600):
        g.hasta(SITIO + 9)
        out.append(_saca(g))
        if not any(g.mem[0xC05A + 10 * i] for i in range(20)):
            return out + [[]] * 6
    raise RuntimeError("no acaba")


def notas(n):
    """La partitura de la melodia n tal como esta en la ROM: tres voces separadas por `:`."""
    import formatos as F
    a = F.b0(F.w(F.b0(0x5856) + 2 * n - 2))
    return F.ROM[a:F.ROM.index(b"\0", a)].decode("ascii").split(":")


def main(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, (f, t) in MUSICAS.items():
        cuadros, vuelta = captura(n)
        largo = len(cuadros)
        fund = 0
        if vuelta is not None:
            una = cuadros[vuelta + 1:]              # las largas, una vez y cinco segundos; las cortas, dos veces
            if len(una) > 3600:
                cuadros, fund = cuadros + una[:300], 300
            else:
                cuadros, fund = cuadros + una, min(300, len(una))
        assert not ps.sonido_mudo(cuadros), f
        ps.a_mp3(ps.sintetiza(cuadros, 60), os.path.join(carpeta, f + ".mp3"), fund)
        print("%-30s %-18s fichero %6.1f s; %s" % (f, t or "-", len(cuadros) / 60, "da la vuelta cada %.1f s (cuadro %d, %d cuadros)" % (
            (largo - 1 - vuelta) / 60, vuelta, largo - 1 - vuelta) if vuelta is not None else "acaba"), flush=True)
    for r, f in EFECTOS.items():
        c = captura_efecto(r)
        ps.a_mp3(ps.sintetiza(c, 60), os.path.join(carpeta, f + ".mp3"))
        print("%-30s %04X %d cuadros" % (f, r, len(c)), [x for x in c[:14]])


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
