# Arctic - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Arctic** (Artdink / Pony Canyon) para MSX, un cartucho MSX2 de 128 KB.

- **100 %** del binario explicado: 11.816 bytes de código y 119.256 de datos con nombre; ni un byte sin asignar.
- **48,0 %** de las instrucciones comentadas, 732 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los 31 mapas, con su solución en marcha: [LOS MAPAS](docs/es/LOS-MAPAS.md). Las pulsaciones de cada uno: [LAS SOLUCIONES](docs/es/LAS-SOLUCIONES.md).
- La lista de músicas escondida y los fallos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md). El lenguaje en que están escritas: [EL SONIDO](docs/es/EL-SONIDO.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX2 emulado por nosotros.

La web: <https://antxiko.github.io/Arctic-disassembly/es/>
(en inglés: <https://antxiko.github.io/Arctic-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `arctic.rom` (sha1 `e8e41697...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
