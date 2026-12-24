"""Lo que se afirma del cartucho, comprobado contra sus bytes y su listado."""

import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402

INS = {}
with open(os.path.join(RAIZ, "src", "decathlon.asm"), encoding="utf-8") as _f:
    for _ln in _f:
        _g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", _ln)
        if _g and not _g.group(1).startswith("def"):
            INS[int(_g.group(2), 16)] = re.sub(r"\s+", " ", _g.group(1)).strip()

RESTO_BIOS = "cddc2ccd9a26213b2dc33b2ccd712ec8fa5a47cd4d2c3af6f7b71fce203247"


def quien(texto):
    return sorted(a for a, i in INS.items() if texto in i)


def salto(i):
    """Destino numerico de un call o jp sin nombre; con nombre, None."""
    g = re.search(r"\b0?([0-9a-f]{4})h$", i)
    return int(g.group(1), 16) if g else None


class Cartucho(unittest.TestCase):
    def test_dos_mitades_iguales(self):
        self.assertEqual(len(F.VOLCADO), 0x8000)
        self.assertEqual(F.VOLCADO[:0x4000], F.VOLCADO[0x4000:])

    def test_cabecera(self):
        self.assertEqual(F.B(0, 6), b"AB\x3b\x00\x18\x35")              # INIT = 0x003B y un `jr 003b` detras
        self.assertEqual(6 + 0x35, 0x3B)

    def test_saltos_indirectos(self):
        self.assertEqual(quien("jp (hl)"), [0x1344, 0x3D9C, 0x3F0C])

    def test_no_llama_a_la_bios(self):
        """Ningun call ni jp sale del cartucho."""
        for a, i in INS.items():
            if re.match(r"(call|jp)\b", i) and salto(i) is not None:
                self.assertLess(salto(i), 0x4000, hex(a))

    def test_reinicio(self):
        self.assertEqual(INS[0x1542], "rst 0")
        self.assertTrue(INS[0x176D].startswith("jp z,"))


class Datos(unittest.TestCase):
    def test_piezas_pegadas(self):
        """Los dibujos de los atletas ocupan 0x2BC4-0x37F3 sin huecos."""
        v = {}
        for t, n in (("a", 21), ("b", 15), ("c", 26), ("d", 27)):
            for i in range(n):
                a = F.W(F.PIEZAS[t] + 2 * i)
                if a:
                    b, fin = F.desempaqueta(a)
                    v[a] = fin
                    self.assertIn(len(b), (64, 128))
        a = 0x2BC4
        for d in sorted(v):
            self.assertEqual(d, a)
            a = v[d]
        self.assertEqual((a, len(v)), (0x37F4, 87))

    def test_posturas(self):
        n = [len(F.postura(k)[0]) for k in range(F.N_POSTURAS)]
        self.assertEqual((len(n), sum(n), n[1]), (27, 62, 14))
        for k in range(F.N_POSTURAS):
            for fot in F.postura(k)[0]:
                self.assertEqual(len(F.dibujo(fot)), 12)

    def test_guiones(self):
        usadas = set()
        for a in F.GUIONES:
            usadas |= {o for _, o, _ in F.guion(a)[0]}
        self.assertNotIn(5, usadas)                                    # la orden 5 no la usa ninguno
        self.assertEqual(usadas, {0, 1, 2, 3, 4, 6, 7, 8})

    def test_nombres(self):
        self.assertEqual([t for _, _, t in F.nombres()],
                         ["DECATHLON", "100m DASH", "LONG JUMP", "SHOT PUT", "HIGH JUMP", "400m RACE", "110m HURDLES",
                          "DISCUS THROW", "POLE VAULT", "JAVELIN THROW", "1500m RACE"])
        self.assertEqual(F.texto(0x11B5, 46), "SELECT GAME OR PRACTICEPRESS RETURN OR SELECT ")

    def test_letras_sin_uso(self):
        """El asterisco y la almohadilla estan entre las letras y ningun texto los usa."""
        for a, n in ((0x106B, 121), (0x110E, 33), (0x1183, 102)):
            self.assertFalse({0x0B, 0x11} & set(F.B(a, n)))


class Reglas(unittest.TestCase):
    def test_metas(self):
        """32 puntos por metro."""
        metas = [F.reglas(k)["meta"] for k in range(1, 11)]
        self.assertEqual([(m + 2) // 32 for m in (metas[0], metas[4], metas[5], metas[9])], [100, 400, 110, 1500])
        self.assertEqual([(metas[k] + 2) // 32 for k in (1, 8)], [30, 20])

    def test_puntos(self):
        self.assertEqual(F.ALTURAS, [79, 293, 493, 680, 857, 1025, 1186])
        self.assertEqual(F.PERTIGAS, [528, 587, 644, 700, 754, 807, 859, 909, 957, 1005, 1052, 1098])
        self.assertEqual(F.puntos_carrera(1, 600), 1071)               # 10,00 s
        self.assertEqual(F.puntos_carrera(5, 48 * 60), 919)
        self.assertEqual(F.puntos_carrera(6, 14 * 60), 962)
        self.assertEqual(F.puntos_carrera(10, 240 * 60), 812)
        self.assertEqual(F.puntos_campo(2, 8 * 256), 1020)             # 8 metros
        self.assertEqual(F.puntos_campo(3, 20 * 256), 1065)
        self.assertEqual(F.puntos_campo(7, 60 * 256), 1043)
        self.assertEqual(F.puntos_campo(9, 80 * 256), 989)

    def test_altura_imposible(self):
        """2,40 m pide velocidad 0x7F y el tope de 0x07EC-0x07F0 es 0x7E; y tampoco se sube lo bastante."""
        self.assertEqual(list(F.B(0x0435, 7)), [0x46, 0x52, 0x5A, 0x62, 0x67, 0x6A, 0x7F])
        self.assertEqual(F.B(0x07EC, 6), bytes([0xFE, 0x7F, 0x38, 0x02, 0x3E, 0x7E]))
        self.assertEqual(self.minima(0x61 * 256, 0x04A5, 0x04A8) + 5 - 0x4D, -1)
        self.assertEqual(self.minima(0x61 * 256, 0x04A5, 0x04A8) + 6 - 0x4D, 0)

    def test_pertiga_imposible(self):
        """5,20 m: ni soltando en el mejor paso se llega a Y + 11 < 0x3B."""
        mejor = min(self.minima(F.ROM[0x2574 + 8 * p + 6] * 256, 0x25DD, 0x25E0) for p in range(9, 13))
        self.assertEqual(mejor, 48)
        self.assertLess(mejor + 10, 0x3B)
        self.assertEqual(mejor + 11, 0x3B)

    @staticmethod
    def minima(y, grav, vel):
        """La fila mas alta de un salto (0x1679)."""
        v, m = F.signo(F.W(vel)), 255
        for _ in range(50):
            v += F.ROM[grav]
            y += v
            m = min(m, y >> 8)
        return m


class Rarezas(unittest.TestCase):
    def test_resto_de_la_bios(self):
        self.assertEqual(F.B(0x2AF3, 31).hex(), RESTO_BIOS)

    def test_salto_en_medio_de_una_instruccion(self):
        self.assertEqual(F.B(0x080A, 9), bytes([0xF2, 0x11, 0x08, 0x36, 0x06, 0xC3, 0xEB, 0x07, 0xAF]))
        self.assertNotIn(0x0811, INS)

    def test_pieza_vacia(self):
        self.assertEqual((F.W(0x1A0A), F.ROM[0x19E5]), (0x19E5, 0))

    def test_ret_que_no_se_cumple(self):
        self.assertEqual([INS[a] for a in (0x0429, 0x042D, 0x042F, 0x0431)][3], "ret z")
        self.assertEqual(INS[0x042F], "set 5,(hl)")

    def test_nota_suelta_no_saca_af(self):
        self.assertEqual(INS[0x3EBB], "push af")
        self.assertFalse([a for a in INS if 0x3EE3 <= a <= 0x3EE9 and INS[a].startswith("pop")])

    def test_sonidos_que_se_piden(self):
        """0xE2FE recibe 8, 6, 5, 3, 4 y 2: los sonidos 7, 5, 4, 2, 3 y 1. El 0 y el 6 no los pide nadie."""
        self.assertEqual(quien("ld (0e2feh),a"), [0x0420, 0x05C4, 0x0752, 0x1997, 0x29DA])
        self.assertEqual((INS[0x3FB2], F.W(F.SONIDOS + 12)), ("ld a,008h", 0x3F61))
        self.assertEqual(F.sonido(0), (0x3F2F, 2, 0x0C))


if __name__ == "__main__":
    unittest.main()
