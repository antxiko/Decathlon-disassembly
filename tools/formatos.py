#!/usr/bin/env python3
"""Los formatos de los datos de Decathlon, leidos de la ROM con las mismas reglas que el juego."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "decathlon.rom"), "rb") as _f:
    VOLCADO = _f.read()
ROM = VOLCADO[:0x4000]

PRUEBAS = ["100 metros", "salto de longitud", "lanzamiento de peso", "salto de altura", "400 metros", "110 metros vallas",
           "lanzamiento de disco", "salto con pertiga", "lanzamiento de jabalina", "1500 metros"]


def B(a, n=1):
    return ROM[a:a + n]


def W(a):
    return ROM[a] | ROM[a + 1] << 8


def desempaqueta(a):
    """0x1FB4 (a la VRAM) y 0x2380 (a la RAM). 0n: n ceros; 4n: n bytes tal cual; 8n: n unos; Cn v: n veces v; con n = 0
    se acabo. Devuelve los datos y la direccion siguiente."""
    s = bytearray()
    while True:
        v = ROM[a]
        a += 1
        n = v & 0x3F
        if not n:
            return bytes(s), a
        if v & 0xC0 == 0x40:
            s += ROM[a:a + n]
            a += n
        elif v & 0xC0 == 0xC0:
            s += bytes([ROM[a]]) * n
            a += 1
        else:
            s += (b"\xff" if v & 0x80 else b"\0") * n


def colores(a):
    """0x236F: parejas cuantos y color, hasta un cero. Un byte por caracter; el juego lo repite en sus ocho lineas."""
    s = bytearray()
    while ROM[a]:
        s += bytes([ROM[a + 1]]) * ROM[a]
        a += 2
    return bytes(s), a + 1


# ------------------------------------------------------------------- textos
LETRA = {0: " ", 0x02: "=", 0x06: "_", 0x0B: "*", 0x11: "#", 0x18: "m", 0x24: ":", 0x25: ".", 0x26: " "}


def letra(b):
    if b in LETRA:
        return LETRA[b]
    return chr(b + 0x30 - 0x1A) if 0x1A <= b <= 0x23 else chr(b + 0x40)


def texto(a, n):
    return "".join(letra(b) for b in ROM[a:a + n])


def nombres():
    """DECATHLON y las diez pruebas (0x105A): delante de cada una, su longitud complementada."""
    a, s = 0x106B, []
    for _ in range(11):
        n = ~ROM[a] & 0xFF
        s.append((a + 1, n, texto(a + 1, n)))
        a += n + 1
    return s


# ------------------------------------------------------------- las reglas
def por_prueba(base, k, ancho=1):
    return W(base + 2 * k) if ancho == 2 else ROM[base + k]


def bcd(v):
    return int("%x" % v)


def signo(v):
    return v - 0x10000 if v & 0x8000 else v


def reglas(k):
    d = dict(divisor=por_prueba(0x2419, k), meta=por_prueba(0x2422, k, 2), tipo=por_prueba(0x2438, k),
             base=por_prueba(0x2441, k, 2), por=por_prueba(0x2455, k, 2), rival_o_metros=por_prueba(0x23FF, k))
    if 2 <= k <= 9:
        d["boton"] = por_prueba(0x2406, k, 2)
    return d


ALTURAS = [bcd(W(0x1E4F + 2 * i)) for i in range(7)]
PERTIGAS = [bcd(W(0x1E5D + 2 * i)) for i in range(12)]


def puntos_carrera(k, cuadros):
    """0x249B: BCD con dos decimales."""
    r = reglas(k)
    p = bcd(r["base"]) * 100 - bcd(r["por"]) * cuadros
    return max(p, 0) // 100


def puntos_campo(k, dist256):
    """0x265F: distancia en 1/256 de metro. Longitud, peso, disco y jabalina."""
    r = reglas(k)
    b, c = r["por"] >> 8, r["por"] & 0xFF
    p = (dist256 * b >> 8) + signo(r["base"])
    if p < 0:
        return 0
    return p >> 1 if c == 1 else p


# ------------------------------------------------------------- los atletas
N_POSTURAS = 27
PIEZAS = {"a": 0x2B64, "b": 0x2B12, "c": 0x2B30, "d": 0x2B8E}
COLORES = {1: (0x1A18, 0x1A38, 0x1A58), 2: (0x1A28, 0x1A48, 0x1A68)}


def postura(k):
    """Lista de dibujos: (duracion, a, b, c, d), y como acaba: 0xFD a correr, 0xFE se queda, 0xFF da la vuelta."""
    a, s = W(0x37F4 + 2 * k), []
    while ROM[a] < 0xFD:
        s.append(tuple(ROM[a:a + 5]))
        a += 5
    return s, ROM[a]


def pieza(tabla, v):
    v &= 0x3F
    if v == 0x3F:
        return b""
    return desempaqueta(W(PIEZAS[tabla] + 2 * v))[0]


def dibujo(fot, jugador=1):
    """Los doce sprites de un dibujo: [(x, y, 32 bytes, color)], en el orden de la tabla de atributos (0x192E-0x19C0)."""
    _, a, b, c, d = fot
    g = b"".join(pieza(t, v) for t, v in zip("abcd", (a, b, c, d)))
    assert len(g) == 384
    ta, tb, tc = COLORES[jugador]
    col = b"".join(B(t + 4 * (v >> 6), 4) for t, v in ((ta, a), (tb, c), (tc, d)))
    rep = 1 if a & 0xC0 else 0
    if b != 0x3F:
        rep = 3 if a & 0x3D == 4 else 2
    r = 0x1A78 + 24 * rep
    return [(ROM[r + 2 * i], ROM[r + 2 * i + 1], g[32 * i:32 * i + 32], col[i]) for i in range(12)]


# --------------------------------------------------------------- los guiones
ORDENES = {0: ("se acabo", 0), 1: ("esperar", 0), 2: ("postura", 1), 3: ("llama", 2), 4: ("si no ha saltado", 2),
           5: ("llama si", 2), 6: ("si es cero", 2), 7: ("guion", 2), 8: ("volver", 0)}
GUIONES = [0x1B40, 0x1B4A, 0x1D42, 0x1D4C, 0x1D56, 0x1D5C, 0x1D9E, 0x1DA8, 0x1DB2, 0x1DB8, 0x1DEE, 0x1DFD, 0x1E8A, 0x1E94,
           0x1E9E, 0x1EA4]


def guion(a):
    s = []
    while True:
        o = ROM[a]
        n = ORDENES[o][1]
        s.append((a, o, ROM[a + 1] if n == 1 else W(a + 1) if n == 2 else None))
        a += 1 + n
        if o in (0, 8):
            return s, a


# ----------------------------------------------------------------- el sonido
SONIDOS = 0x3F31


def sonido(k):
    a = W(SONIDOS + 2 * k)
    return a, ROM[a], ROM[a + 1]                                        # direccion, canal, importancia
