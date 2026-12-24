#!/usr/bin/env python3
"""Un jugador que juega con las teclas (o los mandos) siguiendo las reglas del listado.

De donde sale cada regla:
  0x07C9   solo cuenta que el mando cambie a izquierda o derecha
  0x07E0   cada cambio suma (135 - velocidad) / 8, como mucho 10, y cada cuadro sin cambiar resta 1
  0x04E4   una valla se tropieza si queda a menos de 24 puntos y no se esta en la postura 11; 0x053D, 60 cuadros entre saltos
  0x0387   el liston se mira al llegar a la X 0x84 (altura) o 0x60 (pertiga): hacen falta su postura y su altura
  0x24ED   la pertiga da un paso cada 8 - velocidad / 16 cuadros y gasta 4 de velocidad; se suelta del 9 al 12
  0x0290   lanzamientos y longitud: cuanto mas cerca de la raya y mas deprisa se pulse, mejor
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cartucho_run import Cartucho  # noqa: E402

J = {1: 0xE180, 2: 0xE1F0}


class Partida(Cartucho):
    def __init__(self, jugadores=1, practica=False, ritmo=3, cam=None, mandos=None, **k):
        super().__init__(**k)
        self.cam, self.ritmo, self.n = cam, ritmo, 0
        self.mandos = jugadores == 2 if mandos is None else mandos
        self.boton = {1: 0, 2: 0}
        self.corre = {1: False, 2: False}
        self.cuadros(60)
        self.toca("return")
        self.toca(str(jugadores))
        self.toca("select" if practica else "return")

    # ------------------------------------------------------------ teclas
    def toca(self, t, antes=20):
        self.cuadros(antes, self.cam)
        self.pulsa(t)
        self.cuadros(6, self.cam)
        self.pulsa()
        self.cuadros(6, self.cam)

    def avanza(self):
        """Un cuadro con los mandos segun self.corre y self.boton."""
        self.n += 1
        teclas = []
        for j in (1, 2):
            q = []
            if self.corre[j]:
                r = self.ritmo if not isinstance(self.ritmo, dict) else self.ritmo[j]
                q.append("izq" if self.n // r & 1 else "der")
            if self.boton[j]:
                self.boton[j] -= 1
                q.append("boton1")
            if self.mandos:
                self.mando(j, *q)
            elif j == 1:
                teclas = ["espacio" if x == "boton1" else x for x in q]
        if not self.mandos:
            self.pulsa(*teclas)
        self.cuadros(1, self.cam)

    def hasta_que(self, que, tope=8000):
        for i in range(tope):
            if que():
                return i
            self.avanza()
        raise RuntimeError("no pasa: prueba %d" % self.prueba)

    # ------------------------------------------------------------ memoria
    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    @property
    def prueba(self):
        return self.mem[0xE2F6]

    def vel(self, j=1):
        return self.mem[J[j] + 0x10]

    def pos(self, j=1):
        return self.w(J[j] + 0x12)

    def x(self, j=1):
        return self.mem[J[j] + 0x0A]

    def y(self, j=1):
        return self.mem[J[j] + 0x06]

    def raya(self, j=1):
        return self.w(J[j] + 0x16)

    def postura(self, j=1):
        return self.mem[J[j] + 0x1B]

    def turno(self):
        return 1 if self.mem[0xE2DE] & 1 else 2

    def acabada(self):
        return self.mem[0xE035] & 1

    def crono(self):
        return "%04x" % self.w(0xE2CC)

    def puntos(self, j=1):
        """Los de la prueba: en el campo, los mejores de los tres intentos."""
        return int("%x" % self.w(0xE2D8 + 2 * (j - 1)))

    def total(self, j=1):
        a = 0xE2EC + 3 * (j - 1)
        return int("%02x%02x%02x" % tuple(self.mem[a:a + 3]))

    # ------------------------------------------------------------ practica
    def ve_a(self, k):
        """En la practica, SELECT pasa a la prueba siguiente (0x177D)."""
        while self.prueba != k:
            self.toca("select")
        if k in (1, 5, 6, 10):
            self.toca("return")                                        # 0x1548: da la salida

    # ------------------------------------------------------------ las pruebas
    def carrera(self, jugadores=(1,), espera=90):
        self.hasta_que(lambda: self.mem[0xE032] & 0x18)
        for j in jugadores:
            self.corre[j] = True
        self.hasta_que(lambda: self.acabada(), 30000)
        self.corre = {1: False, 2: False}
        for _ in range(espera):
            self.avanza()

    def vallas(self, jugadores=(1,), espera=90, salta=lambda j, n: True):
        self.hasta_que(lambda: self.mem[0xE032] & 0x18)
        n = {1: 0, 2: 0}
        for j in jugadores:
            self.corre[j] = True
        while not self.acabada():
            for j in jugadores:
                b = J[j]
                falta = self.mem[b + 0x5D] - self.x(j)
                # la postura 11 empieza en este mismo cuadro: basta con saltar antes de los 24 puntos
                if self.mem[b + 0x5E] & 0x80 and 24 <= falta < 44 and not self.mem[0xE047 + j] and self.postura(j) != 11:
                    if not self.mem[b + 0x5E] & 4 and salta(j, n[j]):
                        self.boton[j] = 2
            self.avanza()
        self.corre = {1: False, 2: False}
        for _ in range(espera):
            self.avanza()

    def _sale(self):
        self.hasta_que(lambda: self.mem[0xE032] & 0x80)
        j = self.turno()
        for _ in range(20):
            self.avanza()
        self.corre[j] = True
        self.hasta_que(lambda: self.mem[0xE032] & 1)                   # sale al mover el mando (0x05CB)
        return j

    def _acaba(self, j, quieto=100):
        self.corre[j] = False
        t = self.mem[0xE2DE]
        self.hasta_que(lambda: not self.mem[0xE032] & 1)
        for _ in range(quieto):
            self.avanza()
        return t

    def a_la_raya(self, cuadros=3):
        """Longitud, peso, disco y jabalina: pulsa cuando faltan `cuadros` para la raya (el boton se mira uno de cada dos)."""
        j = self._sale()
        meta = self.mem[0x2422 + 2 * self.prueba] | self.mem[0x2423 + 2 * self.prueba] << 8
        paso = {3: 2048, 7: 2048}.get(self.prueba, 256)
        self.hasta_que(lambda: (meta - self.pos(j)) * paso <= cuadros * self.w(0xE2D1) or not self.mem[0xE032] & 1)
        self.boton[j] = 3
        self.avanza()
        v = self.vel(j)
        self._acaba(j)
        return j, v, self.w(0xE2B6)

    def altura(self, cuadros=32):
        """Salto de altura: pulsa para cruzar la X 0x84 a los `cuadros` del despegue, en lo mas alto."""
        j = self._sale()

        def ya():
            # en el aire el divisor pasa a 0xB0 (0x04A4): avanza (velocidad x 16 / 176) x 32 / 256 puntos por cuadro
            paso = max(self.vel(j) * 16 // 0xB0 * 32, 256) / 256
            return self.pos(j) >= 576 and 0x84 - self.x(j) - 6 <= paso * cuadros
        self.hasta_que(lambda: ya() or not self.mem[0xE032] & 1)
        self.boton[j] = 3
        self.avanza()
        v = self.vel(j)
        self.hasta_que(lambda: not self.mem[0xE032] & 1)
        self._acaba(j)
        return j, v, bool(self.mem[0xE033] & 8)

    def pertiga(self, suelta=11, raya=0x90):
        """Clava cuando la raya llega a la X `raya` y suelta en el paso `suelta`."""
        j = self._sale()
        self.hasta_que(lambda: self.mem[J[j] + 0x50] & 1 and self.raya(j) <= raya or not self.mem[0xE032] & 1)
        self.boton[j] = 3
        self.hasta_que(lambda: self.mem[0xE2BA] >= suelta or not self.mem[0xE032] & 1)
        self.corre[j] = False
        v = self.vel(j)
        self.boton[j] = 3
        self.hasta_que(lambda: not self.mem[0xE032] & 1)
        self._acaba(j)
        return j, v, bool(self.mem[0xE033] & 8)
