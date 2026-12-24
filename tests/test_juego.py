"""El cartucho ejecutado (tools/cartucho_run.py) contra lo que se dibuja y se calcula desde la ROM. Necesita PIL."""

import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja  # noqa: E402
import formatos as F  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402
from partida import Partida  # noqa: E402


class Dibujo(unittest.TestCase):
    def test_pantallas_de_salida(self):
        self.assertEqual(coteja.salidas(), {k: 0 for k in range(1, 11)})

    def test_listones(self):
        self.assertEqual(coteja.listones(4, 7), {n: 0 for n in range(7)})
        self.assertEqual(coteja.listones(8, 12), {n: 0 for n in range(12)})

    def test_atletas(self):
        """Los doce sprites de cada dibujo. Solo cambia la X en los cuadros en que va uno por detras."""
        vistas = set()
        for k in (2, 3, 4, 6, 7, 8, 9):
            a = coteja.juega(k)
            vistas |= {p for p, _ in a.vistos}
            self.assertGreater(a.bien, 100)
            if a.mal:
                self.assertEqual(a.fallo[4:], (True, True, False))
                self.assertLessEqual(a.mal, 30)
        self.assertEqual(set(range(27)) - vistas, {2})


class Juego(unittest.TestCase):
    def test_50_hz(self):
        """0x0221: a 50 Hz, cinco cuadros de juego cada cuatro interrupciones."""
        for hz, n in ((60, 100), (50, 125)):
            g = Cartucho(hz=hz)
            g.cuadros(60)
            self.assertEqual(g.mem[0xE000], 1 if hz == 60 else 0)
            fin, cuenta = g.cuadro + 100, 0
            while g.cuadro < fin:
                cuenta += g.pc == 0x0671
                g.paso()
                if g.ciclos >= g.linea:
                    g.ciclos -= g.linea
                    g.cuadro += 1
                    g.aviso = True
            self.assertAlmostEqual(cuenta, n, delta=1)

    def con_liston(self, k, n, ritmo, **q):
        """Una prueba con el liston ya en la altura n (se escribe 0xE2D7 al empezar a montarla)."""
        g = Partida(practica=True, ritmo=ritmo)
        while g.prueba != k - 1:
            g.toca("select")
        g.pulsa("select")
        g.hasta(0x0CFC, lambda h: h.prueba == k)
        g.mem[0xE2D7] = n
        g.pulsa()
        g.altura() if k == 4 else g.pertiga(**q)
        return g.puntos(1)

    def test_topes_del_liston(self):
        self.assertEqual(self.con_liston(4, 5, 1), 1025)
        self.assertEqual(self.con_liston(4, 6, 1), 0)
        self.assertEqual(self.con_liston(8, 10, 2, suelta=11), 1052)
        for paso in (9, 10, 11, 12):
            self.assertEqual(self.con_liston(8, 11, 2, suelta=paso), 0)

    def test_puntos_de_campo(self):
        for k in (2, 3, 7, 9):
            g = Partida(practica=True)
            g.ve_a(k)
            _, _, d = g.a_la_raya()
            self.assertGreater(d, 256)
            self.assertEqual(g.puntos(1), F.puntos_campo(k, d))

    def test_el_teclado_mueve_a_los_dos(self):
        """0x2932-0x293B: sin mandos, los dos jugadores leen las mismas teclas."""
        g = Partida(2, practica=True, mandos=False)
        g.ve_a(1)
        g.hasta_que(lambda: g.mem[0xE032] & 0x18)
        g.corre[1] = True
        for _ in range(200):
            g.avanza()
        self.assertEqual(g.vel(1), g.vel(2))
        self.assertGreater(g.vel(2), 100)

    def test_no_hay_salida_nula(self):
        g = Partida(practica=True)
        g.ve_a(1)
        g.corre[1] = True
        while not g.mem[0xE032] & 0x18:
            g.avanza()
        self.assertEqual((g.vel(1), g.pos(1)), (10, 0))


if __name__ == "__main__":
    unittest.main()
