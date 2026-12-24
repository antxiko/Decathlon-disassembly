# Decathlon - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Decathlon** (Activision / Pony Canyon, 1984) para MSX, un cartucho de 16 KB que se pone en el sitio de la BIOS.

- **100 %** del binario explicado: 9.843 bytes de código y 6.541 de datos con nombre; ni un byte sin asignar.
- **50,7 %** de las instrucciones comentadas, 736 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las diez pruebas, jugadas una a una: [LAS PRUEBAS](docs/es/LAS-PRUEBAS.md). Cómo se calculan los puntos: [LOS PUNTOS](docs/es/LOS-PUNTOS.md).
- Los listones imposibles, el trozo de BIOS que lleva dentro y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/Decathlon-disassembly/es/>
(en inglés: <https://antxiko.github.io/Decathlon-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `decathlon.rom` (sha1 `a1656f61...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
