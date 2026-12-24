#!/usr/bin/env python3
"""Compara lo que dibuja tools/pinta.py desde la ROM con la VRAM del cartucho ejecutado.

Uso: coteja.py        las pantallas de salida de las diez pruebas y los atletas en siete pruebas jugadas
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import vdp  # noqa: E402
from partida import Partida  # noqa: E402
from pinta import REGS, Pantalla  # noqa: E402

CAMPO = {1: 0xE1D0, 2: 0xE240}


def distintos(g, p):
    a, b = (vdp.tela(bytes(v), REGS, False) for v in (g.vdp.vram, p.v))
    return sum(x != y for f, h in zip(a, b) for x, y in zip(f, h))


def salida(g, k):
    """La pantalla con la que empieza la prueba k, montada desde la ROM."""
    p = Pantalla()
    p.tribuna(g.mem[0xE2BB])
    p.decorado(k, g.mem[0xE2D7])
    p.fondo(k, g.mem[0xE2FD])
    p.rotulos(k)
    p.logotipo(0)
    for j in (1, 2):
        if g.mem[CAMPO[j]] & 0x80 and (j == 1 or k in (1, 5, 6, 10)):
            p.raya(j, g.raya(j))
    return p


def salidas():
    """{prueba: puntos distintos} de las diez pantallas de salida, sin los sprites."""
    g, r = Partida(practica=True), {}
    for k in range(1, 11):
        while g.prueba != k:
            g.toca("select")
        g.cuadros(20)
        r[k] = distintos(g, salida(g, k))
    return r


def listones(k, cuantos):
    """{altura: puntos distintos} del liston y la colchoneta ya parados. La altura se escribe en 0xE2D7 antes de montar."""
    r = {}
    for n in range(cuantos):
        g = Partida(practica=True)
        while g.prueba != k - 1:
            g.toca("select")
        g.pulsa("select")
        g.hasta(0x0CFC, lambda h: h.prueba == k)
        g.mem[0xE2D7] = n
        g.pulsa()
        g._sale()
        g.hasta_que(lambda: g.mem[0xE1D0] & 0x20)
        g.corre[1] = False
        for _ in range(6):
            g.avanza()
        p = salida(g, k)
        p.nombres_liston(k, g.mem[0xE1D2])
        a, b = (vdp.tela(bytes(v), REGS, False) for v in (g.vdp.vram, p.v))
        # la franja del liston: a la derecha del atleta y por encima del marcador
        r[n] = sum(a[y][x] != b[y][x] for y in range(48, 156) for x in range(0x60, 256))
    return r


class Atletas:
    """De camara: en cada cuadro compara los doce sprites del atleta con los montados desde la ROM."""
    def __init__(self, g, jugadores=(1,)):
        self.g, self.j = g, jugadores
        self.vistos, self.bien, self.mal = {}, 0, 0

    def __call__(self, g):
        for j in self.j:
            b = 0xE180 if j == 1 else 0xE1F0
            m = g.mem
            if not m[b] & 0x80 or m[b + 0x1F] & 0x81 or not m[b + 0x1C]:
                continue
            k, i = m[b + 0x1B], m[b + 0x1C] - 1
            s, _ = F.postura(k)
            if i >= len(s):
                continue
            p = Pantalla.__new__(Pantalla)
            p.v = bytearray(0x4000)
            banco = 0 if m[b + 0x1F] & 0x10 else 1
            p.atleta(j, s[i], m[b + 0x0A], m[b + 0x06], m[0xE2D6], banco, bool(m[0xE2AE]))
            sat = 0x1B40 if j == 1 else 0x1B08
            pat = (0x3800 if j == 1 else 0x3B00) + 0x180 * banco
            v = g.vdp.vram
            ok_p = v[pat:pat + 0x180] == p.v[pat:pat + 0x180]
            ok_s = all(m[b + 0x20 + 4 * n + q] == p.v[sat + 4 * n + q] for n in range(12) for q in (2, 3))
            ok_x = m[b + 0x20:b + 0x50] == p.v[sat:sat + 48]
            if ok_p and ok_s and ok_x:
                self.bien += 1
                self.vistos[k, i] = self.vistos.get((k, i), 0) + 1
            else:
                self.mal += 1
                self.fallo = (g.cuadro, j, k, i, ok_p, ok_s, ok_x)


def juega(k, cam=None):
    g = Partida(practica=True)
    g.ve_a(k)
    a = Atletas(g)
    g.cam = a
    if k in (2, 3, 7, 9):
        g.a_la_raya()
    elif k == 4:
        g.altura()
    elif k == 8:
        g.pertiga()
    elif k == 6:
        g.vallas(espera=0)
    return a


if __name__ == "__main__":
    print("pantallas de salida, puntos distintos:", salidas())
    print("liston de altura:", listones(4, 7), "de pertiga:", listones(8, 12), flush=True)
    vistos = set()
    for k in (2, 3, 4, 6, 7, 8, 9):
        a = juega(k)
        vistos |= set(a.vistos)
        print("prueba", k, "cuadros iguales", a.bien, "distintos", a.mal, getattr(a, "fallo", ""), flush=True)
    print("posturas vistas:", sorted({k for k, _ in vistos}), len(vistos), "dibujos")
