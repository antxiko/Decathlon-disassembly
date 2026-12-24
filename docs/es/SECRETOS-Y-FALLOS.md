# Secretos y fallos

## Dos listones imposibles

**Los 2,40 de altura no se pueden pasar.** La tabla pide una velocidad de 127 (0x0435) y el atleta no puede ir a más de 126 (`cambia_velocidad`, 0x07D8). Y aunque pudiera, el salto más alto se queda un punto corto. El máximo de la prueba es 2,20.

**Los 5,20 de pértiga, tampoco.** Soltándola en el mejor momento, el atleta llega una fila de puntos por debajo del listón. El máximo es 5,00.

Los dos se han comprobado poniendo el listón a esas alturas y saltando a tope. El juego tiene sus puntos preparados para quien los pase, pero nadie los puede ganar.

## Basta con una tecla

Hay que alternar izquierda y derecha, dicen. Pero el programa solo mira que el mando haya cambiado, y soltar no le molesta (`mira_mando`, 0x07C9). **Con una sola tecla, pulsando y soltando**, se llega a 106 de velocidad. Alternando se llega a 126.

## Igual de rápido en Europa

Un MSX japonés dibuja 60 cuadros por segundo, y uno europeo, 50: casi todos los juegos van más lentos aquí. Este no. Al arrancar **mide cuánto tarda un cuadro**, y si el ordenador es de 50, hace cinco cuadros de juego cada cuatro (0x0221). Salen 62,5 por segundo: en Europa va un pelo más rápido.

## Un trozo de la BIOS

Entre las direcciones 0x2AF3 y 0x2B11 hay 31 bytes que no usa nadie. Son **los mismos que lleva la BIOS del MSX en esa misma dirección**, comprobado con varias. Este cartucho se pone justo en el sitio de la BIOS, así que lo más fácil es que el programa se montara encima de una copia de ella y quedara ese hueco sin tapar. Eso es una suposición.

## El crono atrasa

El crono de la pantalla y los puntos no cuentan lo mismo. Los puntos bajan en todos los cuadros, y el crono se salta alguno cuando el programa va apurado (0x2A37). En una carrera de 100 metros que duró 9,17 segundos, el crono marcó 9,03; en los 1500, dos segundos y medio de menos.

Y las centésimas son de adorno: van dando vueltas, sin contar nada.

## Una hora sin tocar nada

Tras una hora sin tocar nada, apaga la pantalla (0x1711). Esto está leído en el programa, no ejecutado.

## Cosas menores

- **Un salto a la mitad de una instrucción** (0x080A), en los 1500 metros. No pasa nada.
- **Dos letras que no usa ningún texto**, `*` y `#`. Faltan, en cambio, B, F, K, Q, X y Z.
- **Un fallo dormido**: una de las órdenes del sonido se perdería si alguien la usara (0x3EE3). No la usa ninguno. Leído, no ejecutado.
- **Cuatro trozos de programa** a los que no llega nadie: 0x1D05, 0x3D0D, 0x3E14 y 0x3E3F.
