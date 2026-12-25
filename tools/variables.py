"""Los nombres de lo que se sabe de la RAM de Arctic, de las fichas a las que apuntan IX/IY, de los parametros de las rutinas y
de los modismos que se repiten. Lo usa tools/anota.py. Cada nombre sale de leer el codigo que lo escribe y lo lee."""

VARIABLES = {
    0xC000: "ranura del cartucho", 0xC001: "ranura de la RAM en 0x8000", 0xC003: "banco que se esta leyendo", 0xC004: "semilla del azar",
    0xC006: "letras: color y marcas", 0xC007: "letra en negativo", 0xC008: "letra de doble alto", 0xC009: "color de la letra en los dos nibles",
    0xC00A: "mando 1 (codigo sin uso)", 0xC00B: "mando 2 (codigo sin uso)", 0xC00C: "entrada filtrada (codigo sin uso)", 0xC00D: "entrada anterior (codigo sin uso)",
    0xC00E: "orden del VDP: 15 registros desde R#32", 0xC01E: "orden que recupera el fondo", 0xC02E: "color de cada sprite (codigo sin uso)",
    0xC04E: "copia del H.TIMI de antes", 0xC053: "contador de cuadros", 0xC054: "teclas: fila 7", 0xC055: "teclas: fila 8 y mandos",
    0xC05A: "20 fichas de efecto de sonido", 0xC122: "efecto que manda (0xFF: ninguno)", 0xC123: "su ficha", 0xC125: "el PSG ya esta preparado",
    0xC126: "rejilla de la partida: 32 x 28 casillas", 0xC4A6: "capa recien descomprimida", 0xC4E6: "capa, desde su tercera fila",
    0xC866: "orden de la capa (bit 7: por columnas)", 0xC867: "principio de la fila o columna en curso", 0xC869: "ancho de la capa: 32", 0xC86A: "alto de la capa: 30",
    0xC86B: "escenario que se dibuja", 0xC86C: "marca de los cruces de esta capa", 0xC86D: "alto del dibujo", 0xC86E: "ancho del dibujo, en bytes",
    0xC86F: "el recuadro del borde se pinta", 0xC871: "una linea leida de la VRAM", 0xC8DD: "primera de las cuatro imagenes del fondo", 0xC8DE: "cual de las dos paletas",
    0xC8DF: "ancho del recuadro, en bytes", 0xC8E0: "alto del recuadro", 0xC8E1: "la imagen va por filas", 0xC8E2: "bytes por fila", 0xC8E3: "filas",
    0xC8E4: "tanda de bytes leida de la ROM", 0xC964: "escenario al abrir CONFIG", 0xC965: "partitura en curso", 0xC967: "sus instrumentos",
    0xC969: "principio de las tres voces", 0xC96F: "hay que mandar el tono", 0xC970: "orden al motor: 0 toca, 1 se apaga, 0xFF callado",
    0xC971: "la N (ruido) quita el tono", 0xC972: "la orden, en esta pasada", 0xC973: "suma de volumenes", 0xC974: "voz en curso (0 a 2)", 0xC975: "octava de esta nota",
    0xC976: "+1 sostenido, -1 bemol", 0xC977: "tempo (T): por cuanto se multiplica una duracion", 0xC978: "las tres fichas de voz, de 42 bytes",
    0xC9F6: "pila de repeticiones, voz 0", 0xC9F8: "su primer hueco", 0xCA06: "pila de repeticiones, voz 1", 0xCA08: "su primer hueco",
    0xCA16: "pila de repeticiones, voz 2", 0xCA18: "su primer hueco", 0xCA26: "carga a oscuras", 0xCA27: "numero de escenario (0 a 30)",
    0xCA29: "contador de cuadros en la vuelta anterior", 0xCA2A: "la hora leida: HH MM SS, una cifra por byte", 0xCA30: "nible alto que toca", 0xCA31: "paleta a medio fundir",
    0xCA51: "rojo y azul de este color", 0xCA52: "velocidad (1 a 3)", 0xCA53: "las fichas de las bolas, de 15 bytes", 0xCB34: "agujas azules: X, Y y sus dos figuras",
    0xCB8C: "agujas azules: donde estan en la rejilla", 0xCBB8: "agujas rojas: X, Y y sus dos figuras", 0xCC10: "agujas rojas: donde estan en la rejilla",
    0xCC3C: "postura de las agujas rojas", 0xCC3D: "postura de las agujas azules", 0xCC48: "lo que se suma a la casilla", 0xCC49: "nible alto cambiado", 0xCC4A: "byte leido",
    0xCC4B: "velocidad de cada bola al frenar", 0xCC5F: "flechas que se encienden en esta vuelta", 0xCC8C: "flechas de la vuelta anterior", 0xCCB9: "donde se apunta la siguiente flecha",
    0xCCBB: "hoyos que cambian en esta vuelta", 0xCCD9: "donde se apunta el siguiente hoyo", 0xCCDB: "ha habido choque", 0xCCDE: "partida perdida",
    0xCCDF: "donde se apunta el siguiente dibujo", 0xCCE3: "dibujos de esta vuelta: X, Y y figura", 0xCD1F: "donde se pinto cada bola la vez anterior", 0xCD5B: "figura en curso",
    0xCD5C: "flechas de hace dos vueltas", 0xCD89: "flechas de hace tres", 0xCDB6: "flechas de hace cuatro", 0xCDE3: "flechas de hace cinco",
    0xCF1E: "hoyos: parpadeo, paso 1", 0xCE10: "hoyos: parpadeo, paso 2", 0xCF4B: "hoyos: parpadeo, paso 3", 0xCE3D: "hoyos: parpadeo, paso 4", 0xCF78: "hoyos: parpadeo, paso 5",
    0xCE6A: "hoyos: parpadeo, paso 6", 0xCFA5: "hoyos: parpadeo, paso 7", 0xCE97: "hoyos: parpadeo, paso 8", 0xCFD2: "hoyos: parpadeo, paso 9", 0xCEC4: "hoyos: parpadeo, paso 10",
    0xCFFF: "hoyos: parpadeo, paso 11", 0xCEF1: "hoyos: parpadeo, paso 12", 0xD02C: "color de los hoyos que se vacian (2: ninguno)",
    0xF080: "copia en RAM de `pon_banco_ei`", 0xF0A0: "en RAM: `out (datos),a / ret`", 0xF0A2: "su `ret`", 0xF0A3: "en RAM: `in a,(datos) / ret`", 0xF0A5: "su `ret`",
    0xF0A6: "en RAM: `out (control),a / ret`", 0xF0A8: "su `ret`", 0xF0A9: "en RAM: `out (paleta),a / ret`", 0xF0AB: "su `ret`", 0xF0AC: "en RAM: `in a,(estado) / ret`",
    0xF0AE: "su `ret`", 0xF37F: "la pila", 0xF3DF: "copia de R#0", 0xF3E0: "copia de R#1", 0xF3F6: "SCNCNT", 0xFAF5: "DPPAGE: pagina que se ve", 0xFAF6: "ACPAGE: pagina donde se escribe",
    0xFCC1: "EXPTBL", 0xFD9F: "H.TIMI", 0xFDA0: "H.TIMI: la direccion", 0xFFE7: "copia de R#8", 0xFFE8: "copia de R#9",
}
VARIABLES.update({0x99BD: "tabla REGLAS", 0x4CC9: "tabla CAPAS", 0x8B0C: "tabla BOLAS", 0x8B4C: "tabla FICHAS", 0x9F49: "tabla PASA", 0xA20F: "tabla FIG_BOLAS", 0xA40A: "tabla FIG_FLECHA_LUZ",
                  0xA453: "tabla FIG_FLECHA", 0xA4B6: "tabla FIG_HOYO", 0xA63C: "tabla FIG_HOYO_LUZ", 0xA4ED: "tabla LISTAS_HOYOS", 0x8663: "tabla FIG_AGUJAS", 0x567F: "tabla IMAGENES",
                  0x5829: "tabla CIFRAS", 0x5856: "tabla PARTITURAS", 0x5872: "tabla INSTRUMENTOS", 0x7DCA: "tabla NOTAS", 0x7DDA: "tabla PERIODOS", 0x4442: "la letra ` `",
                  0x84AC: "PALETA_0", 0x84EC: "PALETA_2", 0x850C: "PALETA_3", 0x82C4: "TITULOS", 0x81AD: "ORDEN", 0xA17A: "tabla CRUCES, menos 2", 0x9FD6: "RUMBO_CORTO"})

BIOS = {0x0024: "ENASLT", 0x003B: "INITIO", 0x0047: "WRTVDP", 0x005F: "CHGMOD", 0x0093: "WRTPSG", 0x0096: "RDPSG", 0x0138: "RSLREG", 0x0141: "SNSMAT",
        0x015F: "EXTROM: la rutina de la SUBROM que lleva IX", 0x016B: "BIGFIL", 0x016E: "NSETRD", 0x0171: "NSTWRT", 0xF080: "pon_banco_ei, en RAM",
        0xF0A0: "un byte a la VRAM", 0xF0A3: "un byte de la VRAM", 0xF0A6: "un byte al puerto de control", 0xF0A9: "un byte a la paleta", 0xF0AC: "lee el estado", 0xC04E: "el H.TIMI de antes"}

BOLA = {0: "tipo: 0 naranja, 1 azul, 2 plateada, 3 roja", 1: "estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada", 2: "velocidad: pasos por vuelta", 3: "rumbo (0 a 15)",
        4: "paso dentro de la casilla", 5: "casilla que pisa", 6: "pasos que quedan", 7: "casilla: X", 8: "casilla: Y", 9: "punto: X", 10: "punto: Y", 11: "pasos que mide la casilla",
        12: "altura", 13: "medida de la primera casilla", 14: "velocidad de salida"}
VOZ = {0: "fase de la envolvente (4: callada, bit 7: acabada)", 1: "por donde va (bajo)", 2: "por donde va (alto)", 3: "principio (bajo)", 4: "principio (alto)", 5: "cuadros de esta nota (bajo)", 6: "cuadros de esta nota (alto)",
       7: "cuadros hasta el siguiente paso de volumen", 8: "volumen de ataque", 9: "volumen maximo", 10: "ritmo de subida", 11: "ritmo de caida", 12: "volumen sostenido", 13: "ritmo del final",
       14: "cuadros antes del final en que se apaga", 15: "volumen", 16: "octava", 17: "duracion por defecto", 18: "periodo (bajo)", 19: "periodo (alto)", 20: "portamento: 1 sube, 0xFF baja",
       21: "portamento de mas de un punto por cuadro", 22: "portamento: recorrido (bajo)", 23: "portamento: recorrido (alto)", 24: "portamento: reparto (bajo)", 25: "portamento: reparto (alto)",
       26: "portamento: resto (bajo)", 27: "portamento: resto (alto)", 28: "portamento: cuadros (bajo)", 29: "portamento: cuadros (alto)", 30: "desafinado (@)", 31: "vibrato: lo que se suma",
       32: "vibrato: el lado corto", 33: "vibrato: el lado largo", 34: "vibrato: resto", 35: "vibrato: espera", 36: "vibrato: espera que queda", 37: "vibrato: clase", 38: "vibrato: sentido",
       39: "vibrato: medio periodo", 40: "vibrato: cuadros que quedan", 41: "vibrato: profundidad"}
EFECTO = {0: "2 nuevo, 1 suena, 0 libre", 1: "mascara del mezclador", 2: "por donde va (bajo)", 3: "por donde va (alto)", 4: "principio (bajo)", 5: "principio (alto)", 6: "cuadros que faltan",
          7: "su preparacion del PSG (bajo)", 8: "su preparacion del PSG (alto)", 9: "libre", 10: "la ficha siguiente"}
ORDEN = {0: "X de origen (bajo)", 1: "X de origen (alto)", 2: "Y de origen (bajo)", 3: "pagina de origen", 4: "X de destino (bajo)", 5: "X de destino (alto)", 6: "Y de destino (bajo)", 7: "pagina de destino",
         8: "ancho (bajo)", 9: "ancho (alto)", 10: "alto (bajo)", 11: "alto (alto)", 12: "color", 13: "sentido", 14: "la orden"}
AGUJA = {0: "X (0: se acabo)", 1: "Y"}
DIBUJO = {0: "X (0xFF: se acabo)", 1: "Y", 2: "figura"}
LUZ = {0: "clase (0xFF: se acabo), X, Y"}
SITIO = {0: "X de antes", 1: "Y de antes"}
FICHA_IX = {}
FICHA_IY = {}
# (banco, desde, hasta, ficha de IX, ficha de IY)
RANGOS = [
    (0, 0x4852, 0x4897, ORDEN, None), (0, 0x4927, 0x496C, ORDEN, None), (0, 0x4BA0, 0x4CC9, EFECTO, None), (0, 0x4F34, 0x4FB5, AGUJA, None),
    (0, 0x4E97, 0x4F13, {0: "la direccion de la capa"}, None), (0, 0x5034, 0x5057, {0: "la direccion de la capa"}, None),
    (0, 0x5333, 0x5401, {0: "el recuadro que toca"}, None), (0, 0x5436, 0x545A, {0: "el sitio del rotulo"}, None), (0, 0x550F, 0x553C, {0: "la cifra"}, None),
    (0, 0x7789, 0x7E7B, VOZ, None),
    (1, 0x80EA, 0x8128, BOLA, None), (1, 0x8590, 0x8642, {0: "donde esta la aguja", 1: "(alto)"}, None), (1, 0x8642, 0x8687, {0: "donde esta la aguja"}, None),
    (1, 0x86A2, 0x871A, {0: "la figura"}, None), (1, 0x8796, 0x88B4, BOLA, None), (1, 0x8A81, 0x8B0C, BOLA, None),
    (1, 0x9708, 0x9F49, BOLA, BOLA), (1, 0x9F69, 0xA10B, BOLA, BOLA), (1, 0xA10B, 0xA184, BOLA, None), (1, 0xA19F, 0xA1F9, DIBUJO, SITIO), (1, 0xA1FF, 0xA20F, None, DIBUJO),
    (1, 0xA1B2, 0xA1C7, None, DIBUJO), (1, 0xA22F, 0xA2AF, DIBUJO, SITIO), (1, 0xA2AF, 0xA345, ORDEN, None), (1, 0xA3D0, 0xA40A, LUZ, None), (1, 0xA41C, 0xA453, LUZ, None),
    (1, 0xA465, 0xA4B6, LUZ, None), (1, 0xA4BB, 0xA4ED, {0: "una lista de hoyos"}, None), (1, 0xA5F5, 0xA63C, LUZ, None),
]
PARAMS = {
    "toca_musica": [("a", "melodia %d")], "copia_lineal": [("hl", "origen X/2, Y/2 = 0x%02X, 0x%02X"), ("de", "hasta 0x%02X, 0x%02X"), ("bc", "a 0x%02X, 0x%02X")],
    "vuelca_cuarto": [("de", "desde la RAM 0x%02X%02X"), ("hl", "a la linea 0x%02X, byte 0x%02X")], "a_banco": [("a", "mitad %d de la ROM")],
    "calca_figura": [("b", "pagina %d")], "copia_figura": [("b", "pagina %d")], "tinta_2": [("hl", "desde 0x%02X%02X"), ("bc", "0x%02X%02X bytes")],
    "tinta_3": [("hl", "desde 0x%02X%02X"), ("bc", "0x%02X%02X bytes")], "tinta_2_filas": [("hl", "desde 0x%02X%02X"), ("bc", "0x%02X%02X bytes por linea")],
    "tinta_3_filas": [("hl", "desde 0x%02X%02X"), ("bc", "0x%02X%02X bytes por linea")],
}
MODISMOS = [
    [(r"ld c,0([01][0-9a-f])h", "R#0x{0}"), (r"ld b,a", "el valor"), (r"call 00047h", "WRTVDP")],
    [(r"ld c,0([01][0-9a-f])h", "R#0x{0}"), (r"ld b,0([0-9a-f]+)h", "vale 0x{0}"), (r"call 00047h", "WRTVDP")],
    [(r"ld c,0([0-9a-f]+)h", "R#0x{0}"), (r"ld b,0([0-9a-f]+)h", "vale 0x{0}"), (r"call registro", "a mano, sin la BIOS")],
    [(r"ld a,00([01])h", "pagina {0}"), (r"ld \(0faf6h\),a", "ACPAGE: donde se escribe"), (r"ld ix,0013dh", "SETPAG"), (r"call 0015fh", "por EXTROM")],
    [(r"ld a,00([01])h", "mitad {0} de la ROM"), (r"call a_banco", "la direccion lineal, a banco y ventana")],
    [(r"add hl,hl", "x2"), (r"add hl,hl", "x4"), (r"add hl,hl", "x8"), (r"add hl,hl", "x16"), (r"add hl,hl", "x32")],
    [(r"add hl,hl", "x2"), (r"add hl,hl", "x4"), (r"add hl,hl", "x8"), (r"add hl,hl", "x16")],
    [(r"add hl,hl", "x2"), (r"add hl,hl", "x4"), (r"add hl,hl", "x8")],
    [(r"add a,a", "x2"), (r"add a,a", "x4"), (r"add a,a", "x8")],
    [(r"add a,l", "HL + A"), (r"ld l,a", None), (r"jr nc,\w+", "sin pasar de pagina"), (r"inc h", None)],
    [(r"ld de,0000fh", "la bola siguiente: 15 bytes"), (r"add i[xy],de", None)],
    [(r"ld a,0ffh", "0xFF: la lista esta vacia"), (r"ld \(hl\),a", None)],
    [(r"add a,008h", "media vuelta"), (r"and 00fh", "modulo 16")],
    [(r"ld a,\(0c000h\)", "la ranura del cartucho"), (r"ld h,080h", "en la ventana 0x8000"), (r"call 00024h", "ENASLT")],
    [(r"ld a,\(0c001h\)", "la ranura de la RAM"), (r"ld h,080h", "en la ventana 0x8000"), (r"call 00024h", "ENASLT")],
    [(r"dec bc", None), (r"ld a,b", None), (r"or c", "quedan?")],
    [(r"dec de", None), (r"ld a,d", None), (r"or e", "quedan?")],
]
VARIABLES_TRAMO = []
BITS = {0xC054: (None, None, "ESC", None, None, None, None, "RETURN"), 0xC055: ("espacio o disparo", None, None, None, "izquierda", "arriba", "abajo", "derecha")}
VDP_ORDEN = {}
