# El sonido

Todo sale del chip de sonido de siempre, el PSG: no usa FM ni SCC. Los MP3 salen de ejecutar el cartucho y sintetizar lo que escribe en él: no están grabados de un MSX.

## Las doce de la lista

Tienen título. Se oyen todas seguidas en [una pantalla escondida](SECRETOS-Y-FALLOS.html).

| | | |
|---|---|---|
| ARCTIC MAIN BGM | la portada | <audio controls src="../audio/musica_01_main.mp3"></audio> |
| ARCTIC GAME BGM | la partida | <audio controls src="../audio/musica_02_game.mp3"></audio> |
| GAME OVER BGM | la derrota | <audio controls src="../audio/musica_03_game_over.mp3"></audio> |
| WINNER BGM | la victoria | <audio controls src="../audio/musica_04_winner.mp3"></audio> |
| RAN RAN RAN | al cargar los mapas 0, 8, 16 y 24 | <audio controls src="../audio/musica_05_ran_ran_ran.mp3"></audio> |
| ONE NIGHT KING | 1, 9, 17 y 25 | <audio controls src="../audio/musica_06_one_night_king.mp3"></audio> |
| FIGHTING BALL! | 2, 10, 18 y 26 | <audio controls src="../audio/musica_07_fighting_ball.mp3"></audio> |
| NORI! NORI! | 3, 11, 19 y 27 | <audio controls src="../audio/musica_08_nori_nori.mp3"></audio> |
| CITY ROUTE 201 | 4, 12, 20 y 28 | <audio controls src="../audio/musica_09_city_route_201.mp3"></audio> |
| FINAL TOUCH DOWN | 5, 13, 21 y 29 | <audio controls src="../audio/musica_10_final_touch_down.mp3"></audio> |
| CHILDREN PLAZA | 6, 14, 22 y 30 | <audio controls src="../audio/musica_11_children_plaza.mp3"></audio> |
| PRI PRI HIPS ! | 7, 15 y 23 | <audio controls src="../audio/musica_12_pri_pri_hips.mp3"></audio> |

## Los demás

| | |
|---|---|
| Se abre CONFIG | <audio controls src="../audio/musica_13_abre_config.mp3"></audio> |
| Se cierra | <audio controls src="../audio/musica_14_cierra_config.mp3"></audio> |
| Una flecha o un tope | <audio controls src="../audio/efecto_flecha.mp3"></audio> |
| Un hoyo o un choque | <audio controls src="../audio/efecto_hoyo_y_choque.mp3"></audio> |

## Están escritas en texto

Dentro del cartucho cada música es **una línea de letras**, como esta, con las tres voces separadas por dos puntos:

    T1*0R40R20R10O4$B[O5D10R$ERE20F10DD3C7O4$B10...

| | |
|---|---|
| **C D E F G A B** | las notas; **R**, silencio. Detrás, cuánto duran |
| **#** y **$**, delante | sostenido y bemol |
| **O4** | la octava |
| **T1** | la velocidad |
| **\*0** | el instrumento |
| **@3** | desafina un poco, para que dos voces iguales no suenen iguales |
| **N10** | ruido |
| **[ ... ]** | repetir |

El programa entiende cinco órdenes más, y **ninguna música las usa**.
