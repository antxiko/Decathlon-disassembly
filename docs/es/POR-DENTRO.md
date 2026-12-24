# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `decathlon.rom` (32.768 bytes, sha1 `a1656f612360a126e09ef2baaa8002d92054125d`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan PIL y numpy, y tardan 7 minutos)
    make imagenes     # las imágenes de la web
    make gif          # los GIF
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 16.384 |
| de ellos, código | 9.843 |
| y datos, con nombre | 6.541 |
| bytes sin identificar | 0 |
| instrucciones | 4.961 |
| instrucciones comentadas | 2.517 (50,7 %) |
| rutinas y etiquetas | 736 |

Las diez pantallas de salida y los 19 listones dibujados desde la ROM salen iguales punto por punto que en el cartucho ejecutado, sin contar los sprites. Los atletas, en 26 de las 27 posturas. Todo está medido en nuestro emulador, no en un MSX real.

## En el sitio de la BIOS

El volcado tiene 32 KB, pero son los mismos 16 KB dos veces. La BIOS busca los cartuchos en 0x4000, encuentra ahí la segunda copia y salta a la dirección que le dice, que está en la primera: justo donde vive ella. Desde ese momento manda el cartucho. No llama a la BIOS nunca, y tiene su propia interrupción (`interrupcion`, 0x0038).

Aprovecha además que ese sitio es suyo: las instrucciones `rst`, que ocupan un solo byte, llaman a sus rutinas más usadas, como la que dice qué prueba toca (`que_prueba`, 0x0008).

## Dos velocidades

Casi todo el juego va dentro de la interrupción, a su ritmo. Lo que no corre prisa, como los puntos, los menús y las reglas, va en el bucle principal (`bucle_principal`), que lo atiende cuando puede. De ahí sale el retraso del crono.

## Los guiones

Cada movimiento de un atleta es un guion: poner una postura, esperar, llamar a una rutina, seguir solo si aún no ha saltado... (`guion`, con nueve órdenes distintas). El que corre, el que lanza y el que cae en la colchoneta son listas de esas órdenes, no programa.

Cada atleta son doce sprites. Se guardan dos juegos y se prepara siempre el que no se está viendo.

## La pértiga

La pértiga clavada es un dibujo que no está en la ROM: el programa la traza punto a punto en cada paso, con doce inclinaciones (`traza_pertiga`).

## La tribuna

Está preparada en ocho posiciones, cada una corrida un punto, y pasa un punto por vez, o dos a partir de 64 de velocidad (`velocidad_tribuna`). No va a la par de la pista: es un adorno.
