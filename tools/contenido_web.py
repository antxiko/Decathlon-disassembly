#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Decathlon'
EDITOR = 'Activision'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/Decathlon-disassembly'
SHA1 = 'a1656f612360a126e09ef2baaa8002d92054125d'
TAM = 16384
CODIGO = 9843
DATOS = 6541
RUTINAS = 736
INSTRUCCIONES = 4961
COMENTARIOS = 2517


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Decathlon</em> es un juego de Activision de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Decathlon</em> is a 1984 Activision game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Decathlon - desensamblado comentado',
        'claim': 'Las diez pruebas del decatl&oacute;n, del Activision de 1984. Aqu&iacute; est&aacute; entero y comentado, con '
                 'cada prueba jugada, las f&oacute;rmulas de los puntos y <b>un decatl&oacute;n completo de 11.245 puntos</b>. Y '
                 'sus secretos: <b>dos listones que nadie puede saltar</b>, un truco para correr igual en Europa que en '
                 'Jap&oacute;n y un trozo de la BIOS que se qued&oacute; dentro.',
        'ficha': ['Activision - <b>(c) 1983, 1984</b>',
                  'en Jap&oacute;n, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>a1656f61...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un Z80 escrito en Python, y las pruebas est&aacute;n jugadas con las teclas, sin cambiar '
                 'nada de la memoria.'},
 'en': {'titulo': 'Decathlon - commented disassembly',
        'claim': 'The ten events of the decathlon, by Activision in 1984. Here it is whole and commented, with every event '
                 'played, the formulas for the points and <b>a complete decathlon of 11,245 points</b>. And its secrets: <b>two '
                 'bars nobody can clear</b>, a trick to run the same in Europe as in Japan and a piece of the BIOS left inside.',
        'ficha': ['Activision - <b>(c) 1983, 1984</b>',
                  'in Japan, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>a1656f61...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on a Z80 written in Python, and the events are played with the keys, with nothing changed in '
                 'memory.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how to run, the menus, the rival and playing with two',
   'c&oacute;mo se corre, los men&uacute;s, el rival y c&oacute;mo jugar dos'),
  ('THE-EVENTS.html',
   'LAS-PRUEBAS.html',
   'The events',
   'Las pruebas',
   'all ten, one by one, played',
   'las diez, una a una, jugadas'),
  ('THE-POINTS.html',
   'LOS-PUNTOS.html',
   'The points',
   'Los puntos',
   'the formulas, the tables and a decathlon of 11,245',
   'las f&oacute;rmulas, las tablas y un decatl&oacute;n de 11.245'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   "the athlete's 27 poses and everything else",
   'las 27 posturas del atleta y todo lo dem&aacute;s'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'the eight sounds, in MP3', 'los ocho sonidos, en MP3'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'everything it writes', 'todo lo que escribe, traducido')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the impossible bars, the slow clock and the piece of BIOS',
   'los listones imposibles, el crono que atrasa y el trozo de BIOS')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   "a cartridge without the BIOS, the athletes' scripts and the memory",
   'un cartucho sin BIOS, los guiones de los atletas y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'portada_activision.png'
