# Secretos y fallos

## La lista de músicas, sin salida

![la lista](../imagenes/lista_melodias.png)

En la portada, pulsa **izquierda** en vez de la barra. Sale una pantalla negra que va tocando las doce [músicas](EL-SONIDO.html), con su título. RETURN pasa a la siguiente.

**No tiene salida**: tras la doce vuelve la primera. Solo se deja apagando.

## Cargar a oscuras

Si dejas **ESC apretada** cuando empieza a cargar un mapa, se pinta con la pantalla apagada y aparece ya terminado. Otra vez ESC, y vuelves a verlo pintar.

## El color del mapa anterior

Al cargar un mapa, el juego pone los colores **antes** de mirar cuáles le tocan, así que usa los del último que pintó. Como la pantalla de WIN lleva el morado, **después de ganar el siguiente mapa sale morado** donde debía ser azul. Si lo repites, se arregla.

## Te borra la hora

Para cronometrarte usa el reloj del MSX2, y **lo pone a cero** al empezar cada mapa. Al acabar de jugar, tu ordenador tiene mal la hora.

## Los ruidos, cortados

Los dos ruidos de la partida duran una sesentava de segundo. El de la flecha pide **ocho veces más**, pero el motor de sonido no lee ese número la primera vez, que es la única.

## Lo que sobró

![piezas sin usar](../imagenes/piezas_sin_usar.png)

*Seis vías que no lleva ningún mapa.*

![un trozo de la hoja vieja](../imagenes/resto_hoja.png)

![un trozo de un fondo viejo](../imagenes/resto_fondo.png)

*Trozos de dibujos anteriores que quedaron en el cartucho.*

- **25 trozos de programa** a los que no llega nadie. Dos de ellos cuentan **13 mapas y cinco fondos**: suponemos que son de una versión anterior, más corta.
- Al arrancar, el juego **prepara el azar**, y luego no lo usa para nada.
- Lleva dos rutinas de sprites, y no usa ninguno: las bolas se pintan y se borran sobre el fondo.
