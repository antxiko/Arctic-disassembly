# The sound

Everything comes from the usual sound chip, the PSG: it uses neither FM nor SCC. The MP3s come from running the cartridge and synthesising what it writes to it: they are not recorded from an MSX.

## The twelve on the list

They have titles. They can be heard one after another on [a hidden screen](SECRETS-AND-BUGS.html).

| | | |
|---|---|---|
| ARCTIC MAIN BGM | the title | <audio controls src="audio/musica_01_main.mp3"></audio> |
| ARCTIC GAME BGM | the game | <audio controls src="audio/musica_02_game.mp3"></audio> |
| GAME OVER BGM | the defeat | <audio controls src="audio/musica_03_game_over.mp3"></audio> |
| WINNER BGM | the win | <audio controls src="audio/musica_04_winner.mp3"></audio> |
| RAN RAN RAN | on loading maps 0, 8, 16 and 24 | <audio controls src="audio/musica_05_ran_ran_ran.mp3"></audio> |
| ONE NIGHT KING | 1, 9, 17 and 25 | <audio controls src="audio/musica_06_one_night_king.mp3"></audio> |
| FIGHTING BALL! | 2, 10, 18 and 26 | <audio controls src="audio/musica_07_fighting_ball.mp3"></audio> |
| NORI! NORI! | 3, 11, 19 and 27 | <audio controls src="audio/musica_08_nori_nori.mp3"></audio> |
| CITY ROUTE 201 | 4, 12, 20 and 28 | <audio controls src="audio/musica_09_city_route_201.mp3"></audio> |
| FINAL TOUCH DOWN | 5, 13, 21 and 29 | <audio controls src="audio/musica_10_final_touch_down.mp3"></audio> |
| CHILDREN PLAZA | 6, 14, 22 and 30 | <audio controls src="audio/musica_11_children_plaza.mp3"></audio> |
| PRI PRI HIPS ! | 7, 15 and 23 | <audio controls src="audio/musica_12_pri_pri_hips.mp3"></audio> |

## The others

| | |
|---|---|
| CONFIG opens | <audio controls src="audio/musica_13_abre_config.mp3"></audio> |
| It closes | <audio controls src="audio/musica_14_cierra_config.mp3"></audio> |
| An arrow or a stop | <audio controls src="audio/efecto_flecha.mp3"></audio> |
| A hole or a collision | <audio controls src="audio/efecto_hoyo_y_choque.mp3"></audio> |

## They are written as text

Inside the cartridge each tune is **a line of letters**, like this one, with the three voices separated by colons:

    T1*0R40R20R10O4$B[O5D10R$ERE20F10DD3C7O4$B10...

| | |
|---|---|
| **C D E F G A B** | the notes; **R**, a rest. After them, how long they last |
| **#** and **$**, in front | sharp and flat |
| **O4** | the octave |
| **T1** | the speed |
| **\*0** | the instrument |
| **@3** | detunes a little, so that two equal voices do not sound the same |
| **N10** | noise |
| **[ ... ]** | repeat |

The program understands five more orders, and **no tune uses them**.
