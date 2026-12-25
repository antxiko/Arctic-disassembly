#!/usr/bin/env python3
"""Busca soluciones mas cortas que las de tools/soluciones.txt (vueltas + 10 por tecla) con tools/modelo.py y las cambia si las hay.
Uso: afina.py <minutos> <semilla> <salida> [escenario ...]"""
import os
import random
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import modelo as M  # noqa: E402
import soluciones as S  # noqa: E402


def nota(t):
    return len(t) + 10 * sum(map(bool, t)) + (10 ** 6 if t[0] else 0)


if __name__ == "__main__":
    fin, azar, sal = time.time() + 60 * float(sys.argv[1]), random.Random(int(sys.argv[2])), sys.argv[3]
    mejor, cuales, probadas, i = S.lee(), list(map(int, sys.argv[4:])) or list(range(31)), 0, 0
    while time.time() < fin:
        e = cuales[i % len(cuales)]
        i += 1
        t = M.Modelo(e).resuelve(azar, M.PRIMERO.get(e, ()))
        probadas += t is not None
        if t and nota(t) < nota(mejor[e]):
            print(e, "%d vueltas y %d teclas -> %d y %d" % (len(mejor[e]), sum(map(bool, mejor[e])), len(t), sum(map(bool, t))), flush=True)
            mejor[e] = t
            with open(sal, "a", encoding="utf-8") as f:
                f.write("%d %s\n" % (e, "".join(map(str, t))))
    print("intentos", i, "resueltos", probadas)
