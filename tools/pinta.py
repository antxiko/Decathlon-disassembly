#!/usr/bin/env python3
"""Las pantallas de Decathlon montadas desde la ROM: cada funcion hace lo que la rutina que dice, sobre una VRAM propia.
tests/test_juego.py las compara byte a byte con la VRAM del cartucho ejecutado."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

REGS = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x01])          # 0x0082 y 0x23D2, con la pantalla encendida


def corre(b, columnas, alto, veces=1, dentro=0):
    """Corre a la derecha un dibujo de `columnas` tiras de `alto` lineas (0x0D59, 0x0D7B, 0x0EA5, 0x12D1)."""
    b = bytearray(b)
    for _ in range(veces):
        for f in range(alto):
            c = dentro
            for k in range(columnas):
                v = b[k * alto + f]
                b[k * alto + f], c = v >> 1 | c << 7, v & 1
    return bytes(b)


class Pantalla:
    def __init__(self):
        self.v = bytearray(0x4000)
        self.graficos()

    def pon(self, d, b):
        self.v[d:d + len(b)] = b
        return d + len(b)

    def rom(self, d, a, n):
        return self.pon(d, F.B(a, n))

    def des(self, d, a):
        b, fin = F.desempaqueta(a)
        self.pon(d, b)
        return fin

    def color(self, d, a, veces=1):
        c, fin = F.colores(a)
        for _ in range(veces):
            d = self.pon(d, b"".join(bytes([x]) * 8 for x in c))
        return fin

    # ---------------------------------------------------------------- 0x22A3
    def graficos(self):
        for d in (0x1008, 0x0808, 0x0008):
            self.des(d, 0x3BD8)
        raya = b"".join(corre(F.B(0x3A1C, 8) + bytes(8), 2, 8, n) for n in range(8))
        for d in (0x0F80, 0x1780):
            self.pon(d, raya)
        fin = self.des(0x1138, 0x3A5E)
        barra = b"".join(bytes([0] + [(0xFF << (7 - n)) & 0xFF] * 6 + [0]) for n in range(8))
        self.pon(0x1170, barra * 2)
        t = F.desempaqueta(fin)[0]
        filas = [int.from_bytes(bytes(t[k * 48 + f] for k in range(4)), "big") for f in range(48)]
        for n in range(8):
            g = [(x >> n | x << (32 - n)) & 0xFFFFFFFF for x in filas]
            self.pon(0x0200 + 192 * n, bytes(x >> (24 - 8 * k) & 255 for k in range(4) for x in g))
        c = F.colores(0x397B)[0]
        self.pon(0x2200, b"".join(bytes([x]) * 8 for x in c) * 32)
        a = 0x3980
        for d in (0x2000, 0x2800, 0x3000):
            a = self.color(d, a)
        for d in (0x2C00, 0x3400):
            self.color(d, a, 4)

    # ---------------------------------------------------------------- 0x01A7
    def tribuna(self, desp):
        base = (0xE8 + 0x18 * ((desp & 7) + 1)) & 0xFF
        col = F.ROM[0x01F0 + (desp >> 3 & 3)]
        for f in range(6):
            a = 0x10E4 + 7 * f + col
            self.pon(0x1800 + 32 * f, bytes((F.ROM[a + k] + base) & 255 for k in range(4)) * 8)

    def calle(self, d):
        self.pon(d, bytes([6]) * 32 + bytes([0x26]) * 128 + bytes([2]) * 32)

    # ---------------------------------------------------------------- 0x0F82
    def fondo(self, k, jugadores=1, nombre=True):
        tipo = F.ROM[0x2438 + k]
        self.pon(0x18C0, bytes([0x26]) * 64)
        self.pon(0x1900, bytes(480))
        self.pon(0x1AE0, bytes([0x2D]) * 32)
        self.rom(0x1AE2, 0x114B, 8)
        self.rom(0x1B78, 0x1056, 4)
        if nombre:
            a, n, _ = F.nombres()[k]
            self.rom(0x1AC2, a, n)
        self.calle(0x19C0)
        self.marcador(k, 0x1A63, 0x1B)
        self.pon(0x3138, F.B(0x104B, 8) * 4)
        if not tipo & 0x80:
            self.calle(0x1900)
            self.marcador(k, 0x1A72, 0x1C if jugadores == 2 else 0x03)

    def marcador(self, k, d, c):
        if not k:
            return
        self.rom(d, 0x112F, 14)
        self.pon(d + 31, bytes([c]))
        self.rom(d + 32, 0x113D, 14)

    def logotipo(self, postura):
        """0x0EFD: 0 el logotipo, 8 el copyright; entre medias, corrido de linea en linea."""
        self.des(0x11F0 + postura, 0x3B6B)
        self.des(0x3EA0 + postura, 0x0F4D)
        d = 0x31F8 + postura
        for a in (0x0F3F,) * 3:
            b = F.desempaqueta(a)[0]
            d = self.pon(d, b)

    def raya(self, j, linea):
        """0x21DB: la raya de la calle del atleta j con la linea en la X dada."""
        x, fila = linea + 12, (0x78 if j == 1 else 0x48) >> 3
        for f in range(4):
            if 0 <= x < 256:
                n = [0xF0 + 2 * (x & 7), 0xF1 + 2 * (x & 7), 0x26, 0x26]
                for tope in (0xE8, 0xF0, 0xF8):
                    if x >= tope:
                        n = [0x26] + n[:3]
                self.pon(0x1800 + 32 * (fila + f) + (min(x, 0xE0) >> 3), bytes(n))
            x += 4

    # ------------------------------------------------- 0x0CFC: lo de cada prueba
    def decorado(self, k, liston=0):
        if k == 6:
            for d in (0x0CC0, 0x14C0):
                b, a = F.desempaqueta(0x3B2F)
                b = b.ljust(96, b"\0")
                for n in range(4):
                    d = self.pon(d, corre(b, 3, 32, 2 * n))
                b = F.desempaqueta(a)[0].ljust(80, b"\0")
                for n in range(4):
                    d = self.pon(d, corre(b, 5, 16, 2 * n))
        if k in (3, 7):
            self.des(0x3FC0, 0x160A if k == 3 else 0x1602)
        if k == 9:
            self.des(0x3F60, 0x0DBB)
            self.des(0x0BDD, 0x0DBB)
        if k in (4, 8):
            self.liston(k, liston)
        if k == 8:
            self.pon(0x2AB0, F.B(0x104E, 8) * 3)
            for d in (0x2AC8, 0x32C8):
                self.color(d, 0x39B5)
            self.pertiga(0x13A4)

    def pertiga(self, a):
        """0x1369: la raya de la pertiga, para los caracteres 0x56 a 0x5E."""
        b = bytearray(32)
        for n in range(3):
            b[12 * n:12 * n + 5] = F.B(a, 5)
        for d in (0x0AB0, 0x12B0):
            self.pon(d, bytes(b[4:28]) * 3)

    def dibujo_liston(self, k, liston):
        """0x0E36: tres columnas de 72 lineas."""
        b, a = bytearray(216), 0x3A24
        for d in (48, 120, 192):
            g, a = F.desempaqueta(a)
            b[d:d + len(g)] = g
        sube = 13 + (0 if k == 8 else 14) - liston
        b[sube:sube + 10] = F.B(0x39C2, 10)
        b[80 + sube:96 + sube] = F.B(0x39BA, 16)
        for i in range(liston + 0x17 + (0x10 if k == 8 else 0)):
            b[86 + sube + i] |= 0x1C
            b[sube - 2 + i] |= 0xE0
        return bytes(b)

    def liston(self, k, liston):
        for d in (0x2CA0, 0x34A0):
            self.color(d, 0x39A0, 4)
        for n in range(12):
            self.rom(0x2CC0 + 72 * n, 0x0EE7, 8)
        for d in (0x2BA0, 0x33A0):
            self.color(d, 0x39B2, 4)
        g = self.dibujo_liston(k, liston)
        x, a = F.desempaqueta(0x3A48)
        c = bytearray((x + F.desempaqueta(a)[0]).ljust(64, b"\0"))
        for d in (0x0CA0, 0x14A0):
            for n in range(4):
                d = self.pon(d, corre(g, 3, 72, 2 * n))
        for d in (0x0BA0, 0x13A0):
            m = bytearray(c)
            for n in range(4):
                d = self.pon(d, bytes(m))
                for _ in range(2):                                     # 0x12D4: entran unos por la izquierda
                    for f in range(16, 40):
                        if m[f]:
                            m[f], m[f + 24] = 0x80 | m[f] >> 1, (m[f] & 1) << 7 | m[f + 24] >> 1

    def nombres_liston(self, k, x):
        """0x0C7D y 0x12EE: liston y colchoneta con la linea en la X dada, y la columna de detras (0x0C6F)."""
        n = x >> 1 & 3
        d = 0x1940 + (x >> 3)
        for f in range(9):
            for c in range(3):
                if (d & 31) + c < 32:
                    self.v[d + 32 * f + c] = F.ROM[0x0CE1 + 9 * c + f] + 0x1B * n
        y = x + 0x18
        n, d = y >> 1 & 3, 0x1A00 + (y >> 3)
        if y < 256:
            for f in range(3):
                for c in range(7):
                    if (d & 31) + c < 32:
                        self.v[d + 32 * f + c] = F.ROM[0x1325 + 3 * c + f] + 8 * n

    def rotulos(self, k, intento=1, jugador=1):
        """Lo que se escribe sobre el fondo antes de empezar: turno, jabalina o pertiga."""
        if F.ROM[0x2438 + k] & 0x80:
            self.rom(0x1A94, 0x1183, 8)
            self.pon(0x1A9C, bytes([0x1A + intento]))
            self.pon(0x1A82, bytes([0x1A + jugador]))
        if k == 9:
            self.rom(0x19A3, 0x0DB8, 3)
            self.rom(0x1985, 0x0DB8, 3)
        if k == 8:
            for f in range(4):
                self.rom(0x198B + 30 * f, 0x1153 + 3 * f, 3)

    # --------------------------------------------------------------- atletas
    def atleta(self, j, fot, x, y, desp=0, banco=0, ec=False):
        """Sus doce sprites y sus 384 bytes de dibujos. Atleta 1: sprites 16 a 27 y dibujos 0x3800/0x3980."""
        dx, dy = F.ROM[0x1AD8 + 2 * desp], F.ROM[0x1AD9 + 2 * desp]
        sat, pat = (0x1B40, 0x3800) if j == 1 else (0x1B08, 0x3B00)
        pat += 0x180 * banco
        for i, (sx, sy, g, c) in enumerate(F.dibujo(fot, j)):
            self.pon(sat + 4 * i, bytes([(y + sy + dy) & 255, (x + sx + dx + (32 if ec else 0)) & 255,
                                         (pat - 0x3800 + 32 * i) >> 3, c | (0x80 if ec else 0)]))
            self.pon(pat + 32 * i, g)

    def imagen(self, escala=1):
        import vdp
        return vdp.imagen(bytes(self.v), REGS, escala)
