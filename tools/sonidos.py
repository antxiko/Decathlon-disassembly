#!/usr/bin/env python3
"""Los sonidos de Decathlon, sacados ejecutando su propio motor: 0x3CEB para pedirlo y 0x3CEE en cada cuadro, a 60 por
segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py. El 0 solo calla un canal; el 6 no lo pide nadie, y el 8 es
la segunda voz del 1, que lo pone en marcha.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

NOMBRES = {1: "s1_mil_puntos", 2: "s2_pisada_atleta_1", 3: "s3_pisada_atleta_2", 4: "s4_toca_el_suelo",
           5: "s5_disparo_de_salida", 6: "s6_sin_uso", 7: "s7_cae_el_liston", 8: "s8_segunda_voz"}


def captura(k):
    """Las escrituras al PSG, cuadro a cuadro, hasta que los tres canales quedan libres."""
    from cartucho_run import Cartucho
    g = Cartucho()

    def llama(d):
        g.sp = 0xE3C0
        g._push(0xFFF0)
        g.pc = d
        while g.pc != 0xFFF0:
            g.paso()
    llama(0x3CE8)
    g.a = k
    llama(0x3CEB)
    out = []
    while any(g.mem[0xE303 + 8 * c] for c in range(3)):
        g.psg_escr = []
        llama(0x3CEE)
        out.append(g.psg_escr)
        assert len(out) < 3000
    return out


def cola(c):
    """Cuadros de silencio que hacen falta: con envolvente, el sonido sigue sonando al acabarse sus ordenes."""
    r = {}
    for e in c:
        r.update(dict(e))
    return 90 if any(r.get(x, 0) & 0x10 for x in (8, 9, 10)) else 6


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for k, n in NOMBRES.items():
        c = captura(k)
        assert not ps.sonido_mudo(c), n
        ps.a_mp3(ps.sintetiza(c + [[]] * cola(c), 60, {7: 0xBF}), os.path.join(carpeta, n + ".mp3"))
        print(k, n, len(c), "cuadros, %.2f s" % (len(c) / 60))


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
