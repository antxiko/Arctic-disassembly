#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Arctic'
EDITOR = 'Artdink / Pony Canyon'
ANIO = 1989
REPOSITORIO = 'https://github.com/antxiko/Arctic-disassembly'
SHA1 = 'e8e416977f5dae3635362c513bba004ea89a0bf4'
TAM = 131072
CODIGO = 11816
DATOS = 119256
RUTINAS = 732
INSTRUCCIONES = 6060
COMENTARIOS = 2909


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Arctic</em> es un juego de Artdink, editado por Pony Canyon, para MSX. Todos los derechos sobre el juego siguen '
       'siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del '
       'original no se distribuye.',
 'en': '<em>Arctic</em> is a 1989 Artdink / Pony Canyon game for the MSX. All rights in the game remain with their holders. This '
       'is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Arctic (MSX2) - desensamblado comentado',
        'claim': 'Un rompecabezas de v&iacute;as: las bolas ruedan solas y t&uacute; solo mueves las agujas. Aqu&iacute; '
                 'est&aacute;n <b>los 31 mapas, resueltos</b> y en marcha, y las doce m&uacute;sicas con el lenguaje en que se '
                 'escribieron. Y sus secretos: <b>una lista de m&uacute;sicas de la que no se puede salir</b>, un color que se '
                 'cuela de un mapa a otro y un reloj que <b>te borra la hora del ordenador</b>.',
        'ficha': ['<b>Artdink</b>', 'editado por <b>Pony Canyon</b>', '<b>MSX2</b>, <b>128 KB</b>', 'Volcado <b>e8e41697...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la ROM</b>, y las '
                 'soluciones est&aacute;n <b>jugadas en el cartucho</b> ejecutado en un emulador nuestro, solo con teclas.'},
 'en': {'titulo': 'Arctic (MSX2) - commented disassembly',
        'claim': 'A railway puzzle: the balls roll by themselves and you only move the points. Here are <b>the 31 maps, '
                 'solved</b> and in motion, and the twelve tunes with the language they were written in. And its secrets: <b>a '
                 'list of tunes you cannot leave</b>, a colour that slips from one map to the next and a clock that <b>wipes the '
                 'time of your computer</b>.',
        'ficha': ['<b>Artdink</b>', 'published by <b>Pony Canyon</b>', '<b>MSX2</b>, <b>128 KB</b>', 'Dump <b>e8e41697...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the ROM's own "
                 'data</b>, and the solutions are <b>played on the cartridge</b> running on an emulator of ours, with keys '
                 'alone.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the balls, the points and the controls',
   'las bolas, las agujas y los controles'),
  ('THE-MAPS.html',
   'LOS-MAPAS.html',
   'The maps',
   'Los mapas',
   'all 31, and each one being solved',
   'los 31, y cada uno resolvi&eacute;ndose'),
  ('THE-SOLUTIONS.html',
   'LAS-SOLUCIONES.html',
   'The solutions',
   'Las soluciones',
   'the key presses, turn by turn',
   'las pulsaciones, vuelta a vuelta'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the screens, the rails and the balls',
   'las pantallas, las v&iacute;as y las bolas'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the twelve tunes, and how they are written',
   'las doce m&uacute;sicas, y c&oacute;mo se escriben'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'all of them', 'todos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the way in without a way out, and what was left over',
   'la entrada sin salida, y lo que sobr&oacute;')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the figures, the year and the other dumps',
   'las cifras, el a&ntilde;o y los otros volcados')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
