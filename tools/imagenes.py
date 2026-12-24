#!/usr/bin/env python3
"""Las imagenes fijas y los atletas en movimiento, dibujados desde la ROM con tools/formatos.py y tools/pinta.py.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import vdp  # noqa: E402
from pinta import REGS, Pantalla, corre  # noqa: E402
from PIL import Image  # noqa: E402

VERDE, ROJO, CELESTE, AMARILLO, BLANCO, NEGRO = 12, 6, 7, 11, 15, 1
FICHERO = ["", "100_metros", "longitud", "peso", "altura", "400_metros", "vallas", "disco", "pertiga", "jabalina",
           "1500_metros"]
POSTURA = ["altura_quieto", "corre", "pasa_la_raya", "longitud_vuela", "longitud_cae", "longitud_foso", "altura_despega",
           "altura_de_espaldas", "altura_colchoneta", "pertiga_pasa", "pertiga_colchoneta", "salta_valla", "peso_lanzado",
           "peso_gira", "peso_quieto", "disco_quieto", "disco_gira", "disco_lanzado", "jabalina_quieto", "jabalina_corre",
           "jabalina_lanzada", "pertiga_quieto", "pertiga_corre", "pertiga_corre_bajada", "pertiga_sube",
           "pertiga_cabeza_abajo", "pertiga_suelta"]


def rgb(c):
    return vdp.PALETA[c]


def amplia(im, z):
    return im.resize((im.width * z, im.height * z), Image.NEAREST)


def tiras(b, columnas, alto, tinta, fondo):
    """Un dibujo guardado por columnas de 8 puntos y `alto` lineas."""
    im = Image.new("RGB", (8 * columnas, alto), rgb(fondo))
    for c in range(columnas):
        for f in range(alto):
            for x in range(8):
                if b[c * alto + f] & 0x80 >> x:
                    im.putpixel((8 * c + x, f), rgb(tinta))
    return im


def figura(fot, jugador=1, fondo=VERDE):
    im = Image.new("RGB", (56, 56), rgb(fondo))
    for x, y, g, c in reversed(F.dibujo(fot, jugador)):
        for i in range(32):
            for b in range(8):
                if g[i] & 0x80 >> b:
                    px, py = 8 + x + 8 * (i // 16) + b, 2 + y + i % 16
                    if c and 0 <= px < 56 and 0 <= py < 56:
                        im.putpixel((px, py), rgb(c))
    return im


def salida(k):
    """La pantalla con la que empieza cada prueba, con los atletas en su primera postura (0x1794 y 0x23FF)."""
    p = Pantalla()
    p.tribuna(0)
    p.decorado(k)
    p.fondo(k)
    p.rotulos(k)
    p.logotipo(0)
    quieto = {3: 14, 4: 0, 7: 15, 8: 21, 9: 18}.get(k, 0)
    desp = 5 if k in (3, 7) else 0
    p.atleta(1, F.postura(quieto)[0][0], 0x1E, 0x61, desp)
    if k in (1, 5, 6, 10):
        p.atleta(2, F.postura(quieto)[0][0], 0x1E, 0x2F)
        p.raya(2, 0x1E)
        p.raya(1, 0x1E)
    if k in (3, 7):
        p.raya(1, 0x1E + 0x40)
    return p.imagen()


def portada(postura):
    p = Pantalla()
    p.tribuna(0)
    p.fondo(0)
    p.logotipo(postura)
    p.atleta(1, F.postura(1)[0][0], 0x1E, 0x61)
    p.atleta(2, F.postura(1)[0][0], 0x1E, 0x2F)
    return p.imagen()


def liston(k, n):
    """El liston en su sitio definitivo, a la altura n, con su colchoneta."""
    p = Pantalla()
    p.tribuna(0)
    p.decorado(k, n)
    p.fondo(k, nombre=False)
    p.nombres_liston(k, 0x7E if k == 4 else 0x6E)
    return p.imagen().crop((0x60, 72, 0xD0, 156))


def hoja(ims, columnas, hueco=4, fondo=(0, 0, 0)):
    w, h = max(i.width for i in ims), max(i.height for i in ims)
    filas = (len(ims) + columnas - 1) // columnas
    s = Image.new("RGB", (columnas * (w + hueco) + hueco, filas * (h + hueco) + hueco), fondo)
    for n, i in enumerate(ims):
        s.paste(i, (hueco + n % columnas * (w + hueco), hueco + n // columnas * (h + hueco)))
    return s


def todo(d):
    os.makedirs(d, exist_ok=True)
    portada(0).save(d + "portada_activision.png")
    portada(8).save(d + "portada_copyright.png")
    for k in range(1, 11):
        salida(k).save(d + "salida_%02d_%s.png" % (k, FICHERO[k]))
    for k, n in ((4, 7), (8, 12)):
        hoja([liston(k, i) for i in range(n)], 4 if k == 8 else 7).save(d + "listones_%s.png" % FICHERO[k])
    # las 27 posturas: las de un solo dibujo, quietas; las demas, al ritmo del juego a velocidad 112
    fijas = []
    for k in range(F.N_POSTURAS):
        s, fin = F.postura(k)
        fijas.append(figura(s[0]))
        if len(s) == 1:
            amplia(figura(s[0]), 3).save(d + "postura_%02d_%s.png" % (k, POSTURA[k]))
            continue
        g = vdp.Gif()
        for fot in s:
            dur = fot[0]
            if k in (11, 13, 16):                                      # 0x190A: duracion + 7 - velocidad / 16
                dur = min(max(dur + (14 if k != 11 else 7) - 7, 1), 15 if k != 11 else 6)
            g.pon(amplia(figura(fot), 3), dur if k in (11, 13, 16) else 3)
        g.guarda(d + "postura_%02d_%s.gif" % (k, POSTURA[k]))
    hoja(fijas, 9).save(d + "posturas.png")
    amplia(hoja([figura(F.postura(1)[0][3], 1), figura(F.postura(1)[0][3], 2)], 2), 3).save(d + "atletas_1_y_2.png")
    # vallas
    v, a = F.desempaqueta(0x3B2F)
    t = F.desempaqueta(a)[0]
    v, t = v.ljust(96, b"\0"), t.ljust(80, b"\0")
    amplia(hoja([tiras(corre(v, 3, 32, 2 * n), 3, 32, BLANCO, ROJO) for n in range(4)], 4), 3).save(d + "valla_de_pie.png")
    amplia(hoja([tiras(corre(t, 5, 16, 2 * n), 5, 16, BLANCO, ROJO) for n in range(4)], 4), 3).save(d + "valla_tumbada.png")
    # lo que se lanza
    jab = F.desempaqueta(0x0DBB)[0]
    jj = []
    for n in range(5):                                                 # 0x163C-0x166E: el mismo sprite dos veces
        s = tiras(jab[32 * n:32 * n + 32], 2, 16, BLANCO, VERDE)
        jj.append(Image.new("RGB", (32, 32), rgb(VERDE)))
        jj[n].paste(s, (0, 8))
        jj[n].paste(s, (16, 8 + 4 * (n - 2)))
    amplia(hoja(jj, 5), 4).save(d + "jabalina.png")
    for a, n in ((0x160A, "peso"), (0x1602, "disco")):
        amplia(tiras(F.desempaqueta(a)[0], 1, 8, NEGRO, VERDE), 8).save(d + "bola_%s.png" % n)
    # cifras de los carteles, letras y tribuna
    c = [tiras(F.B(0x39CC + 8 * n, 8), 1, 8, BLANCO, ROJO) for n in range(10)]
    amplia(hoja(c, 10, 2), 4).save(d + "cifras_carteles.png")
    b = F.desempaqueta(0x3BD8)[0]
    amplia(hoja([tiras(b[8 * n:8 * n + 8], 1, 8, BLANCO, NEGRO) for n in range(37)], 13, 2), 4).save(d + "letras.png")
    portada(0).crop((0, 0, 256, 48)).resize((1024, 192), Image.NEAREST).save(d + "tribuna.png")
    print(len(os.listdir(d)), "ficheros en", d)


if __name__ == "__main__":
    todo((sys.argv[1] if len(sys.argv) > 1 else "work/web").rstrip("/") + "/")
