#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado y jugado con las teclas o los mandos (tools/partida.py), sin tocar su memoria.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cartucho_run import Cartucho  # noqa: E402
from partida import Partida  # noqa: E402
from vdp import Gif  # noqa: E402

CADA = 3                                    # un fotograma cada tres cuadros: 20 por segundo


class Camara:
    def __init__(self):
        self.t, self.n, self.graba = [], 0, True

    def __call__(self, g):
        if self.graba and self.n % CADA == 0:
            self.t.append(g.foto(1))
        self.n += 1

    def guarda(self, ruta):
        while self.t[0].convert("RGB").getextrema() == ((0, 0),) * 3:  # la pantalla apagada mientras se monta
            self.t.pop(0)
        gf = Gif()
        for im in self.t:
            gf.pon(im, CADA)
        gf.guarda(ruta)
        print(os.path.basename(ruta), len(self.t), "fotogramas,", os.path.getsize(ruta) // 1024, "KB", flush=True)


def nueva(k, ritmo=3, jugadores=1, mandos=None):
    """En practica, en la prueba k, con la camara puesta desde que se ve la pantalla."""
    g = Partida(jugadores, practica=True, ritmo=ritmo, mandos=mandos)
    g.ve_a(k)
    g.cam = Camara()
    return g


def titulo(d):
    """La portada, 1 jugador y competicion, hasta la primera salida."""
    g, c = Cartucho(), Camara()
    g.hasta(0x00CA)
    g.cuadros(6)
    g.cuadros(300, c)
    for t in ("return", "1", "return"):
        g.pulsa(t); g.cuadros(6, c); g.pulsa(); g.cuadros(70, c)
    c.guarda(d + "titulo.gif")


def cien(d):
    g = nueva(1)
    g.carrera()
    g.cam.guarda(d + "p01_100_metros.gif")


def longitud(d):
    g = nueva(2)
    print(g.a_la_raya())
    g.cam.guarda(d + "p02_longitud.gif")


def peso(d):
    g = nueva(3)
    print(g.a_la_raya())
    g.cam.guarda(d + "p03_peso.gif")


def altura(d):
    g = nueva(4)
    print(g.altura())
    g.cam.guarda(d + "p04_altura.gif")


def cuatrocientos(d):
    """La salida y la llegada; el medio de la carrera no se graba."""
    g = nueva(5)
    larga(g, 300, 0x0350, d + "p05_400_metros.gif")


def larga(g, principio, metros, ruta):
    def corta(h):
        n = c.n
        c.graba = n < principio or h.w(0xE2BE) >= metros
        c(h)
    c, g.cam = g.cam, corta
    g.carrera()
    print(g.crono(), g.puntos(1), g.total(1))
    c.guarda(ruta)


def vallas(d):
    g = nueva(6)
    g.vallas(salta=lambda j, n: True)
    print(g.crono(), g.total(1))
    g.cam.guarda(d + "p06_vallas.gif")


def disco(d):
    g = nueva(7)
    print(g.a_la_raya())
    g.cam.guarda(d + "p07_disco.gif")


def pertiga(d):
    g = nueva(8)
    print(g.pertiga())
    g.cam.guarda(d + "p08_pertiga.gif")


def jabalina(d):
    g = nueva(9)
    print(g.a_la_raya())
    g.cam.guarda(d + "p09_jabalina.gif")


def mil_quinientos(d):
    """La salida, el paso por los 1300 metros (SPRINT) y la llegada."""
    g = nueva(10)

    def corta(h):
        m = h.w(0xE2BE)
        c.graba = c.n < 240 or 0x1290 <= m < 0x1320 or m >= 0x1480
        c(h)
    c, g.cam = g.cam, corta
    g.ritmo = 5
    g.carrera()
    print(g.crono(), g.total(1))
    c.guarda(d + "p10_1500_metros.gif")


def nulos(d):
    """Pisar la raya (SCRATCH), saltar tarde y tirar el liston (MISSED) y tropezar con las vallas."""
    g = nueva(2)
    j = g._sale()
    g._acaba(j)
    g.cam.guarda(d + "nulo_longitud.gif")
    g = nueva(4)
    j = g._sale()
    g.hasta_que(lambda: g.pos(j) >= 576)
    g.boton[j] = 3
    g.hasta_que(lambda: not g.mem[0xE032] & 1)
    g._acaba(j)
    g.cam.guarda(d + "nulo_altura.gif")
    g = nueva(8)
    g.pertiga(suelta=99)
    g.cam.guarda(d + "nulo_pertiga.gif")
    g = nueva(6)
    g.hasta_que(lambda: g.mem[0xE032] & 0x18)
    g.corre[1] = True
    while g.w(0xE2BE) < 5:
        g.avanza()
    g.cam.guarda(d + "tropiezo_vallas.gif")


def dos(d):
    """Dos jugadores con dos mandos."""
    g = nueva(1, ritmo={1: 3, 2: 4}, jugadores=2)
    g.carrera((1, 2))
    print(g.crono(), g.total(1), g.total(2))
    g.cam.guarda(d + "dos_jugadores.gif")
    g = nueva(6, ritmo={1: 3, 2: 4}, jugadores=2)
    g.vallas((1, 2), salta=lambda j, n: j == 1 or n % 3 != 1)
    print(g.crono(), g.total(1), g.total(2))
    g.cam.guarda(d + "dos_jugadores_vallas.gif")


ESCENAS = [titulo, cien, longitud, peso, altura, cuatrocientos, vallas, disco, pertiga, jabalina, mil_quinientos, nulos, dos]

if __name__ == "__main__":
    d = sys.argv[1].rstrip("/") + "/"
    os.makedirs(d, exist_ok=True)
    for f in ESCENAS:
        if not sys.argv[2:] or f.__name__ in sys.argv[2:]:
            f(d)
