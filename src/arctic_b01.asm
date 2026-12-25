; ==========================================================================
; Arctic - Artdink, Pony Canyon - MSX2 - MegaROM de 128 KB (bancos de 16 KB) - banco 01
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS HUECO: Tres ceros
;   0x8000..0x8003  (3 bytes)
DATA_HUECO:
	defb 000h,000h,000h	; 8000

; ======================================================================
; CODIGO 0x8003..0x81ad  (426 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL JUEGO =====
; ----------------------------------------------------------------------
cambia_carga:		; Cambia entre ver como se dibuja el escenario y dibujarlo a oscuras
	ld a,(0ca26h)		;8003   ; 0xCA26 carga a oscuras
	xor 001h		;8006
	ld (0ca26h),a		;8008   ; 0xCA26 carga a oscuras
	ret			;800b
juego:		; Titulo, y segun la tecla la partida o la lista de melodias
	ld sp,0f37fh		;800c   ; 0xF37F la pila
	call 04a4eh		;800f
	call 04240h		;8012   ; la presentacion, desde negro
	call 04b4dh		;8015
	ld a,001h		;8018   ; ARCTIC MAIN BGM
	call 07748h		;801a
	call 05494h		;801d
	or a			;8020
	jp nz,lista_melodias		;8021   ; izquierda: la lista
	call 04191h		;8024
	ld a,000h		;8027   ; el primer escenario
	ld (0c8ddh),a		;8029   ; 0xC8DD primera de las cuatro imagenes del fondo
	ld (0c86bh),a		;802c   ; 0xC86B escenario que se dibuja
	ld (0ca27h),a		;802f   ; 0xCA27 numero de escenario (0 a 30)
	ld a,002h		;8032
	ld (0ca52h),a		;8034   ; velocidad 2
	ld a,001h		;8037   ; la musica del titulo se apaga
	ld (0c970h),a		;8039   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
carga:		; Dibuja el escenario CA27 desde cero
	call 04177h		;803c
	ld a,(0c054h)		;803f   ; 0xC054 teclas: fila 7
	bit 2,a		;8042   ; con ESC apretado al cargar...
	call z,cambia_carga		;8044   ; ...se cambia la manera de dibujar
	ld a,(0ca26h)		;8047   ; 0xCA26 carga a oscuras
	or a			;804a
	jr nz,L_8050		;804b
	call amanece		;804d   ; paleta ya puesta: se ve como se va pintando. Pero C8DE es aun la del tablero anterior: la ficha se lee luego (52BD)
L_8050:
	ld hl,081adh		;8050   ; ORDEN: 31 numeros, del 0 al 30, en su orden
	ld a,(0ca27h)		;8053   ; 0xCA27 numero de escenario (0 a 30)
	add a,l			;8056   ; HL + A
	ld l,a			;8057
	jr nc,L_805B		;8058   ; sin pasar de pagina
	inc h			;805a
L_805B:
	ld a,(hl)			;805b
	ld (0c86bh),a		;805c   ; 0xC86B escenario que se dibuja
	and 007h		;805f   ; una de ocho melodias, segun el numero
	add a,005h		;8061   ; de la 5 a la 12
	call 07748h		;8063
	call agujas_salida		;8066   ; las agujas, en su postura de salida
	call 0529ah		;8069   ; fondo y recuadros
	call 04fe9h		;806c   ; sombras
	call 04db3h		;806f   ; vias
	ld a,001h		;8072
	ld (0c970h),a		;8074   ; la melodia se apaga
	call prepara_hoja		;8077   ; la hoja de bolas y el original limpio
	call 04f34h		;807a
	call 04f68h		;807d
	ld a,(0ca26h)		;8080   ; 0xCA26 carga a oscuras
	or a			;8083
	jr z,empieza		;8084   ; empieza: Bolas en su sitio y a esperar RETURN. Aqui se vuelve si CONFIG no ha c
	call amanece		;8086   ; a oscuras: ahora se enciende
empieza:		; Bolas en su sitio y a esperar RETURN. Aqui se vuelve si CONFIG no ha cambiado de escenario
	ld a,000h		;8089
	call 07748h		;808b
	call pon_bolas		;808e   ; las fichas de las bolas
	call dibuja_bolas_1		;8091   ; dibujadas
	call vacia_luces		;8094   ; vacia_luces: Todas las listas de flechas y hoyos, vacias
	call hoyos_llegada		;8097   ; los hoyos, como si todas acabaran de llegar
	ld b,00ch		;809a   ; doce vueltas: el parpadeo entero de los hoyos
L_809C:
	push bc			;809c
	call hoyos_enciende		;809d   ; hoyos_enciende: El parpadeo del hoyo al que llega una bola
	pop bc			;80a0
	djnz L_809C		;80a1
	call vacia_luces		;80a3   ; vacia_luces: Todas las listas de flechas y hoyos, vacias
	call repinta_agujas		;80a6   ; las agujas que se quedaron cambiadas
espera_return:		; ESC abre CONFIG; RETURN empieza
	ld bc,04000h		;80a9   ; espera entre mirada y mirada
L_80AC:
	dec bc			;80ac
	ld a,b			;80ad
	or c			;80ae   ; quedan?
	jr nz,L_80AC		;80af
	ld a,(0c054h)		;80b1   ; 0xC054 teclas: fila 7
	bit 2,a		;80b4   ; ESC
	jp z,056c7h		;80b6
	ld a,(0c054h)		;80b9   ; 0xC054 teclas: fila 7
	bit 7,a		;80bc   ; RETURN
	jr nz,espera_return		;80be   ; espera_return: ESC abre CONFIG
	ld a,002h		;80c0   ; ARCTIC GAME BGM
	call 07748h		;80c2
	call reloj_a_cero		;80c5   ; el reloj del MSX2 a cero: el tiempo de la partida
	call suelta_todas		;80c8   ; todas las bolas salen a la vez
	call hoyos_apaga		;80cb   ; y los hoyos se apagan
vuelta:		; Una vuelta del juego
	call teclas		;80ce   ; una tecla, como mucho una cosa
	call hoyos_apaga		;80d1   ; los hoyos que se vacian
	call mueve_bolas		;80d4   ; las bolas
	call ritmo		;80d7   ; lo que falte hasta la vuelta siguiente
	call hoyos_enciende		;80da   ; los hoyos que se encienden
	call dibuja_bolas		;80dd   ; a la pantalla
	call luces_flechas		;80e0   ; las flechas
	ld a,(0ccdeh)		;80e3   ; 0xCCDE partida perdida
	or a			;80e6
	jp nz,perdido		;80e7   ; una roja ha tocado a una de color
	ld ix,0ca53h		;80ea   ; esta resuelto?
mira_bola:		; Todas las de color tienen que estar en un hoyo del suyo
	ld a,(ix+000h)		;80ee   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;80f1
	jr z,resuelto		;80f3   ; resuelto: Escenario resuelto
	ld a,(ix+000h)		;80f5   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 002h		;80f8   ; plateadas y rojas no cuentan
	jr nc,mira_siguiente		;80fa   ; mira_siguiente: La bola siguiente
	and 001h		;80fc   ; su color
	ld d,a			;80fe
	ld a,(ix+001h)		;80ff   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	ld e,a			;8102
	and 002h		;8103   ; no esta en un hoyo
	jr z,sigue_jugando		;8105   ; sigue_jugando: Falta alguna
	ld a,e			;8107
	and 001h		;8108   ; el color del hoyo
	sub d			;810a
	jr nz,sigue_jugando		;810b   ; sigue_jugando: Falta alguna
mira_siguiente:		; La bola siguiente
	ld de,0000fh		;810d   ; la bola siguiente: 15 bytes
	add ix,de		;8110
	jr mira_bola		;8112   ; mira_bola: Todas las de color tienen que estar en un hoyo del suyo
sigue_jugando:		; Falta alguna: ESC abre CONFIG, y si no, otra vuelta
	ld a,(0c054h)		;8114   ; 0xC054 teclas: fila 7
	bit 2,a		;8117   ; ESC
	jr z,L_811D		;8119
	jr vuelta		;811b   ; vuelta: Una vuelta del juego
L_811D:
	ld a,000h		;811d   ; callado
	call 07748h		;811f
	call luces_quita		;8122   ; flechas y luces, como al principio
	jp 056c7h		;8125
resuelto:		; Escenario resuelto
	ld a,001h		;8128
	ld (0c970h),a		;812a   ; la musica se apaga
	call lee_reloj		;812d   ; se para el reloj y se lee
	call frena		;8130   ; las bolas frenan
	call anochece		;8133   ; y se hace de noche
	ld a,01fh		;8136   ; el escenario 31: el de la enhorabuena
	ld (0c86bh),a		;8138   ; 0xC86B escenario que se dibuja
	ld a,005h		;813b   ; RAN RAN RAN, mientras se dibuja
	call 07748h		;813d
	call 0529ah		;8140
	call 04fe9h		;8143
	call 04db3h		;8146
	call prepara_hoja		;8149   ; prepara_hoja: Debajo de la pantalla
	call 0550fh		;814c   ; el tiempo
	ld a,0ffh		;814f
	ld (0c970h),a		;8151   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	call amanece		;8154   ; amanece: Desde negro hasta la paleta del escenario
	call pon_bolas		;8157   ; pon_bolas: De los 8 bytes de BOLAS a la ficha de 15 en 0xCA53
	call dibuja_bolas_1		;815a   ; dibuja_bolas_1: La primera vez
	call vacia_luces		;815d   ; vacia_luces: Todas las listas de flechas y hoyos, vacias
	ld a,004h		;8160   ; WINNER BGM
	call 07748h		;8162
	call suelta_todas		;8165   ; suelta_todas: Al empezar
resuelto_bucle:		; Las tres bolas dan vueltas hasta que se pulsa espacio
	call mueve_bolas		;8168   ; mueve_bolas: Una vuelta
	call ritmo		;816b   ; ritmo: Espera hasta que hayan pasado 11 - 2 x velocidad cuadros desde la vuel
	call dibuja_bolas		;816e   ; dibuja_bolas: Cada vuelta
	ld a,(0c055h)		;8171   ; 0xC055 teclas: fila 8 y mandos
	bit 0,a		;8174   ; espacio o disparo
	jr z,resuelto_sigue		;8176   ; resuelto_sigue: Al escenario siguiente
	jr resuelto_bucle		;8178   ; resuelto_bucle: Las tres bolas dan vueltas hasta que se pulsa espacio
resuelto_sigue:		; Al escenario siguiente; tras el 30, otra vez el 0: no hay final
	call frena		;817a   ; frena: Al resolver o perder
	call anochece		;817d   ; anochece: De la paleta del escenario a negro, y borra
	ld a,(0ca27h)		;8180   ; 0xCA27 numero de escenario (0 a 30)
	inc a			;8183
	cp 01fh		;8184   ; el 31 no se juega
	jr nz,L_818A		;8186
	ld a,000h		;8188
L_818A:
	ld (0ca27h),a		;818a   ; 0xCA27 numero de escenario (0 a 30)
	jp carga		;818d   ; carga: Dibuja el escenario CA27 desde cero
perdido:		; Una bola roja ha tocado a una de color
	ld a,001h		;8190
	ld (0c970h),a		;8192   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	call todas_rojas		;8195   ; todas las de color se vuelven rojas
	call frena		;8198   ; y frenan
	call 0545ah		;819b   ; el cartel
	ld a,003h		;819e   ; GAME OVER BGM
	call 07748h		;81a0
perdido_espera:		; Espacio: el mismo escenario otra vez. No hay vidas
	ld a,(0c055h)		;81a3   ; 0xC055 teclas: fila 8 y mandos
	bit 0,a		;81a6   ; espacio o disparo
	jr nz,perdido_espera		;81a8   ; perdido_espera: Espacio
	jp carga		;81aa   ; carga: Dibuja el escenario CA27 desde cero

; ----------------------------------------------------------------------
; DATOS ORDEN: 31 numeros de escenario en el orden en que se juegan: del 0 al
;   30, sin barajar
;   0x81ad..0x81cc  (31 bytes)
DATA_ORDEN:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 81ad  ................
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh	; 81bd  ...............

; ======================================================================
; CODIGO 0x81cc..0x82c4  (248 bytes)
; ======================================================================


ritmo:		; Espera hasta que hayan pasado 11 - 2 x velocidad cuadros desde la vuelta anterior: 9, 7 o 5
	ld a,(0ca29h)		;81cc   ; 0xCA29 contador de cuadros en la vuelta anterior
	ld b,a			;81cf   ; el contador de entonces
	ld a,(0ca52h)		;81d0   ; 0xCA52 velocidad (1 a 3)
	dec a			;81d3   ; velocidad 1 a 3
	add a,a			;81d4
	ld d,a			;81d5
	ld a,009h		;81d6   ; 9, 7 o 5
	sub d			;81d8
	ld d,a			;81d9
ritmo_espera:		; Cuantos van
	ld a,(0c053h)		;81da   ; 0xC053 contador de cuadros
	sub b			;81dd
	jr nc,L_81E2		;81de
	neg		;81e0
L_81E2:
	cp d			;81e2
	jr c,ritmo_espera		;81e3   ; ritmo_espera: Cuantos van
	ld a,(0c053h)		;81e5   ; 0xC053 contador de cuadros
	ld (0ca29h),a		;81e8   ; 0xCA29 contador de cuadros en la vuelta anterior
	ret			;81eb
reloj_a_cero:		; Pone a 00:00:00 la hora del MSX2, que se pierde. Es el cronometro de la partida
	ld c,00dh		;81ec   ; registro 13, el modo
	ld a,000h		;81ee   ; 0: el reloj, parado
	ld ix,001f9h		;81f0   ; WRTCLK
	call 0015fh		;81f4   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld c,000h		;81f7   ; los registros 0 a 5: segundos, minutos y horas
L_81F9:
	push bc			;81f9
	xor a			;81fa
	ld ix,001f9h		;81fb
	call 0015fh		;81ff   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	pop bc			;8202
	inc c			;8203
	ld a,c			;8204
	cp 006h		;8205
	jr nz,L_81F9		;8207
	ld c,00dh		;8209   ; modo 1: el otro bloque
	ld a,001h		;820b
	ld ix,001f9h		;820d
	call 0015fh		;8211   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld c,01ah		;8214   ; registro 10 del bloque 1
	ld a,001h		;8216   ; 24 horas
	ld ix,001f9h		;8218
	call 0015fh		;821c   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld c,00dh		;821f   ; modo
	ld a,008h		;8221   ; bit 3: en marcha
	ld ix,001f9h		;8223
	call 0015fh		;8227   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ret			;822a
lee_reloj:		; Para el reloj y apunta HH MM SS
	ld c,00dh		;822b
	ld a,000h		;822d   ; parado
	ld ix,001f9h		;822f
	call 0015fh		;8233   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld hl,0ca2ah		;8236   ; seis cifras, de las decenas de hora a las unidades de segundo
	ld b,006h		;8239
L_823B:
	push bc			;823b
	dec b			;823c
	ld c,b			;823d
	push hl			;823e
	ld ix,001f5h		;823f   ; REDCLK
	call 0015fh		;8243   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	pop hl			;8246
	and 00fh		;8247   ; cuatro bits
	ld (hl),a			;8249
	inc hl			;824a
	pop bc			;824b
	djnz L_823B		;824c
	ret			;824e
nadie_escenario:		; Pasa al fondo y al escenario siguientes, contando hasta 13. De cuando se hacia el juego: ningun salto llega aqui
	ld a,(0c8ddh)		;824f   ; 0xC8DD primera de las cuatro imagenes del fondo
	inc a			;8252
	cp 005h		;8253   ; cinco fondos
	jr nz,L_8258		;8255
	xor a			;8257
L_8258:
	ld (0c8ddh),a		;8258   ; 0xC8DD primera de las cuatro imagenes del fondo
	ld a,(0ca27h)		;825b   ; 0xCA27 numero de escenario (0 a 30)
	inc a			;825e
	cp 00dh		;825f   ; trece escenarios
	jr nz,L_8264		;8261
	xor a			;8263
L_8264:
	ld (0ca27h),a		;8264   ; 0xCA27 numero de escenario (0 a 30)
	jp carga		;8267   ; carga: Dibuja el escenario CA27 desde cero

; ----------------------------------------------------------------------
; ===== LA LISTA DE MELODIAS (izquierda en el titulo) =====
; ----------------------------------------------------------------------
lista_melodias:		; Las doce melodias con su nombre, en SCREEN 5
	call 04177h		;826a
	ld a,005h		;826d
	call 0005fh		;826f   ; BIOS CHGMOD - Switches to given screen mode | SCREEN 5
	call 04240h		;8272
	ld c,007h		;8275   ; borde negro
	ld b,000h		;8277   ; vale 0x00
	call 00047h		;8279   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld a,002h		;827c   ; letras de color 2
	ld (0c006h),a		;827e   ; 0xC006 letras: color y marcas
	call anochece_lista		;8281   ; anochece_lista: Y para apagarla
lista_otra_vez:		; Desde la primera. No tiene salida: solo se deja apagando
	ld hl,082c4h		;8284   ; 0x82C4 TITULOS
	ld b,001h		;8287
lista_una:		; Escribe el titulo y la toca
	push hl			;8289
	push bc			;828a
	call 0425ah		;828b   ; direccion y texto
	pop bc			;828e
	ld a,b			;828f
	push bc			;8290
	call 07748h		;8291
	ld bc,04a00h		;8294   ; pausa
L_8297:
	dec bc			;8297
	ld a,b			;8298
	or c			;8299   ; quedan?
	jr nz,L_8297		;829a
	call amanece_lista		;829c   ; se enciende
lista_espera:		; Hasta que se pulsa RETURN
	ld de,02000h		;829f
L_82A2:
	dec de			;82a2
	ld a,d			;82a3
	or e			;82a4   ; quedan?
	jr nz,L_82A2		;82a5
	ld a,(0c054h)		;82a7   ; 0xC054 teclas: fila 7
	bit 7,a		;82aa   ; RETURN
	jr nz,lista_espera		;82ac   ; lista_espera: Hasta que se pulsa RETURN
	ld a,001h		;82ae   ; la melodia se apaga
	ld (0c970h),a		;82b0   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	call anochece_lista		;82b3   ; y la pantalla tambien
	pop bc			;82b6
	pop hl			;82b7
	ld de,00013h		;82b8   ; 19 bytes por titulo
	add hl,de			;82bb
	inc b			;82bc
	ld a,b			;82bd
	cp 00dh		;82be   ; doce
	jr nz,lista_una		;82c0   ; lista_una: Escribe el titulo y la toca
	jr lista_otra_vez		;82c2   ; lista_otra_vez: Desde la primera. No tiene salida

; ----------------------------------------------------------------------
; DATOS TITULOS: Doce titulos de 19 bytes: VRAM (0x2820, linea 80), 16 letras
;   y un 0; y el principio de otro que no se ensenia
;   0x82c4..0x83ad  (233 bytes)
DATA_TITULOS:
	defb 020h,028h,041h,052h,043h,054h,049h,043h,020h,04dh,041h,049h,04eh,020h,042h,047h,04dh,020h,000h	; 82c4   (ARCTIC MAIN BGM .
	defb 020h,028h,041h,052h,043h,054h,049h,043h,020h,047h,041h,04dh,045h,020h,042h,047h,04dh,020h,000h	; 82d7   (ARCTIC GAME BGM .
	defb 020h,028h,020h,020h,047h,041h,04dh,045h,020h,04fh,056h,045h,052h,020h,042h,047h,04dh,020h,000h	; 82ea   (  GAME OVER BGM .
	defb 020h,028h,020h,020h,020h,057h,049h,04eh,04eh,045h,052h,020h,042h,047h,04dh,020h,020h,020h,000h	; 82fd   (   WINNER BGM   .
	defb 020h,028h,020h,020h,052h,041h,04eh,020h,052h,041h,04eh,020h,052h,041h,04eh,020h,020h,020h,000h	; 8310   (  RAN RAN RAN   .
	defb 020h,028h,020h,04fh,04eh,045h,020h,04eh,049h,047h,048h,054h,020h,04bh,049h,04eh,047h,020h,000h	; 8323   ( ONE NIGHT KING .
	defb 020h,028h,020h,046h,049h,047h,048h,054h,049h,04eh,047h,020h,042h,041h,04ch,04ch,021h,020h,000h	; 8336   ( FIGHTING BALL! .
	defb 020h,028h,020h,020h,020h,04eh,04fh,052h,049h,021h,020h,04eh,04fh,052h,049h,021h,020h,020h,000h	; 8349   (   NORI! NORI!  .
	defb 020h,028h,020h,043h,049h,054h,059h,020h,052h,04fh,055h,054h,045h,020h,032h,030h,031h,020h,000h	; 835c   ( CITY ROUTE 201 .
	defb 020h,028h,046h,049h,04eh,041h,04ch,020h,054h,04fh,055h,043h,048h,020h,044h,04fh,057h,04eh,000h	; 836f   (FINAL TOUCH DOWN.
	defb 020h,028h,020h,043h,048h,049h,04ch,044h,052h,045h,04eh,020h,050h,04ch,041h,05ah,041h,020h,000h	; 8382   ( CHILDREN PLAZA .
	defb 020h,028h,020h,050h,052h,049h,020h,050h,052h,049h,020h,048h,049h,050h,053h,020h,021h,020h,000h	; 8395   ( PRI PRI HIPS ! .
	defb 020h,028h,009h,009h,000h	; 83a8

; ======================================================================
; CODIGO 0x83ad..0x84ac  (255 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PALETAS =====
; ----------------------------------------------------------------------
amanece:		; Desde negro hasta la paleta del escenario
	call 04240h		;83ad
	call 0414ch		;83b0
	ld hl,084ach		;83b3   ; 0x84AC PALETA_0
	ld a,(0c8deh)		;83b6   ; 0xC8DE cual de las dos paletas
	or a			;83b9
	jp z,sube_paleta		;83ba   ; PALETA_0
	ld hl,084ech		;83bd   ; PALETA_2
	jp sube_paleta		;83c0   ; sube_paleta: Siete pasos
anochece:		; De la paleta del escenario a negro, y borra
	ld hl,084ach		;83c3   ; 0x84AC PALETA_0
	ld a,(0c8deh)		;83c6   ; 0xC8DE cual de las dos paletas
	or a			;83c9
	jr z,L_83CF		;83ca
	ld hl,084ech		;83cc   ; 0x84EC PALETA_2
L_83CF:
	call baja_paleta		;83cf   ; baja_paleta: Siete pasos hacia el negro
	call 04177h		;83d2
	ret			;83d5
amanece_lista:		; Lo mismo con la paleta de la lista
	call 04240h		;83d6
	call 0414ch		;83d9
	ld hl,0850ch		;83dc   ; 0x850C PALETA_3
	call sube_paleta		;83df   ; sube_paleta: Siete pasos
	ret			;83e2
anochece_lista:		; Y para apagarla
	ld hl,0850ch		;83e3   ; 0x850C PALETA_3
	call baja_paleta		;83e6   ; baja_paleta: Siete pasos hacia el negro
	call 04177h		;83e9
	ret			;83ec
sube_paleta:		; Siete pasos; en cada uno, los componentes que ya tocan suben uno
	ex de,hl			;83ed
	ld b,020h		;83ee   ; 32 bytes: la paleta en curso, a cero
	ld hl,0ca31h		;83f0   ; 0xCA31 paleta a medio fundir
L_83F3:
	ld (hl),000h		;83f3
	inc hl			;83f5
	djnz L_83F3		;83f6
	ex de,hl			;83f8
	ld de,0ca31h		;83f9   ; 0xCA31 paleta a medio fundir
	ld b,007h		;83fc   ; siete pasos
sube_paso:		; B, de 7 a 1: suben los componentes que valgan B o mas
	ld a,b			;83fe
	rlca			;83ff   ; el paso, en el nible alto
	rlca			;8400
	rlca			;8401
	rlca			;8402
	ld (0ca30h),a		;8403   ; 0xCA30 nible alto que toca
	push hl			;8406
	push de			;8407
	ld c,000h		;8408
sube_color:		; Un color: azul, rojo y verde
	ld a,(hl)			;840a
	and 00fh		;840b   ; el azul
	cp b			;840d
	jr c,L_8413		;840e
	ld a,(de)			;8410
	inc a			;8411
	ld (de),a			;8412
L_8413:
	ld a,(hl)			;8413
	and 0f0h		;8414   ; el rojo
	push hl			;8416
	ld hl,0ca30h		;8417   ; 0xCA30 nible alto que toca
	cp (hl)			;841a
	pop hl			;841b
	jr c,L_8422		;841c
	ld a,(de)			;841e
	add a,010h		;841f
	ld (de),a			;8421
L_8422:
	ld a,(de)			;8422
	ld (0ca51h),a		;8423   ; 0xCA51 rojo y azul de este color
	inc de			;8426
	inc hl			;8427
	ld a,(hl)			;8428   ; el verde
	cp b			;8429
	jr c,L_842F		;842a
	ld a,(de)			;842c
	inc a			;842d
	ld (de),a			;842e
L_842F:
	ld a,(de)			;842f
	push hl			;8430
	push de			;8431
	ld e,a			;8432   ; E = verde
	ld a,(0ca51h)		;8433   ; 0xCA51 rojo y azul de este color
	ld d,c			;8436
	ld ix,0014dh		;8437   ; SETPLT
	call 0015fh		;843b   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	pop de			;843e
	pop hl			;843f
	push bc			;8440
	ld bc,00300h		;8441   ; unas 0x300 vueltas de pausa por color
L_8444:
	dec bc			;8444
	ld a,b			;8445
	or c			;8446   ; quedan?
	jr nz,L_8444		;8447
	pop bc			;8449
	inc de			;844a
	inc hl			;844b
	inc c			;844c
	ld a,c			;844d
	cp 010h		;844e   ; 16 colores
	jr nz,sube_color		;8450   ; sube_color: Un color
	pop de			;8452
	pop hl			;8453
	dec b			;8454
	jr nz,sube_paso		;8455   ; sube_paso: B, de 7 a 1
	ret			;8457
baja_paleta:		; Siete pasos hacia el negro; cada componente baja uno hasta el 0
	push hl			;8458
	ld de,0ca31h		;8459   ; 0xCA31 paleta a medio fundir
	ld bc,00020h		;845c   ; copia de trabajo
	ldir		;845f
	pop hl			;8461
	ld de,0ca31h		;8462   ; 0xCA31 paleta a medio fundir
	ld b,007h		;8465   ; siete pasos
baja_paso:		; Un paso
	ld c,000h		;8467
	push de			;8469
baja_color:		; Azul, rojo y verde, uno menos si no son 0
	ld a,(de)			;846a
	and 00fh		;846b
	or a			;846d
	jr z,L_8473		;846e   ; ya es 0
	ld a,(de)			;8470
	dec a			;8471   ; uno menos
	ld (de),a			;8472
L_8473:
	ld a,(de)			;8473
	and 0f0h		;8474
	or a			;8476
	jr z,L_847D		;8477   ; ya es 0
	ld a,(de)			;8479
	sub 010h		;847a   ; uno menos
	ld (de),a			;847c
L_847D:
	ld a,(de)			;847d
	ld (0ca51h),a		;847e   ; 0xCA51 rojo y azul de este color
	inc de			;8481
	ld a,(de)			;8482
	or a			;8483
	jr z,L_8488		;8484   ; ya es 0
	dec a			;8486   ; uno menos
	ld (de),a			;8487
L_8488:
	push de			;8488
	ld e,a			;8489
	ld a,(0ca51h)		;848a   ; 0xCA51 rojo y azul de este color
	ld d,c			;848d
	ld ix,0014dh		;848e   ; SETPLT
	call 0015fh		;8492   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	pop de			;8495
	push bc			;8496
	ld bc,00300h		;8497   ; pausa
L_849A:
	dec bc			;849a
	ld a,b			;849b
	or c			;849c   ; quedan?
	jr nz,L_849A		;849d
	pop bc			;849f
	inc de			;84a0
	inc c			;84a1
	ld a,c			;84a2
	cp 010h		;84a3   ; 16 colores
	jr nz,baja_color		;84a5   ; baja_color: Azul, rojo y verde, uno menos si no son 0
	pop de			;84a7
	dec b			;84a8
	jr nz,baja_paso		;84a9   ; baja_paso: Un paso
	ret			;84ab

; ----------------------------------------------------------------------
; DATOS PALETA_0: Rojo y azul en un byte, verde en el siguiente, 16 colores:
;   escenarios 0 a 10 y 20 a 30
;   0x84ac..0x84cc  (32 bytes)
DATA_PALETA_0:
	defb 000h,000h	; 84ac
	defb 022h,002h	; 84ae
	defb 003h,000h	; 84b0
	defb 000h,000h	; 84b2
	defb 017h,001h	; 84b4
	defb 025h,003h	; 84b6
	defb 074h,003h	; 84b8
	defb 027h,006h	; 84ba
	defb 061h,005h	; 84bc
	defb 057h,003h	; 84be
	defb 061h,002h	; 84c0
	defb 074h,006h	; 84c2
	defb 060h,004h	; 84c4
	defb 077h,004h	; 84c6
	defb 077h,007h	; 84c8
	defb 001h,003h	; 84ca

; ----------------------------------------------------------------------
; DATOS PALETA_1: Igual que la 0 menos el color 2 (1, 1, 1 en vez de 0, 0, 3):
;   nadie la carga
;   0x84cc..0x84ec  (32 bytes)
DATA_PALETA_1:
	defb 000h,000h	; 84cc
	defb 022h,002h	; 84ce
	defb 001h,001h	; 84d0
	defb 000h,000h	; 84d2
	defb 017h,001h	; 84d4
	defb 025h,003h	; 84d6
	defb 074h,003h	; 84d8
	defb 027h,006h	; 84da
	defb 061h,005h	; 84dc
	defb 057h,003h	; 84de
	defb 061h,002h	; 84e0
	defb 074h,006h	; 84e2
	defb 060h,004h	; 84e4
	defb 077h,004h	; 84e6
	defb 077h,007h	; 84e8
	defb 001h,003h	; 84ea

; ----------------------------------------------------------------------
; DATOS PALETA_2: Igual que la 0 menos el color 2 (1, 0, 1): escenarios 11 a
;   19 y el de la enhorabuena
;   0x84ec..0x850c  (32 bytes)
DATA_PALETA_2:
	defb 000h,000h	; 84ec
	defb 022h,002h	; 84ee
	defb 011h,000h	; 84f0
	defb 000h,000h	; 84f2
	defb 017h,001h	; 84f4
	defb 025h,003h	; 84f6
	defb 074h,003h	; 84f8
	defb 027h,006h	; 84fa
	defb 061h,005h	; 84fc
	defb 057h,003h	; 84fe
	defb 061h,002h	; 8500
	defb 074h,006h	; 8502
	defb 060h,004h	; 8504
	defb 077h,004h	; 8506
	defb 077h,007h	; 8508
	defb 001h,003h	; 850a

; ----------------------------------------------------------------------
; DATOS PALETA_3: La de la lista de melodias: negro, negro y 14 blancos
;   0x850c..0x852c  (32 bytes)
DATA_PALETA_3:
	defb 000h,000h	; 850c
	defb 000h,000h	; 850e
	defb 077h,007h	; 8510
	defb 077h,007h	; 8512
	defb 077h,007h	; 8514
	defb 077h,007h	; 8516
	defb 077h,007h	; 8518
	defb 077h,007h	; 851a
	defb 077h,007h	; 851c
	defb 077h,007h	; 851e
	defb 077h,007h	; 8520
	defb 077h,007h	; 8522
	defb 077h,007h	; 8524
	defb 077h,007h	; 8526
	defb 077h,007h	; 8528
	defb 077h,007h	; 852a

; ======================================================================
; CODIGO 0x852c..0x8663  (311 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS BOLAS Y LAS AGUJAS, AL EMPEZAR =====
; ----------------------------------------------------------------------
pon_bolas:		; De los 8 bytes de BOLAS a la ficha de 15 en 0xCA53
	ld de,0ca53h		;852c   ; 0xCA53 las fichas de las bolas, de 15 bytes
	ld a,(0c86bh)		;852f   ; 0xC86B escenario que se dibuja
	add a,a			;8532   ; palabras
	ld hl,08b0ch		;8533   ; 0x8B0C tabla BOLAS
	add a,l			;8536   ; HL + A
	ld l,a			;8537
	jr nc,L_853B		;8538   ; sin pasar de pagina
	inc h			;853a
L_853B:
	ld a,(hl)			;853b
	inc hl			;853c
	ld h,(hl)			;853d
	ld l,a			;853e
pon_bola:		; Una bola
	ld a,(hl)			;853f
	cp 0ffh		;8540   ; 0xFF: no hay mas
	jr z,L_858C		;8542
	ld (de),a			;8544   ; el tipo
	inc hl			;8545
	inc de			;8546
	ld a,(hl)			;8547   ; el estado
	ld (de),a			;8548
	inc hl			;8549
	inc de			;854a
	xor a			;854b   ; velocidad 0: todavia no sale
	ld (de),a			;854c
	inc de			;854d
	ld a,(hl)			;854e   ; el rumbo
	ld (de),a			;854f
	inc hl			;8550
	inc de			;8551
	ld a,(hl)			;8552   ; lo que mide la primera casilla, para luego
	push af			;8553
	ld a,004h		;8554   ; paso 4: el centro de la casilla
	ld (de),a			;8556
	inc hl			;8557
	inc de			;8558
	ld a,(hl)			;8559   ; la altura, para luego
	push af			;855a
	xor a			;855b
	ld (de),a			;855c
	inc hl			;855d
	inc de			;855e
	xor a			;855f
	ld (de),a			;8560
	inc de			;8561
	ld b,(hl)			;8562   ; X, en casillas
	ld a,b			;8563
	ld (de),a			;8564
	inc hl			;8565
	inc de			;8566
	ld c,(hl)			;8567   ; Y
	ld a,c			;8568
	ld (de),a			;8569
	inc hl			;856a
	inc de			;856b
	ld a,b			;856c   ; el punto: X por 8...
	add a,a			;856d   ; x2
	add a,a			;856e   ; x4
	add a,a			;856f   ; x8
	add a,004h		;8570   ; ...mas 4
	ld (de),a			;8572
	inc de			;8573
	ld a,c			;8574
	add a,a			;8575   ; x2
	add a,a			;8576   ; x4
	add a,a			;8577   ; x8
	add a,004h		;8578
	ld (de),a			;857a
	inc de			;857b
	ld a,008h		;857c   ; ocho pasos por casilla
	ld (de),a			;857e
	inc de			;857f
	pop af			;8580
	ld (de),a			;8581
	inc de			;8582
	pop af			;8583
	ld (de),a			;8584
	inc de			;8585
	ld a,(hl)			;8586   ; la velocidad de salida, para cuando se suelte
	inc hl			;8587
	ld (de),a			;8588
	inc de			;8589
	jr pon_bola		;858a   ; pon_bola: Una bola
L_858C:
	ld a,0ffh		;858c
	ld (de),a			;858e
	ret			;858f
busca_agujas:		; Recorre la rejilla y hace dos listas: las azules (0x20 a 0x2F y 0x91) y las rojas (0x30 a 0x4F y 0x90)
	ld hl,0c126h		;8590   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	ld de,0cb34h		;8593   ; 0xCB34 agujas azules: X, Y y sus dos figuras
	ld ix,0cb8ch		;8596   ; 0xCB8C agujas azules: donde estan en la rejilla
	ld c,000h		;859a   ; 28 filas
L_859C:
	ld b,000h		;859c
busca_azules:		; Las azules
	ld a,(hl)			;859e
	cp 020h		;859f   ; menos de 0x20: no
	jr nc,L_85A5		;85a1
	jr L_85D6		;85a3
L_85A5:
	cp 091h		;85a5   ; 0x91: una aguja de cruce
	jp z,azul_cruce		;85a7   ; azul_cruce: La 0x91
	cp 030h		;85aa   ; de 0x30 en adelante: no
	jr nc,L_85D6		;85ac
	sub 020h		;85ae
	add a,a			;85b0
	ld (ix+000h),l		;85b1   ; donde esta en la rejilla
	inc ix		;85b4
	ld (ix+000h),h		;85b6   ; +0x00 donde esta la aguja
	inc ix		;85b9
	push hl			;85bb
	ld hl,08663h		;85bc   ; 0x8663 tabla FIG_AGUJAS
	add a,l			;85bf   ; HL + A
	ld l,a			;85c0
	jr nc,apunta_azul		;85c1   ; apunta_azul: X, Y y las figuras de sus dos posturas
	inc h			;85c3
apunta_azul:		; X, Y y las figuras de sus dos posturas
	ld a,b			;85c4
	ld (de),a			;85c5
	inc de			;85c6   ; X
	ld a,c			;85c7
	ld (de),a			;85c8
	inc de			;85c9   ; Y
	ld a,(hl)			;85ca
	add a,004h		;85cb   ; las azules son las cuatro de despues
	ld (de),a			;85cd   ; figura sin cambiar
	inc de			;85ce
	inc hl			;85cf
	ld a,(hl)			;85d0
	add a,004h		;85d1
	ld (de),a			;85d3   ; figura de la otra postura
	inc de			;85d4
	pop hl			;85d5
L_85D6:
	inc hl			;85d6
	inc b			;85d7
	ld a,b			;85d8
	cp 020h		;85d9   ; 32 columnas
	jr c,busca_azules		;85db   ; busca_azules: Las azules
	inc c			;85dd
	ld a,c			;85de
	cp 01ch		;85df   ; 28 filas
	jr c,L_859C		;85e1
	xor a			;85e3
	ld (de),a			;85e4   ; X = 0 cierra la lista
	ld (ix+000h),a		;85e5   ; +0x00 donde esta la aguja
	ld (ix+001h),a		;85e8   ; +0x01 (alto)
	ld hl,0c126h		;85eb   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	ld de,0cbb8h		;85ee   ; 0xCBB8 agujas rojas: X, Y y sus dos figuras
	ld ix,0cc10h		;85f1   ; 0xCC10 agujas rojas: donde estan en la rejilla
	ld c,000h		;85f5
L_85F7:
	ld b,000h		;85f7
busca_rojas:		; Las rojas
	ld a,(hl)			;85f9
	cp 030h		;85fa   ; menos de 0x30: no
	jr nc,L_8600		;85fc
	jr L_862C		;85fe
L_8600:
	cp 090h		;8600   ; 0x90: la otra aguja de cruce
	jr z,roja_cruce		;8602   ; roja_cruce: La 0x90
	cp 050h		;8604   ; de 0x50 en adelante: no
	jr nc,L_862C		;8606
	sub 030h		;8608
	add a,a			;860a
	ld (ix+000h),l		;860b   ; +0x00 donde esta la aguja
	inc ix		;860e
	ld (ix+000h),h		;8610   ; +0x00 donde esta la aguja
	inc ix		;8613
	push hl			;8615
	ld hl,08663h		;8616   ; 0x8663 tabla FIG_AGUJAS
	add a,l			;8619   ; HL + A
	ld l,a			;861a
	jr nc,apunta_roja		;861b   ; apunta_roja: X, Y y sus dos figuras
	inc h			;861d
apunta_roja:		; X, Y y sus dos figuras
	ld a,b			;861e
	ld (de),a			;861f   ; X
	inc de			;8620
	ld a,c			;8621
	ld (de),a			;8622   ; Y
	inc de			;8623
	ld a,(hl)			;8624
	ld (de),a			;8625   ; figura sin cambiar
	inc de			;8626
	inc hl			;8627
	ld a,(hl)			;8628
	ld (de),a			;8629   ; figura de la otra postura
	inc de			;862a
	pop hl			;862b
L_862C:
	inc hl			;862c
	inc b			;862d
	ld a,b			;862e
	cp 020h		;862f
	jr c,busca_rojas		;8631   ; busca_rojas: Las rojas
	inc c			;8633
	ld a,c			;8634
	cp 01ch		;8635
	jr c,L_85F7		;8637
	xor a			;8639
	ld (de),a			;863a
	ld (ix+000h),a		;863b   ; +0x00 donde esta la aguja
	ld (ix+001h),a		;863e   ; +0x01 (alto)
	ret			;8641
azul_cruce:		; La 0x91
	ld (ix+000h),l		;8642   ; +0x00 donde esta la aguja
	inc ix		;8645
	ld (ix+000h),h		;8647   ; +0x00 donde esta la aguja
	inc ix		;864a
	push hl			;864c
	ld hl,08683h		;864d
	jp apunta_azul		;8650   ; apunta_azul: X, Y y las figuras de sus dos posturas
roja_cruce:		; La 0x90
	ld (ix+000h),l		;8653   ; +0x00 donde esta la aguja
	inc ix		;8656
	ld (ix+000h),h		;8658   ; +0x00 donde esta la aguja
	inc ix		;865b
	push hl			;865d
	ld hl,08685h		;865e
	jr apunta_roja		;8661   ; apunta_roja: X, Y y sus dos figuras

; ----------------------------------------------------------------------
; DATOS FIG_AGUJAS: Parejas de figuras (0 `-`, 1 `/`, 2 `|`, 3 `\`), sin
;   cambiar y cambiada, de las casillas 0x20 a 0x2F (y 0x30 a 0x3F); y las de
;   0x91 y 0x90
;   0x8663..0x8687  (36 bytes)
DATA_FIG_AGUJAS:
	defb 002h,001h,002h,003h,002h,001h,002h,003h,001h,002h,001h,000h,001h,002h,001h,000h	; 8663  ................
	defb 000h,001h,000h,003h,000h,001h,000h,003h,003h,002h,003h,000h,003h,002h,003h,000h	; 8673  ................
	defb 003h,001h	; 8683
	defb 001h,003h	; 8685

; ======================================================================
; CODIGO 0x8687..0x871a  (147 bytes)
; ======================================================================


prepara_hoja:		; Debajo de la pantalla (linea 212) deja las figuras que se mueven, y copia la pagina entera a la 1
	ld a,001h		;8687   ; pagina 1
	ld (0faf6h),a		;8689   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;868c   ; SETPAG
	call 0015fh		;8690   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call 0510ah		;8693   ; la hoja otra vez, en la pagina 1
	ld a,000h		;8696   ; pagina 0
	ld (0faf6h),a		;8698   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;869b   ; SETPAG
	call 0015fh		;869f   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld ix,0871ah		;86a2
	ld b,000h		;86a6
	ld c,06ah		;86a8   ; linea 212
hoja_fila:		; 21 figuras por fila
	push bc			;86aa
hoja_figura:		; Una figura
	push bc			;86ab
	ld d,(ix+000h)		;86ac   ; +0x00 la figura
	inc ix		;86af
	ld a,d			;86b1
	cp 0ffh		;86b2   ; 0xFF: no hay mas
	jr z,L_86E3		;86b4
	rrca			;86b6
	rrca			;86b7
	rrca			;86b8
	and 01eh		;86b9   ; el nible alto por 2
	ld e,a			;86bb
	add a,a			;86bc
	add a,e			;86bd   ; por 6: la linea, a medias
	add a,080h		;86be   ; mas 256 lineas
	ld l,a			;86c0
	add a,006h		;86c1
	ld e,a			;86c3
	ld a,d			;86c4   ; el nible bajo
	and 00fh		;86c5
	add a,a			;86c7
	ld d,a			;86c8
	add a,a			;86c9
	add a,d			;86ca
	add a,a			;86cb   ; por 12: el byte
	ld h,a			;86cc
	add a,00ch		;86cd
	ld d,a			;86cf
	call 047c9h		;86d0   ; 24 x 12 puntos
	pop bc			;86d3
	ld a,00ch		;86d4
	add a,b			;86d6
	ld b,a			;86d7
	cp 0fch		;86d8   ; 21 figuras
	jr nz,hoja_figura		;86da   ; hoja_figura: Una figura
	pop bc			;86dc
	ld a,006h		;86dd   ; 12 lineas mas abajo
	add a,c			;86df
	ld c,a			;86e0
	jr hoja_fila		;86e1   ; hoja_fila: 21 figuras por fila
L_86E3:
	pop bc			;86e3
	pop bc			;86e4
	ld hl,0e0cch		;86e5   ; las cuatro vias rectas de la segunda capa
	ld d,00ch		;86e8   ; 12 lineas
L_86EA:
	push hl			;86ea
	push de			;86eb
	ld bc,00030h		;86ec   ; 0x0030 bytes
	call tinta_2		;86ef   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	pop de			;86f2
	pop hl			;86f3
	inc h			;86f4
	dec d			;86f5
	jr nz,L_86EA		;86f6
	ld hl,0ec00h		;86f8   ; y las de la tercera
	ld d,00ch		;86fb
L_86FD:
	push hl			;86fd
	push de			;86fe
	ld bc,00030h		;86ff   ; 0x0030 bytes
	call tinta_3		;8702   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	pop de			;8705
	pop hl			;8706
	inc h			;8707
	dec d			;8708
	jr nz,L_86FD		;8709
	ld hl,00000h		;870b   ; y toda la pagina 0, a la 1: el original limpio
	ld d,0ffh		;870e
	ld e,06ah		;8710
	ld b,000h		;8712
	ld c,080h		;8714
	call 047c9h		;8716
	ret			;8719

; ----------------------------------------------------------------------
; DATOS FIGURAS: Las 46 figuras de debajo de la pantalla: ocho posturas de
;   aguja, ocho flechas apagadas y ocho encendidas, el tope apagado y los dos
;   hoyos encendidos, el tope encendido y los dos hoyos apagados, las cuatro
;   bolas y tres veces las cuatro vias rectas
;   0x871a..0x8749  (47 bytes)
DATA_FIGURAS:
	defb 082h,083h,084h,085h,086h,087h,088h,089h	; 871a  ........
	defb 040h,041h,042h,043h,044h,045h,046h,047h	; 8722  @ABCDEFG
	defb 095h,096h,097h,098h,099h,09ah,09bh,09ch	; 872a  ........
	defb 010h,011h,012h	; 8732
	defb 09dh,09eh,09fh	; 8735
	defb 08ah,08bh,08ch,08dh	; 8738
	defb 001h,002h,003h,004h,001h,002h,003h,004h,001h,002h,003h,004h	; 873c  ............
	defb 0ffh	; 8748

; ======================================================================
; CODIGO 0x8749..0x8b0c  (963 bytes)
; ======================================================================


repinta_agujas:		; Al volver a empezar: si alguna familia quedo cambiada, la cambia otra vez
	ld a,(0cc3ch)		;8749   ; 0xCC3C postura de las agujas rojas
	or a			;874c
	jr z,L_8752		;874d
	call tecla_rojas		;874f   ; tecla_rojas: Cambia las agujas rojas
L_8752:
	ld a,(0cc3dh)		;8752   ; 0xCC3D postura de las agujas azules
	or a			;8755
	ret z			;8756
	jp tecla_azules		;8757   ; tecla_azules: Cambia las agujas azules
agujas_salida:		; Las agujas en su postura de salida y ningun hoyo que cambiar
	xor a			;875a
	ld (0cc3ch),a		;875b   ; 0xCC3C postura de las agujas rojas
	ld (0cc3dh),a		;875e   ; 0xCC3D postura de las agujas azules
	ld hl,0ccbbh		;8761   ; 0xCCBB hoyos que cambian en esta vuelta
	ld a,0ffh		;8764   ; 0xFF: la lista esta vacia
	ld (hl),a			;8766
	ld (0ccd9h),hl		;8767   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld a,002h		;876a
	ld (0d02ch),a		;876c   ; 0xD02C color de los hoyos que se vacian (2: ninguno)
	ret			;876f

; ----------------------------------------------------------------------
; ===== LAS TECLAS =====
; ----------------------------------------------------------------------
teclas:		; RETURN suelta todas; si no, por este orden: abajo, arriba, derecha, izquierda
	ld hl,0ccbbh		;8770   ; 0xCCBB hoyos que cambian en esta vuelta
	ld a,0ffh		;8773   ; 0xFF: la lista esta vacia
	ld (hl),a			;8775
	ld (0ccd9h),hl		;8776   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld a,(0c054h)		;8779   ; la lista de hoyos que cambian, vacia
	bit 7,a		;877c   ; RETURN
	jr z,tecla_return		;877e   ; tecla_return: Las de los dos colores
	ld a,(0c055h)		;8780   ; 0xC055 teclas: fila 8 y mandos
	bit 6,a		;8783   ; abajo: las que estan en un hoyo azul
	jr z,tecla_abajo		;8785   ; tecla_abajo: Suelta las que estan en un hoyo azul
	bit 5,a		;8787   ; arriba: las que estan en un hoyo naranja
	jp z,tecla_arriba		;8789   ; tecla_arriba: Suelta las que estan en un hoyo naranja
	bit 7,a		;878c   ; derecha: agujas rojas
	jr z,tecla_rojas		;878e   ; tecla_rojas: Cambia las agujas rojas
	bit 4,a		;8790   ; izquierda: agujas azules
	jp z,tecla_azules		;8792   ; tecla_azules: Cambia las agujas azules
	ret			;8795
suelta_todas:		; Al empezar: todas las bolas, esten en un hoyo o no
	ld ix,0ca53h		;8796   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_879A:
	ld a,(ix+000h)		;879a   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;879d   ; 0xFF: no hay mas
	ret z			;879f
	ld a,(ix+001h)		;87a0   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 002h		;87a3   ; no se usa
	ld a,004h		;87a5   ; recien soltada
	ld (ix+001h),a		;87a7   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	ld a,(ix+00dh)		;87aa   ; +0x0D medida de la primera casilla
	ld (ix+00bh),a		;87ad   ; +0x0B pasos que mide la casilla
	ld a,004h		;87b0   ; desde el centro
	ld (ix+004h),a		;87b2   ; +0x04 paso dentro de la casilla
	ld a,(ix+00eh)		;87b5   ; su velocidad de salida
	ld (ix+002h),a		;87b8   ; +0x02 velocidad: pasos por vuelta
	ld a,(ix+000h)		;87bb   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 002h		;87be   ; las de color encienden y apagan su hoyo
	jr nc,L_87C5		;87c0
	call vacia_hoyo		;87c2   ; vacia_hoyo: Apunta que se apague el hoyo que deja detras
L_87C5:
	ld de,0000fh		;87c5   ; la bola siguiente: 15 bytes
	add ix,de		;87c8
	jr L_879A		;87ca
tecla_return:		; Las de los dos colores
	call tecla_abajo		;87cc   ; tecla_abajo: Suelta las que estan en un hoyo azul
	call tecla_arriba		;87cf   ; tecla_arriba: Suelta las que estan en un hoyo naranja
	ld a,002h		;87d2   ; no se corta el parpadeo de ninguno
	ld (0d02ch),a		;87d4   ; 0xD02C color de los hoyos que se vacian (2: ninguno)
	ret			;87d7
tecla_rojas:		; Cambia las agujas rojas: el dibujo y la rejilla
	ld a,(0cc3ch)		;87d8   ; 0xCC3C postura de las agujas rojas
	xor 001h		;87db
	ld (0cc3ch),a		;87dd   ; 0xCC3C postura de las agujas rojas
	call 04f68h		;87e0
	call cambia_rojas		;87e3   ; cambia_rojas: Suma o quita 0x20 a las casillas de las agujas rojas
	ret			;87e6
tecla_abajo:		; Suelta las que estan en un hoyo azul
	ld a,001h		;87e7   ; los azules dejan de parpadear
	ld (0d02ch),a		;87e9   ; 0xD02C color de los hoyos que se vacian (2: ninguno)
	ld ix,0ca53h		;87ec   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_87F0:
	ld a,(ix+000h)		;87f0   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;87f3
	ret z			;87f5
	ld a,(ix+001h)		;87f6   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 003h		;87f9   ; estado 3: en un hoyo azul
	cp 003h		;87fb
	jr nz,L_8818		;87fd
	ld a,(ix+001h)		;87ff   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 004h		;8802   ; sin acabar de salir
	jr nz,L_8818		;8804
	ld a,004h		;8806   ; recien soltada
	ld (ix+001h),a		;8808   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	ld a,008h		;880b   ; ocho pasos
	ld (ix+00bh),a		;880d   ; +0x0B pasos que mide la casilla
	ld a,004h		;8810   ; desde el centro
	ld (ix+004h),a		;8812   ; +0x04 paso dentro de la casilla
	call vacia_hoyo		;8815   ; vacia_hoyo: Apunta que se apague el hoyo que deja detras
L_8818:
	ld de,0000fh		;8818   ; la bola siguiente: 15 bytes
	add ix,de		;881b
	jr L_87F0		;881d
tecla_azules:		; Cambia las agujas azules
	ld a,(0cc3dh)		;881f   ; 0xCC3D postura de las agujas azules
	xor 001h		;8822
	ld (0cc3dh),a		;8824   ; 0xCC3D postura de las agujas azules
	call 04f34h		;8827
	call cambia_azules		;882a   ; cambia_azules: Lo mismo con las azules
	ret			;882d
tecla_arriba:		; Suelta las que estan en un hoyo naranja
	ld a,000h		;882e   ; los naranjas dejan de parpadear
	ld (0d02ch),a		;8830   ; 0xD02C color de los hoyos que se vacian (2: ninguno)
	ld ix,0ca53h		;8833   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_8837:
	ld a,(ix+000h)		;8837   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;883a
	ret z			;883c
	ld a,(ix+001h)		;883d   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 003h		;8840   ; estado 2: en un hoyo naranja
	cp 002h		;8842
	jr nz,L_885F		;8844
	ld a,(ix+001h)		;8846   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 004h		;8849   ; sin acabar de salir
	jr nz,L_885F		;884b
	ld a,004h		;884d   ; recien soltada
	ld (ix+001h),a		;884f   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	ld a,008h		;8852   ; ocho pasos
	ld (ix+00bh),a		;8854   ; +0x0B pasos que mide la casilla
	ld a,004h		;8857   ; desde el centro
	ld (ix+004h),a		;8859   ; +0x04 paso dentro de la casilla
	call vacia_hoyo		;885c   ; vacia_hoyo: Apunta que se apague el hoyo que deja detras
L_885F:
	ld de,0000fh		;885f   ; la bola siguiente: 15 bytes
	add ix,de		;8862
	jr L_8837		;8864
vacia_hoyo:		; Apunta que se apague el hoyo que deja detras
	ld h,(ix+007h)		;8866   ; +0x07 casilla: X
	ld l,(ix+008h)		;8869   ; +0x08 casilla: Y
	ld a,(ix+003h)		;886c   ; +0x03 rumbo (0 a 15)
	or a			;886f   ; segun el rumbo, el hoyo esta en la casilla de detras
	jr z,L_8880		;8870
	cp 008h		;8872
	jr z,L_8883		;8874
	cp 004h		;8876
	jr z,L_887D		;8878
	inc h			;887a
	jr L_8884		;887b
L_887D:
	dec h			;887d
	jr L_8884		;887e
L_8880:
	inc l			;8880
	jr L_8884		;8881
L_8883:
	dec l			;8883
L_8884:
	push hl			;8884   ; X e Y del hoyo
	ld a,h			;8885
	ld h,000h		;8886
	add hl,hl			;8888   ; Y por 32
	add hl,hl			;8889   ; x4
	add hl,hl			;888a   ; x8
	add hl,hl			;888b   ; x16
	add hl,hl			;888c   ; x32
	add a,l			;888d   ; HL + A
	ld l,a			;888e
	jr nc,L_8892		;888f   ; sin pasar de pagina
	inc h			;8891
L_8892:
	ld de,0c126h		;8892   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	add hl,de			;8895
	ld a,(hl)			;8896   ; la casilla del hoyo
	and 001h		;8897   ; par o impar
	xor 001h		;8899   ; 0 naranja, 1 azul
	pop de			;889b
	ld hl,(0ccd9h)		;889c   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld (hl),a			;889f
	inc hl			;88a0
	ld a,d			;88a1
	add a,a			;88a2   ; X por 8
	add a,a			;88a3   ; x4
	add a,a			;88a4   ; x8
	ld (hl),a			;88a5
	inc hl			;88a6
	ld a,e			;88a7
	add a,a			;88a8   ; Y por 8
	add a,a			;88a9   ; x4
	add a,a			;88aa   ; x8
	ld (hl),a			;88ab
	inc hl			;88ac
	ld a,0ffh		;88ad   ; la lista se cierra con 0xFF
	ld (hl),a			;88af
	ld (0ccd9h),hl		;88b0   ; 0xCCD9 donde se apunta el siguiente hoyo
	ret			;88b3
cambia_rojas:		; Suma o quita 0x20 a las casillas de las agujas rojas
	ld a,(0cc3ch)		;88b4   ; 0xCC3C postura de las agujas rojas
	or a			;88b7
	jr nz,L_88BE		;88b8
	ld a,0e0h		;88ba   ; 0xE0: menos 0x20
	jr L_88C0		;88bc
L_88BE:
	ld a,020h		;88be
L_88C0:
	ld (0cc48h),a		;88c0   ; 0xCC48 lo que se suma a la casilla
	ld hl,0cc10h		;88c3   ; 0xCC10 agujas rojas: donde estan en la rejilla
cambia_roja:		; Una
	ld e,(hl)			;88c6
	inc hl			;88c7
	ld d,(hl)			;88c8
	inc hl			;88c9
	ld a,d			;88ca
	or e			;88cb
	ret z			;88cc   ; direccion 0: no hay mas
	ld a,(0cc48h)		;88cd   ; 0xCC48 lo que se suma a la casilla
	ld b,a			;88d0
	ld a,(de)			;88d1
	add a,b			;88d2
	ld (de),a			;88d3
	jr cambia_roja		;88d4   ; cambia_roja: Una
cambia_azules:		; Lo mismo con las azules
	ld a,(0cc3dh)		;88d6   ; 0xCC3D postura de las agujas azules
	or a			;88d9
	jr nz,L_88E0		;88da
	ld a,0e0h		;88dc   ; 0xE0: menos 0x20
	jr L_88E2		;88de
L_88E0:
	ld a,020h		;88e0
L_88E2:
	ld (0cc48h),a		;88e2   ; 0xCC48 lo que se suma a la casilla
	ld hl,0cb8ch		;88e5   ; 0xCB8C agujas azules: donde estan en la rejilla
cambia_azul:		; Una
	ld e,(hl)			;88e8
	inc hl			;88e9
	ld d,(hl)			;88ea
	inc hl			;88eb
	ld a,d			;88ec
	or e			;88ed
	ret z			;88ee   ; direccion 0: no hay mas
	ld a,(0cc48h)		;88ef   ; 0xCC48 lo que se suma a la casilla
	ld b,a			;88f2
	ld a,(de)			;88f3
	add a,b			;88f4
	ld (de),a			;88f5
	jr cambia_azul		;88f6   ; cambia_azul: Una

; ----------------------------------------------------------------------
; ===== EL COLOR DE LAS CAPAS =====
; ----------------------------------------------------------------------
tinta_capa_2:		; Tine de azul la hoja, por trozos: solo las vias, no los hoyos ni las bolas
	ld hl,00000h		;88f8   ; desde 0x0000
	ld bc,00c00h		;88fb   ; 0x0C00 bytes
	call tinta_2		;88fe   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	ld hl,00c30h		;8901   ; desde 0x0C30
	ld bc,000d0h		;8904   ; 0x00D0 bytes por linea
	call tinta_2_filas		;8907   ; tinta_2_filas: BC bytes en cada una de 12 lineas
	ld hl,01800h		;890a   ; desde 0x1800
	ld bc,01800h		;890d   ; 0x1800 bytes
	call tinta_2		;8910   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	ld hl,03060h		;8913   ; desde 0x3060
	ld bc,000a0h		;8916   ; 0x00A0 bytes por linea
	call tinta_2_filas		;8919   ; tinta_2_filas: BC bytes en cada una de 12 lineas
	ld hl,03c00h		;891c   ; desde 0x3C00
	ld bc,00c00h		;891f   ; 0x0C00 bytes
	call tinta_2		;8922   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	ld hl,0486ch		;8925   ; desde 0x486C
	ld bc,00018h		;8928   ; 0x0018 bytes por linea
	call tinta_2_filas		;892b   ; tinta_2_filas: BC bytes en cada una de 12 lineas
	ld hl,05400h		;892e   ; desde 0x5400
	ld bc,00060h		;8931   ; 0x0060 bytes por linea
	call tinta_2_filas		;8934   ; tinta_2_filas: BC bytes en cada una de 12 lineas
	ld hl,06000h		;8937   ; desde 0x6000
	ld bc,00c00h		;893a   ; 0x0C00 bytes
	call tinta_2		;893d   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	ret			;8940
tinta_2_filas:		; BC bytes en cada una de 12 lineas
	ld d,00ch		;8941
L_8943:
	push de			;8943
	push hl			;8944   ; la linea
	push bc			;8945
	call tinta_2		;8946   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	pop bc			;8949
	pop hl			;894a
	inc h			;894b   ; una linea mas abajo
	pop de			;894c
	dec d			;894d
	jr nz,L_8943		;894e   ; 12 lineas
	ret			;8950
tinta_2:		; BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla por azules
	xor a			;8951
	ld (0cc49h),a		;8952   ; 0xCC49 nible alto cambiado
	call 0016eh		;8955   ; BIOS NSETRD - Same function as SETRD (with 16-bit VRAM-address) | NSETRD
	call 0f0a3h		;8958
	ld (0cc4ah),a		;895b   ; 0xCC4A byte leido
	ld d,a			;895e
	or a			;895f
	jr z,L_89BE		;8960   ; los dos nibles de fondo
	and 0f0h		;8962
	cp 080h		;8964   ; el 8 pasa a 5
	jr z,L_8980		;8966
	cp 0a0h		;8968   ; el 10 pasa a 2
	jr z,L_8984		;896a
	cp 0b0h		;896c   ; el 11 pasa a 13
	jr z,L_8988		;896e
	cp 0d0h		;8970   ; el 13 pasa a 7
	jr z,L_897C		;8972
	cp 0c0h		;8974   ; y el 12 a 5
	jr nz,L_898A		;8976
	ld a,050h		;8978
	jr L_898A		;897a
L_897C:
	ld a,070h		;897c
	jr L_898A		;897e
L_8980:
	ld a,050h		;8980
	jr L_898A		;8982
L_8984:
	ld a,020h		;8984
	jr L_898A		;8986
L_8988:
	ld a,0d0h		;8988
L_898A:
	ld (0cc49h),a		;898a   ; 0xCC49 nible alto cambiado
	ld a,(0cc4ah)		;898d   ; 0xCC4A byte leido
	and 00fh		;8990
	cp 008h		;8992   ; y lo mismo con el de la derecha
	jr z,L_89AE		;8994
	cp 00ah		;8996
	jr z,L_89B2		;8998
	cp 00bh		;899a
	jr z,L_89B6		;899c
	cp 00dh		;899e
	jr z,L_89AA		;89a0
	cp 00ch		;89a2
	jr nz,L_89B8		;89a4
	ld a,005h		;89a6
	jr L_89B8		;89a8
L_89AA:
	ld a,007h		;89aa
	jr L_89B8		;89ac
L_89AE:
	ld a,005h		;89ae
	jr L_89B8		;89b0
L_89B2:
	ld a,002h		;89b2
	jr L_89B8		;89b4
L_89B6:
	ld a,00dh		;89b6
L_89B8:
	ld d,a			;89b8
	ld a,(0cc49h)		;89b9   ; 0xCC49 nible alto cambiado
	add a,d			;89bc   ; los dos juntos
	ld d,a			;89bd
L_89BE:
	call 00171h		;89be   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld a,d			;89c1
	call 0f0a0h		;89c2
	inc hl			;89c5
	dec bc			;89c6
	ld a,b			;89c7
	or c			;89c8   ; quedan?
	jr nz,tinta_2		;89c9   ; tinta_2: BC bytes de la VRAM desde HL, cambiando los colores de la via amarilla
	ret			;89cb
tinta_capa_3:		; Tine de rojo la hoja, para la tercera capa
	ld hl,00000h		;89cc   ; desde 0x0000
	ld bc,00c00h		;89cf   ; 0x0C00 bytes
	call tinta_3		;89d2   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	ld hl,00c30h		;89d5   ; desde 0x0C30
	ld bc,000d0h		;89d8   ; 0x00D0 bytes por linea
	call tinta_3_filas		;89db   ; tinta_3_filas: BC bytes en cada una de 12 lineas
	ld hl,01800h		;89de   ; desde 0x1800
	ld bc,01800h		;89e1   ; 0x1800 bytes
	call tinta_3		;89e4   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	ld hl,03c00h		;89e7   ; desde 0x3C00
	ld bc,00c00h		;89ea   ; 0x0C00 bytes
	call tinta_3		;89ed   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	ld hl,0486ch		;89f0   ; desde 0x486C
	ld bc,00018h		;89f3   ; 0x0018 bytes por linea
	call tinta_3_filas		;89f6   ; tinta_3_filas: BC bytes en cada una de 12 lineas
	ld hl,05400h		;89f9   ; desde 0x5400
	ld bc,00060h		;89fc   ; 0x0060 bytes por linea
	call tinta_3_filas		;89ff   ; tinta_3_filas: BC bytes en cada una de 12 lineas
	ld hl,06000h		;8a02   ; desde 0x6000
	ld bc,00c00h		;8a05   ; 0x0C00 bytes
	call tinta_3		;8a08   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	ret			;8a0b
tinta_3_filas:		; BC bytes en cada una de 12 lineas
	ld d,00ch		;8a0c
L_8A0E:
	push de			;8a0e
	push hl			;8a0f   ; la linea
	push bc			;8a10
	call tinta_3		;8a11   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	pop bc			;8a14
	pop hl			;8a15
	inc h			;8a16   ; una linea mas abajo
	pop de			;8a17
	dec d			;8a18
	jr nz,L_8A0E		;8a19   ; 12 lineas
	ret			;8a1b
tinta_3:		; BC bytes de la VRAM desde HL, de amarillo a rojo
	xor a			;8a1c
	ld (0cc49h),a		;8a1d   ; 0xCC49 nible alto cambiado
	call 0016eh		;8a20   ; BIOS NSETRD - Same function as SETRD (with 16-bit VRAM-address) | NSETRD
	call 0f0a3h		;8a23
	ld (0cc4ah),a		;8a26   ; 0xCC4A byte leido
	ld d,a			;8a29
	or a			;8a2a
	jr z,L_8A73		;8a2b   ; los dos nibles de fondo
	and 0f0h		;8a2d
	cp 080h		;8a2f   ; el 8 pasa a 10
	jr z,L_8A3F		;8a31
	cp 0b0h		;8a33   ; el 11 pasa a 12
	jr z,L_8A47		;8a35
	cp 0e0h		;8a37   ; el 14 pasa a 6
	jr z,L_8A43		;8a39
	cp 0c0h		;8a3b   ; y el 12 a 10
	jr nz,L_8A49		;8a3d
L_8A3F:
	ld a,0a0h		;8a3f
	jr L_8A49		;8a41
L_8A43:
	ld a,060h		;8a43
	jr L_8A49		;8a45
L_8A47:
	ld a,0c0h		;8a47
L_8A49:
	ld (0cc49h),a		;8a49   ; 0xCC49 nible alto cambiado
	ld a,(0cc4ah)		;8a4c   ; 0xCC4A byte leido
	and 00fh		;8a4f
	jr z,L_8A6D		;8a51
	cp 008h		;8a53   ; y lo mismo con el de la derecha
	jr z,L_8A63		;8a55
	cp 00bh		;8a57
	jr z,L_8A6B		;8a59
	cp 00eh		;8a5b
	jr z,L_8A67		;8a5d
	cp 00ch		;8a5f
	jr nz,L_8A6D		;8a61
L_8A63:
	ld a,00ah		;8a63
	jr L_8A6D		;8a65
L_8A67:
	ld a,006h		;8a67
	jr L_8A6D		;8a69
L_8A6B:
	ld a,00ch		;8a6b
L_8A6D:
	ld d,a			;8a6d
	ld a,(0cc49h)		;8a6e   ; 0xCC49 nible alto cambiado
	add a,d			;8a71
	ld d,a			;8a72
L_8A73:
	call 00171h		;8a73   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld a,d			;8a76
	call 0f0a0h		;8a77
	inc hl			;8a7a
	dec bc			;8a7b
	ld a,b			;8a7c
	or c			;8a7d   ; quedan?
	jr nz,tinta_3		;8a7e   ; tinta_3: BC bytes de la VRAM desde HL, de amarillo a rojo
	ret			;8a80

; ----------------------------------------------------------------------
; ===== FRENAR Y PERDER =====
; ----------------------------------------------------------------------
frena:		; Al resolver o perder: el tope de velocidad baja de 7 a 2, cada vez durante mas vueltas
	ld ix,0ca53h		;8a81   ; 0xCA53 las fichas de las bolas, de 15 bytes
	ld hl,0cc4bh		;8a85   ; 0xCC4B velocidad de cada bola al frenar
L_8A88:
	ld a,(ix+000h)		;8a88   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;8a8b
	jr z,frena_topes		;8a8d   ; frena_topes: Siete, seis... dos
	ld a,(ix+002h)		;8a8f   ; la velocidad que lleva
	ld (hl),a			;8a92
	inc hl			;8a93
	ld a,0ffh		;8a94   ; 0xFF: la lista esta vacia
	ld (hl),a			;8a96
	ld de,0000fh		;8a97   ; la bola siguiente: 15 bytes
	add ix,de		;8a9a
	jr L_8A88		;8a9c
frena_topes:		; Siete, seis... dos
	ld b,007h		;8a9e
L_8AA0:
	push bc			;8aa0
	call frena_tope		;8aa1   ; frena_tope: Baja a B las que vayan mas deprisa
	call frena_pon		;8aa4   ; frena_pon: Y lo pasa a las fichas
	pop bc			;8aa7
	push bc			;8aa8
	ld a,008h		;8aa9   ; 1, 2, 3... 6 vueltas con cada tope
	sub b			;8aab
	ld b,a			;8aac
L_8AAD:
	push bc			;8aad
	call mueve_bolas		;8aae   ; mueve_bolas: Una vuelta
	call ritmo		;8ab1   ; ritmo: Espera hasta que hayan pasado 11 - 2 x velocidad cuadros desde la vuel
	call dibuja_bolas		;8ab4   ; dibuja_bolas: Cada vuelta
	call luces_flechas		;8ab7   ; luces_flechas: Las flechas y los topes por los que pasa una bola
	pop bc			;8aba
	djnz L_8AAD		;8abb
	pop bc			;8abd
	dec b			;8abe
	ld a,b			;8abf   ; el 1 ya no
	cp 001h		;8ac0
	jr nz,L_8AA0		;8ac2
	ret			;8ac4
frena_tope:		; Baja a B las que vayan mas deprisa
	ld d,b			;8ac5
	ld hl,0cc4bh		;8ac6   ; 0xCC4B velocidad de cada bola al frenar
L_8AC9:
	ld c,(hl)			;8ac9
	ld a,c			;8aca
	cp 0ffh		;8acb   ; 0xFF: no hay mas
	ret z			;8acd
	cp b			;8ace   ; ya va mas despacio
	jr c,L_8AD3		;8acf
	ld a,d			;8ad1
	ld (hl),a			;8ad2
L_8AD3:
	inc hl			;8ad3
	jr L_8AC9		;8ad4
frena_pon:		; Y lo pasa a las fichas
	ld ix,0ca53h		;8ad6   ; 0xCA53 las fichas de las bolas, de 15 bytes
	ld hl,0cc4bh		;8ada   ; 0xCC4B velocidad de cada bola al frenar
L_8ADD:
	ld a,(ix+000h)		;8add   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;8ae0
	ret z			;8ae2
	ld a,(hl)			;8ae3
	ld (ix+002h),a		;8ae4   ; +0x02 velocidad: pasos por vuelta
	inc hl			;8ae7
	ld de,0000fh		;8ae8   ; la bola siguiente: 15 bytes
	add ix,de		;8aeb
	jr L_8ADD		;8aed
todas_rojas:		; Las bolas de color pasan a tipo 3
	ld ix,0ca53h		;8aef   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_8AF3:
	ld a,(ix+000h)		;8af3   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;8af6
	ret z			;8af8
	ld a,(ix+000h)		;8af9   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 002h		;8afc   ; solo las de color
	jr nc,L_8B05		;8afe
	ld a,003h		;8b00
	ld (ix+000h),a		;8b02   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
L_8B05:
	ld de,0000fh		;8b05   ; la bola siguiente: 15 bytes
	add ix,de		;8b08
	jr L_8AF3		;8b0a

; ----------------------------------------------------------------------
; DATOS BOLAS: 32 punteros a las bolas de cada escenario
;   0x8b0c..0x8b4c  (64 bytes)
DATA_BOLAS:
	defw 08fach,08fddh,09016h,0905fh,09088h,090d9h,0910ah,0915bh	; 8b0c
	defw 09194h,091c5h,091deh,0920fh,09258h,092a9h,092fah,09333h	; 8b1c
	defw 09384h,093d5h,0940eh,09457h,094a8h,094c1h,09502h,09523h	; 8b2c
	defw 09554h,095a5h,095e6h,09617h,09638h,09671h,096a2h,096c3h	; 8b3c

; ----------------------------------------------------------------------
; DATOS FICHAS: 32 punteros a la ficha de cada tablero
;   0x8b4c..0x8b8c  (64 bytes)
DATA_FICHAS:
	defw 08b8ch,08badh,08bceh,08befh,08c10h,08c31h,08c52h,08c73h	; 8b4c
	defw 08c94h,08cb5h,08cd6h,08cf7h,08d18h,08d39h,08d5ah,08d7bh	; 8b5c
	defw 08d9ch,08dbdh,08ddeh,08dffh,08e20h,08e41h,08e62h,08e83h	; 8b6c
	defw 08ea4h,08ec5h,08ee6h,08f07h,08f28h,08f49h,08f6ah,08f8bh	; 8b7c

; ----------------------------------------------------------------------
; DATOS TABLEROS: 32 fichas de 33 bytes: marcas (bit 0, paleta; bit 1, fondo),
;   cinco filas de seis recuadros y el sitio del rotulo en casillas (X, Y)
;   0x8b8c..0x8fac  (1056 bytes)
DATA_TABLEROS:
	defb 000h	; 8b8c
	defb 001h,000h,000h,001h,001h,000h	; 8b8d
	defb 000h,000h,001h,001h,001h,000h	; 8b93
	defb 000h,001h,001h,001h,001h,000h	; 8b99
	defb 000h,001h,001h,001h,000h,000h	; 8b9f
	defb 001h,000h,001h,000h,000h,000h	; 8ba5
	defb 012h,014h	; 8bab
	defb 000h	; 8bad
	defb 000h,001h,001h,001h,001h,001h	; 8bae
	defb 001h,000h,001h,001h,001h,001h	; 8bb4
	defb 000h,001h,001h,001h,001h,001h	; 8bba
	defb 000h,001h,000h,001h,000h,001h	; 8bc0
	defb 001h,001h,001h,001h,001h,001h	; 8bc6
	defb 008h,00fh	; 8bcc
	defb 000h	; 8bce
	defb 001h,000h,001h,001h,000h,001h	; 8bcf
	defb 000h,001h,000h,001h,001h,001h	; 8bd5
	defb 000h,001h,001h,001h,001h,001h	; 8bdb
	defb 000h,000h,001h,001h,001h,001h	; 8be1
	defb 001h,000h,000h,001h,000h,001h	; 8be7
	defb 000h,000h	; 8bed
	defb 000h	; 8bef
	defb 001h,001h,001h,001h,001h,001h	; 8bf0
	defb 000h,000h,000h,001h,001h,001h	; 8bf6
	defb 000h,001h,001h,000h,001h,001h	; 8bfc
	defb 001h,000h,000h,001h,001h,001h	; 8c02
	defb 000h,001h,001h,001h,001h,001h	; 8c08
	defb 000h,000h	; 8c0e
	defb 000h	; 8c10
	defb 000h,001h,000h,000h,000h,001h	; 8c11
	defb 001h,001h,001h,000h,001h,001h	; 8c17
	defb 000h,001h,001h,001h,001h,001h	; 8c1d
	defb 000h,000h,001h,001h,001h,000h	; 8c23
	defb 001h,000h,000h,001h,000h,000h	; 8c29
	defb 00ah,015h	; 8c2f
	defb 000h	; 8c31
	defb 001h,000h,000h,001h,000h,000h	; 8c32
	defb 000h,000h,000h,001h,000h,000h	; 8c38
	defb 000h,001h,001h,001h,001h,001h	; 8c3e
	defb 000h,000h,000h,001h,000h,000h	; 8c44
	defb 001h,000h,000h,001h,000h,000h	; 8c4a
	defb 013h,013h	; 8c50
	defb 000h	; 8c52
	defb 001h,001h,000h,000h,000h,001h	; 8c53
	defb 000h,001h,001h,000h,001h,001h	; 8c59
	defb 000h,001h,001h,000h,001h,001h	; 8c5f
	defb 000h,001h,000h,000h,000h,001h	; 8c65
	defb 001h,000h,000h,000h,000h,000h	; 8c6b
	defb 00ah,012h	; 8c71
	defb 000h	; 8c73
	defb 001h,000h,001h,001h,001h,000h	; 8c74
	defb 000h,001h,000h,000h,000h,001h	; 8c7a
	defb 000h,001h,000h,000h,000h,001h	; 8c80
	defb 000h,001h,000h,000h,000h,001h	; 8c86
	defb 001h,000h,001h,001h,001h,000h	; 8c8c
	defb 000h,000h	; 8c92
	defb 000h	; 8c94
	defb 000h,000h,000h,000h,000h,000h	; 8c95
	defb 000h,000h,000h,000h,000h,000h	; 8c9b
	defb 000h,000h,001h,000h,001h,000h	; 8ca1
	defb 000h,001h,000h,000h,000h,001h	; 8ca7
	defb 000h,000h,000h,000h,000h,000h	; 8cad
	defb 00ah,011h	; 8cb3
	defb 000h	; 8cb5
	defb 000h,000h,001h,001h,000h,000h	; 8cb6
	defb 000h,001h,001h,001h,001h,001h	; 8cbc
	defb 000h,001h,001h,001h,001h,001h	; 8cc2
	defb 000h,000h,000h,000h,001h,001h	; 8cc8
	defb 000h,000h,000h,000h,001h,001h	; 8cce
	defb 006h,014h	; 8cd4
	defb 000h	; 8cd6
	defb 001h,000h,001h,000h,001h,000h	; 8cd7
	defb 000h,001h,000h,001h,000h,001h	; 8cdd
	defb 000h,001h,000h,001h,000h,001h	; 8ce3
	defb 000h,000h,001h,000h,001h,000h	; 8ce9
	defb 000h,001h,001h,001h,001h,001h	; 8cef
	defb 00ah,00eh	; 8cf5
	defb 001h	; 8cf7
	defb 000h,001h,001h,001h,001h,001h	; 8cf8
	defb 000h,001h,001h,000h,001h,001h	; 8cfe
	defb 000h,001h,001h,001h,001h,001h	; 8d04
	defb 000h,001h,001h,001h,001h,001h	; 8d0a
	defb 000h,000h,000h,000h,000h,000h	; 8d10
	defb 000h,000h	; 8d16
	defb 001h	; 8d18
	defb 000h,000h,000h,000h,000h,000h	; 8d19
	defb 001h,001h,001h,001h,001h,001h	; 8d1f
	defb 001h,001h,001h,001h,001h,001h	; 8d25
	defb 001h,001h,001h,001h,001h,001h	; 8d2b
	defb 000h,000h,000h,000h,000h,000h	; 8d31
	defb 00ah,000h	; 8d37
	defb 001h	; 8d39
	defb 001h,000h,001h,001h,001h,001h	; 8d3a
	defb 000h,001h,001h,001h,001h,001h	; 8d40
	defb 000h,000h,000h,001h,000h,000h	; 8d46
	defb 000h,000h,000h,000h,001h,001h	; 8d4c
	defb 001h,000h,001h,000h,001h,000h	; 8d52
	defb 002h,00eh	; 8d58
	defb 001h	; 8d5a
	defb 000h,000h,000h,000h,000h,000h	; 8d5b
	defb 000h,000h,001h,001h,001h,000h	; 8d61
	defb 000h,000h,001h,001h,001h,000h	; 8d67
	defb 000h,000h,000h,000h,000h,000h	; 8d6d
	defb 000h,000h,000h,000h,000h,000h	; 8d73
	defb 00ah,016h	; 8d79
	defb 001h	; 8d7b
	defb 001h,000h,001h,001h,001h,000h	; 8d7c
	defb 000h,001h,000h,000h,000h,000h	; 8d82
	defb 000h,001h,001h,001h,000h,001h	; 8d88
	defb 000h,000h,001h,001h,001h,001h	; 8d8e
	defb 001h,000h,000h,001h,001h,001h	; 8d94
	defb 00eh,007h	; 8d9a
	defb 001h	; 8d9c
	defb 001h,000h,001h,001h,001h,000h	; 8d9d
	defb 000h,001h,001h,001h,001h,001h	; 8da3
	defb 000h,000h,000h,000h,001h,000h	; 8da9
	defb 000h,001h,001h,001h,001h,001h	; 8daf
	defb 001h,000h,000h,001h,000h,001h	; 8db5
	defb 007h,00bh	; 8dbb
	defb 001h	; 8dbd
	defb 000h,000h,000h,000h,000h,000h	; 8dbe
	defb 000h,001h,001h,000h,000h,000h	; 8dc4
	defb 000h,000h,001h,001h,000h,000h	; 8dca
	defb 000h,000h,001h,001h,000h,000h	; 8dd0
	defb 001h,000h,000h,000h,000h,000h	; 8dd6
	defb 00eh,001h	; 8ddc
	defb 001h	; 8dde
	defb 000h,000h,000h,001h,000h,000h	; 8ddf
	defb 000h,000h,000h,001h,000h,000h	; 8de5
	defb 000h,000h,000h,001h,000h,000h	; 8deb
	defb 001h,001h,001h,001h,000h,000h	; 8df1
	defb 000h,000h,000h,001h,000h,000h	; 8df7
	defb 012h,013h	; 8dfd
	defb 001h	; 8dff
	defb 001h,000h,000h,001h,000h,000h	; 8e00
	defb 001h,000h,000h,001h,000h,000h	; 8e06
	defb 001h,000h,000h,001h,000h,000h	; 8e0c
	defb 001h,000h,000h,001h,000h,000h	; 8e12
	defb 001h,000h,000h,001h,000h,000h	; 8e18
	defb 001h,016h	; 8e1e
	defb 002h	; 8e20
	defb 001h,000h,001h,000h,001h,000h	; 8e21
	defb 000h,001h,000h,001h,000h,001h	; 8e27
	defb 001h,000h,001h,000h,001h,000h	; 8e2d
	defb 000h,001h,000h,001h,000h,001h	; 8e33
	defb 001h,000h,001h,000h,001h,000h	; 8e39
	defb 013h,016h	; 8e3f
	defb 002h	; 8e41
	defb 000h,001h,001h,001h,001h,001h	; 8e42
	defb 001h,001h,001h,001h,001h,001h	; 8e48
	defb 001h,001h,001h,001h,001h,001h	; 8e4e
	defb 000h,000h,000h,000h,000h,000h	; 8e54
	defb 000h,000h,000h,000h,000h,000h	; 8e5a
	defb 00ah,013h	; 8e60
	defb 002h	; 8e62
	defb 000h,000h,000h,000h,000h,000h	; 8e63
	defb 000h,000h,000h,000h,000h,000h	; 8e69
	defb 000h,000h,000h,001h,000h,000h	; 8e6f
	defb 000h,000h,000h,000h,000h,001h	; 8e75
	defb 000h,000h,000h,000h,000h,000h	; 8e7b
	defb 008h,013h	; 8e81
	defb 002h	; 8e83
	defb 001h,001h,001h,001h,001h,000h	; 8e84
	defb 001h,001h,000h,000h,001h,000h	; 8e8a
	defb 001h,001h,001h,001h,001h,001h	; 8e90
	defb 001h,001h,000h,000h,001h,001h	; 8e96
	defb 001h,000h,001h,001h,000h,001h	; 8e9c
	defb 000h,000h	; 8ea2
	defb 002h	; 8ea4
	defb 000h,001h,001h,001h,001h,001h	; 8ea5
	defb 001h,000h,001h,001h,001h,001h	; 8eab
	defb 000h,001h,000h,001h,001h,001h	; 8eb1
	defb 001h,000h,000h,001h,001h,001h	; 8eb7
	defb 000h,001h,001h,001h,001h,001h	; 8ebd
	defb 002h,001h	; 8ec3
	defb 002h	; 8ec5
	defb 001h,000h,001h,000h,001h,000h	; 8ec6
	defb 001h,001h,000h,001h,000h,001h	; 8ecc
	defb 001h,000h,001h,000h,001h,000h	; 8ed2
	defb 001h,001h,000h,001h,000h,001h	; 8ed8
	defb 001h,001h,001h,001h,001h,001h	; 8ede
	defb 00ah,013h	; 8ee4
	defb 002h	; 8ee6
	defb 001h,001h,001h,001h,001h,001h	; 8ee7
	defb 001h,001h,001h,000h,001h,001h	; 8eed
	defb 001h,001h,000h,001h,000h,001h	; 8ef3
	defb 001h,000h,001h,001h,001h,000h	; 8ef9
	defb 000h,000h,000h,000h,000h,000h	; 8eff
	defb 00ah,003h	; 8f05
	defb 002h	; 8f07
	defb 000h,001h,001h,000h,001h,001h	; 8f08
	defb 000h,001h,000h,001h,000h,001h	; 8f0e
	defb 000h,000h,001h,001h,001h,000h	; 8f14
	defb 000h,001h,000h,001h,000h,001h	; 8f1a
	defb 000h,001h,001h,000h,001h,001h	; 8f20
	defb 013h,011h	; 8f26
	defb 002h	; 8f28
	defb 001h,001h,001h,001h,001h,001h	; 8f29
	defb 001h,001h,001h,001h,001h,001h	; 8f2f
	defb 001h,001h,001h,001h,001h,001h	; 8f35
	defb 001h,001h,001h,001h,001h,001h	; 8f3b
	defb 001h,001h,001h,001h,001h,001h	; 8f41
	defb 000h,000h	; 8f47
	defb 002h	; 8f49
	defb 000h,000h,000h,000h,000h,000h	; 8f4a
	defb 000h,001h,001h,001h,001h,001h	; 8f50
	defb 000h,000h,000h,000h,001h,001h	; 8f56
	defb 000h,000h,001h,001h,001h,001h	; 8f5c
	defb 001h,000h,000h,000h,000h,000h	; 8f62
	defb 010h,002h	; 8f68
	defb 002h	; 8f6a
	defb 000h,001h,001h,001h,001h,001h	; 8f6b
	defb 001h,001h,001h,001h,001h,001h	; 8f71
	defb 000h,000h,001h,000h,000h,000h	; 8f77
	defb 000h,001h,001h,001h,000h,000h	; 8f7d
	defb 001h,001h,000h,000h,000h,000h	; 8f83
	defb 013h,00eh	; 8f89
	defb 001h,000h	; 8f8b
	defb 000h,000h	; 8f8d
	defb 000h,000h	; 8f8f
	defb 000h,000h	; 8f91
	defb 000h,000h	; 8f93
	defb 000h,000h	; 8f95
	defb 000h,000h	; 8f97
	defb 000h,000h	; 8f99
	defb 000h,000h	; 8f9b
	defb 000h,000h	; 8f9d
	defb 000h,000h	; 8f9f
	defb 000h,000h	; 8fa1
	defb 000h,000h	; 8fa3
	defb 000h,000h	; 8fa5
	defb 000h,000h	; 8fa7
	defb 000h,00ah	; 8fa9
	defb 011h	; 8fab

; ----------------------------------------------------------------------
; DATOS BOLAS_00: Escenario 0: 6 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x8fac..0x8fdd  (49 bytes)
DATA_BOLAS_00:
	defb 000h,002h,008h,008h,000h,014h,002h,003h	; 8fac  ........
	defb 001h,002h,008h,008h,000h,010h,002h,003h	; 8fb4  ........
	defb 002h,002h,008h,008h,000h,012h,002h,003h	; 8fbc  ........
	defb 000h,002h,000h,008h,000h,00ah,016h,003h	; 8fc4  ........
	defb 001h,002h,000h,008h,000h,006h,016h,003h	; 8fcc  ........
	defb 002h,002h,000h,008h,000h,008h,016h,003h	; 8fd4  ........
	defb 0ffh	; 8fdc

; ----------------------------------------------------------------------
; DATOS BOLAS_01: Escenario 1: 7 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x8fdd..0x9016  (57 bytes)
DATA_BOLAS_01:
	defb 002h,001h,004h,008h,000h,003h,001h,003h	; 8fdd  ........
	defb 001h,003h,004h,008h,000h,006h,003h,003h	; 8fe5  ........
	defb 000h,003h,004h,008h,000h,00bh,003h,003h	; 8fed  ........
	defb 001h,003h,004h,008h,000h,010h,003h,003h	; 8ff5  ........
	defb 000h,003h,004h,008h,000h,015h,003h,003h	; 8ffd  ........
	defb 002h,001h,004h,008h,000h,004h,00ah,003h	; 9005  ........
	defb 002h,001h,004h,008h,000h,017h,00ah,003h	; 900d  ........
	defb 0ffh	; 9015

; ----------------------------------------------------------------------
; DATOS BOLAS_02: Escenario 2: 9 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9016..0x905f  (73 bytes)
DATA_BOLAS_02:
	defb 001h,002h,004h,008h,000h,016h,001h,003h	; 9016  ........
	defb 000h,002h,00ch,008h,000h,019h,005h,003h	; 901e  ........
	defb 000h,002h,004h,008h,002h,010h,005h,003h	; 9026  ........
	defb 001h,002h,004h,008h,002h,010h,00eh,003h	; 902e  ........
	defb 000h,002h,00ch,008h,000h,014h,014h,003h	; 9036  ........
	defb 001h,002h,004h,008h,000h,013h,016h,003h	; 903e  ........
	defb 002h,002h,000h,008h,002h,003h,003h,003h	; 9046  ........
	defb 002h,002h,008h,008h,000h,009h,00fh,003h	; 904e  ........
	defb 002h,002h,008h,008h,000h,009h,013h,003h	; 9056  ........
	defb 0ffh	; 905e

; ----------------------------------------------------------------------
; DATOS BOLAS_03: Escenario 3: 5 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x905f..0x9088  (41 bytes)
DATA_BOLAS_03:
	defb 002h,002h,00ch,008h,005h,011h,002h,001h	; 905f  ........
	defb 000h,002h,00ch,008h,004h,01ch,001h,003h	; 9067  ........
	defb 001h,002h,004h,008h,003h,010h,005h,003h	; 906f  ........
	defb 000h,002h,00ch,008h,002h,01ch,009h,003h	; 9077  ........
	defb 001h,002h,004h,008h,001h,010h,00dh,003h	; 907f  ........
	defb 0ffh	; 9087

; ----------------------------------------------------------------------
; DATOS BOLAS_04: Escenario 4: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9088..0x90d9  (81 bytes)
DATA_BOLAS_04:
	defb 000h,003h,004h,008h,004h,003h,001h,003h	; 9088  ........
	defb 001h,003h,00ch,008h,004h,01ch,001h,003h	; 9090  ........
	defb 001h,003h,004h,008h,000h,009h,00ch,003h	; 9098  ........
	defb 000h,003h,00ch,008h,000h,016h,00ch,003h	; 90a0  ........
	defb 000h,003h,004h,008h,000h,009h,010h,003h	; 90a8  ........
	defb 002h,001h,002h,008h,004h,003h,005h,003h	; 90b0  ........
	defb 002h,001h,002h,008h,004h,003h,008h,003h	; 90b8  ........
	defb 002h,001h,00eh,008h,004h,01ch,005h,003h	; 90c0  ........
	defb 002h,001h,00eh,008h,004h,01ch,008h,003h	; 90c8  ........
	defb 001h,002h,00ch,008h,000h,016h,010h,003h	; 90d0  ........
	defb 0ffh	; 90d8

; ----------------------------------------------------------------------
; DATOS BOLAS_05: Escenario 5: 6 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x90d9..0x910a  (49 bytes)
DATA_BOLAS_05:
	defb 000h,003h,004h,008h,000h,006h,00ch,003h	; 90d9  ........
	defb 001h,003h,008h,008h,000h,010h,002h,003h	; 90e1  ........
	defb 000h,003h,00ch,008h,000h,01ah,00ch,003h	; 90e9  ........
	defb 001h,003h,000h,008h,000h,010h,016h,003h	; 90f1  ........
	defb 002h,001h,00ch,008h,000h,00dh,00ch,003h	; 90f9  ........
	defb 002h,001h,000h,008h,000h,00fh,00eh,003h	; 9101  ........
	defb 0ffh	; 9109

; ----------------------------------------------------------------------
; DATOS BOLAS_06: Escenario 6: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x910a..0x915b  (81 bytes)
DATA_BOLAS_06:
	defb 000h,003h,004h,008h,000h,003h,003h,003h	; 910a  ........
	defb 000h,003h,004h,008h,000h,003h,005h,003h	; 9112  ........
	defb 000h,003h,004h,008h,000h,003h,007h,003h	; 911a  ........
	defb 001h,003h,00ch,008h,000h,01ch,003h,003h	; 9122  ........
	defb 001h,003h,00ch,008h,000h,01ch,005h,003h	; 912a  ........
	defb 001h,003h,00ch,008h,000h,01ch,007h,003h	; 9132  ........
	defb 002h,001h,008h,008h,000h,004h,00eh,003h	; 913a  ........
	defb 002h,001h,008h,008h,000h,004h,013h,003h	; 9142  ........
	defb 002h,001h,008h,008h,000h,01bh,00eh,003h	; 914a  ........
	defb 002h,001h,008h,008h,000h,01bh,013h,003h	; 9152  ........
	defb 0ffh	; 915a

; ----------------------------------------------------------------------
; DATOS BOLAS_07: Escenario 7: 7 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x915b..0x9194  (57 bytes)
DATA_BOLAS_07:
	defb 001h,002h,008h,008h,000h,007h,002h,003h	; 915b  ........
	defb 000h,002h,008h,008h,000h,00ah,002h,003h	; 9163  ........
	defb 001h,002h,008h,008h,000h,00dh,002h,003h	; 916b  ........
	defb 000h,002h,008h,008h,000h,010h,002h,003h	; 9173  ........
	defb 001h,002h,008h,008h,000h,013h,002h,003h	; 917b  ........
	defb 002h,002h,00ch,008h,000h,018h,00eh,003h	; 9183  ........
	defb 000h,002h,004h,008h,001h,004h,011h,003h	; 918b  ........
	defb 0ffh	; 9193

; ----------------------------------------------------------------------
; DATOS BOLAS_08: Escenario 8: 6 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9194..0x91c5  (49 bytes)
DATA_BOLAS_08:
	defb 000h,003h,000h,008h,000h,003h,014h,003h	; 9194  ........
	defb 001h,003h,000h,009h,000h,007h,00eh,004h	; 919c  ........
	defb 000h,003h,000h,009h,000h,018h,00eh,004h	; 91a4  ........
	defb 001h,003h,000h,008h,000h,01ch,014h,003h	; 91ac  ........
	defb 002h,001h,000h,008h,000h,005h,012h,003h	; 91b4  ........
	defb 002h,001h,000h,008h,000h,01ah,012h,003h	; 91bc  ........
	defb 0ffh	; 91c4

; ----------------------------------------------------------------------
; DATOS BOLAS_09: Escenario 9: 3 bolas de 8 bytes (tipo, estado, rumbo, medida
;   de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x91c5..0x91de  (25 bytes)
DATA_BOLAS_09:
	defb 000h,002h,008h,008h,001h,00fh,00bh,003h	; 91c5  ........
	defb 001h,002h,000h,008h,002h,00dh,00ch,003h	; 91cd  ........
	defb 002h,002h,00ch,008h,000h,018h,014h,003h	; 91d5  ........
	defb 0ffh	; 91dd

; ----------------------------------------------------------------------
; DATOS BOLAS_10: Escenario 10: 6 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x91de..0x920f  (49 bytes)
DATA_BOLAS_10:
	defb 002h,002h,004h,008h,001h,004h,000h,003h	; 91de  ........
	defb 001h,002h,004h,008h,001h,004h,002h,003h	; 91e6  ........
	defb 000h,002h,000h,008h,000h,004h,018h,003h	; 91ee  ........
	defb 002h,002h,00ch,008h,001h,01ch,000h,003h	; 91f6  ........
	defb 000h,002h,00ch,008h,001h,01ch,002h,003h	; 91fe  ........
	defb 001h,002h,000h,008h,000h,01ch,018h,003h	; 9206  ........
	defb 0ffh	; 920e

; ----------------------------------------------------------------------
; DATOS BOLAS_11: Escenario 11: 9 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x920f..0x9258  (73 bytes)
DATA_BOLAS_11:
	defb 000h,002h,004h,008h,001h,007h,002h,003h	; 920f  ........
	defb 001h,002h,004h,008h,001h,00ch,002h,003h	; 9217  ........
	defb 001h,002h,008h,008h,000h,004h,003h,003h	; 921f  ........
	defb 001h,002h,004h,008h,002h,005h,00ah,003h	; 9227  ........
	defb 000h,002h,004h,008h,002h,005h,013h,003h	; 922f  ........
	defb 001h,002h,00ch,008h,001h,01ah,018h,003h	; 9237  ........
	defb 000h,002h,00ch,008h,001h,01ah,016h,003h	; 923f  ........
	defb 000h,002h,000h,008h,001h,01dh,017h,003h	; 9247  ........
	defb 002h,002h,00ah,008h,001h,018h,012h,003h	; 924f  ........
	defb 0ffh	; 9257

; ----------------------------------------------------------------------
; DATOS BOLAS_12: Escenario 12: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9258..0x92a9  (81 bytes)
DATA_BOLAS_12:
	defb 000h,003h,008h,008h,001h,002h,003h,003h	; 9258  ........
	defb 000h,003h,008h,008h,001h,002h,009h,003h	; 9260  ........
	defb 000h,003h,008h,008h,001h,002h,00dh,003h	; 9268  ........
	defb 000h,003h,000h,008h,001h,002h,015h,003h	; 9270  ........
	defb 001h,003h,008h,008h,001h,01dh,005h,003h	; 9278  ........
	defb 001h,003h,000h,008h,001h,01dh,00dh,003h	; 9280  ........
	defb 001h,003h,000h,008h,001h,01dh,011h,003h	; 9288  ........
	defb 001h,003h,000h,008h,001h,01dh,017h,003h	; 9290  ........
	defb 002h,001h,00ch,008h,000h,018h,004h,004h	; 9298  ........
	defb 002h,001h,00ch,008h,000h,007h,016h,004h	; 92a0  ........
	defb 0ffh	; 92a8

; ----------------------------------------------------------------------
; DATOS BOLAS_13: Escenario 13: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x92a9..0x92fa  (81 bytes)
DATA_BOLAS_13:
	defb 000h,002h,008h,008h,002h,007h,008h,003h	; 92a9  ........
	defb 001h,002h,008h,008h,002h,009h,008h,003h	; 92b1  ........
	defb 000h,002h,000h,008h,002h,00bh,009h,003h	; 92b9  ........
	defb 000h,002h,00ch,008h,001h,014h,002h,003h	; 92c1  ........
	defb 001h,002h,000h,008h,000h,019h,007h,004h	; 92c9  ........
	defb 001h,002h,004h,008h,001h,011h,00bh,003h	; 92d1  ........
	defb 002h,002h,008h,008h,000h,012h,011h,004h	; 92d9  ........
	defb 002h,002h,008h,008h,000h,014h,011h,004h	; 92e1  ........
	defb 000h,002h,008h,008h,000h,019h,010h,004h	; 92e9  ........
	defb 001h,002h,008h,008h,000h,01bh,010h,004h	; 92f1  ........
	defb 0ffh	; 92f9

; ----------------------------------------------------------------------
; DATOS BOLAS_14: Escenario 14: 7 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x92fa..0x9333  (57 bytes)
DATA_BOLAS_14:
	defb 003h,002h,008h,008h,000h,002h,002h,001h	; 92fa  ........
	defb 002h,002h,000h,008h,000h,012h,002h,003h	; 9302  ........
	defb 001h,002h,000h,008h,001h,01dh,008h,003h	; 930a  ........
	defb 000h,002h,008h,008h,001h,01dh,00ch,003h	; 9312  ........
	defb 001h,002h,00ch,008h,000h,016h,00ch,003h	; 931a  ........
	defb 000h,002h,00ch,008h,000h,016h,010h,003h	; 9322  ........
	defb 002h,002h,000h,008h,000h,00bh,012h,003h	; 932a  ........
	defb 0ffh	; 9332

; ----------------------------------------------------------------------
; DATOS BOLAS_15: Escenario 15: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9333..0x9384  (81 bytes)
DATA_BOLAS_15:
	defb 001h,003h,000h,008h,000h,002h,00ch,004h	; 9333  ........
	defb 000h,003h,000h,008h,000h,004h,00eh,004h	; 933b  ........
	defb 001h,003h,000h,008h,000h,006h,010h,004h	; 9343  ........
	defb 000h,003h,000h,008h,000h,008h,012h,004h	; 934b  ........
	defb 001h,003h,000h,008h,000h,00ah,014h,004h	; 9353  ........
	defb 000h,003h,000h,008h,000h,00ch,016h,004h	; 935b  ........
	defb 002h,001h,000h,008h,000h,00eh,016h,004h	; 9363  ........
	defb 002h,001h,000h,008h,000h,010h,016h,004h	; 936b  ........
	defb 002h,001h,008h,008h,000h,010h,00eh,004h	; 9373  ........
	defb 002h,001h,00ch,008h,000h,016h,00eh,004h	; 937b  ........
	defb 0ffh	; 9383

; ----------------------------------------------------------------------
; DATOS BOLAS_16: Escenario 16: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9384..0x93d5  (81 bytes)
DATA_BOLAS_16:
	defb 002h,002h,004h,008h,000h,007h,004h,003h	; 9384  ........
	defb 002h,002h,004h,008h,000h,007h,014h,003h	; 938c  ........
	defb 001h,002h,00ch,008h,000h,016h,002h,003h	; 9394  ........
	defb 000h,002h,00ch,008h,000h,016h,016h,003h	; 939c  ........
	defb 002h,002h,000h,008h,000h,019h,004h,005h	; 93a4  ........
	defb 000h,002h,008h,008h,000h,019h,008h,004h	; 93ac  ........
	defb 001h,002h,000h,008h,000h,019h,010h,004h	; 93b4  ........
	defb 002h,002h,008h,008h,000h,019h,014h,005h	; 93bc  ........
	defb 001h,002h,000h,008h,000h,01bh,005h,003h	; 93c4  ........
	defb 000h,002h,008h,008h,000h,01bh,013h,003h	; 93cc  ........
	defb 0ffh	; 93d4

; ----------------------------------------------------------------------
; DATOS BOLAS_17: Escenario 17: 7 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x93d5..0x940e  (57 bytes)
DATA_BOLAS_17:
	defb 000h,003h,000h,008h,001h,00ah,00ch,003h	; 93d5  ........
	defb 001h,003h,00ch,008h,000h,00dh,008h,005h	; 93dd  ........
	defb 000h,003h,008h,008h,002h,008h,003h,002h	; 93e5  ........
	defb 001h,003h,004h,008h,000h,003h,00ah,005h	; 93ed  ........
	defb 001h,003h,000h,008h,001h,011h,015h,003h	; 93f5  ........
	defb 000h,003h,000h,008h,001h,013h,015h,003h	; 93fd  ........
	defb 002h,001h,004h,008h,001h,011h,00ch,002h	; 9405  ........
	defb 0ffh	; 940d

; ----------------------------------------------------------------------
; DATOS BOLAS_18: Escenario 18: 9 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x940e..0x9457  (73 bytes)
DATA_BOLAS_18:
	defb 001h,003h,00ch,009h,000h,01ch,007h,003h	; 940e  ........
	defb 000h,003h,00ch,008h,000h,01ch,009h,003h	; 9416  ........
	defb 001h,003h,004h,009h,001h,003h,016h,003h	; 941e  ........
	defb 000h,003h,000h,008h,001h,010h,017h,003h	; 9426  ........
	defb 001h,003h,00ch,008h,002h,01ch,00bh,003h	; 942e  ........
	defb 000h,003h,00ch,009h,002h,01ch,00dh,003h	; 9436  ........
	defb 002h,001h,00ch,008h,000h,005h,007h,003h	; 943e  ........
	defb 002h,001h,000h,008h,001h,00eh,004h,003h	; 9446  ........
	defb 002h,001h,00ch,008h,002h,005h,00dh,003h	; 944e  ........
	defb 0ffh	; 9456

; ----------------------------------------------------------------------
; DATOS BOLAS_19: Escenario 19: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9457..0x94a8  (81 bytes)
DATA_BOLAS_19:
	defb 001h,001h,004h,008h,000h,003h,000h,004h	; 9457  ........
	defb 000h,001h,004h,008h,000h,003h,004h,003h	; 945f  ........
	defb 000h,001h,004h,008h,000h,003h,00ah,003h	; 9467  ........
	defb 001h,001h,004h,008h,000h,003h,00eh,004h	; 946f  ........
	defb 000h,001h,00ch,008h,000h,01ch,004h,003h	; 9477  ........
	defb 001h,001h,00ch,008h,000h,01ch,006h,004h	; 947f  ........
	defb 001h,001h,00ch,008h,000h,01ch,012h,003h	; 9487  ........
	defb 000h,001h,00ch,008h,000h,01ch,018h,004h	; 948f  ........
	defb 002h,001h,00ch,008h,000h,01bh,00ah,002h	; 9497  ........
	defb 002h,001h,00ch,008h,000h,01bh,00ch,001h	; 949f  ........
	defb 0ffh	; 94a7

; ----------------------------------------------------------------------
; DATOS BOLAS_20: Escenario 20: 3 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x94a8..0x94c1  (25 bytes)
DATA_BOLAS_20:
	defb 003h,002h,000h,008h,000h,007h,015h,003h	; 94a8  ........
	defb 000h,003h,000h,007h,000h,002h,00fh,004h	; 94b0  ........
	defb 001h,003h,00ch,008h,000h,01ch,000h,006h	; 94b8  ........
	defb 0ffh	; 94c0

; ----------------------------------------------------------------------
; DATOS BOLAS_21: Escenario 21: 8 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x94c1..0x9502  (65 bytes)
DATA_BOLAS_21:
	defb 001h,003h,000h,008h,000h,002h,00eh,003h	; 94c1  ........
	defb 001h,003h,000h,009h,000h,01bh,015h,004h	; 94c9  ........
	defb 000h,003h,008h,009h,000h,005h,002h,003h	; 94d1  ........
	defb 000h,003h,008h,009h,000h,00ah,002h,003h	; 94d9  ........
	defb 000h,003h,008h,009h,000h,00fh,002h,004h	; 94e1  ........
	defb 000h,003h,008h,009h,000h,014h,002h,005h	; 94e9  ........
	defb 000h,003h,008h,009h,000h,019h,002h,006h	; 94f1  ........
	defb 003h,002h,000h,008h,000h,01bh,00ah,003h	; 94f9  ........
	defb 0ffh	; 9501

; ----------------------------------------------------------------------
; DATOS BOLAS_22: Escenario 22: 4 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9502..0x9523  (33 bytes)
DATA_BOLAS_22:
	defb 001h,003h,00ch,008h,000h,011h,010h,002h	; 9502  ........
	defb 000h,003h,000h,008h,000h,01ah,015h,001h	; 950a  ........
	defb 001h,003h,000h,008h,000h,01bh,015h,003h	; 9512  ........
	defb 000h,003h,000h,008h,000h,01ch,015h,005h	; 951a  ........
	defb 0ffh	; 9522

; ----------------------------------------------------------------------
; DATOS BOLAS_23: Escenario 23: 6 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9523..0x9554  (49 bytes)
DATA_BOLAS_23:
	defb 000h,003h,00ch,008h,000h,00ah,007h,004h	; 9523  ........
	defb 001h,003h,004h,008h,000h,00eh,007h,004h	; 952b  ........
	defb 001h,003h,00ch,008h,000h,00ah,014h,004h	; 9533  ........
	defb 000h,003h,004h,008h,000h,00eh,014h,004h	; 953b  ........
	defb 000h,003h,00ch,008h,000h,01ch,00fh,002h	; 9543  ........
	defb 001h,003h,00ch,008h,000h,01ch,017h,002h	; 954b  ........
	defb 0ffh	; 9553

; ----------------------------------------------------------------------
; DATOS BOLAS_24: Escenario 24: 10 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9554..0x95a5  (81 bytes)
DATA_BOLAS_24:
	defb 001h,003h,000h,008h,000h,00dh,015h,003h	; 9554  ........
	defb 001h,003h,000h,008h,000h,00fh,015h,003h	; 955c  ........
	defb 001h,003h,000h,008h,000h,011h,015h,003h	; 9564  ........
	defb 001h,003h,000h,008h,000h,013h,015h,003h	; 956c  ........
	defb 000h,003h,000h,008h,000h,017h,015h,003h	; 9574  ........
	defb 000h,003h,000h,008h,000h,019h,015h,003h	; 957c  ........
	defb 000h,003h,000h,008h,000h,01bh,015h,003h	; 9584  ........
	defb 000h,003h,000h,008h,000h,01dh,015h,003h	; 958c  ........
	defb 002h,001h,008h,008h,000h,007h,00eh,003h	; 9594  ........
	defb 002h,001h,008h,008h,000h,005h,00bh,003h	; 959c  ........
	defb 0ffh	; 95a4

; ----------------------------------------------------------------------
; DATOS BOLAS_25: Escenario 25: 8 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x95a5..0x95e6  (65 bytes)
DATA_BOLAS_25:
	defb 001h,003h,004h,008h,000h,003h,00fh,002h	; 95a5  ........
	defb 001h,003h,00ch,008h,000h,01ch,009h,004h	; 95ad  ........
	defb 000h,003h,004h,008h,000h,003h,009h,004h	; 95b5  ........
	defb 000h,003h,00ch,008h,000h,01ch,00fh,003h	; 95bd  ........
	defb 001h,003h,008h,008h,001h,007h,001h,008h	; 95c5  ........
	defb 001h,003h,008h,008h,001h,018h,001h,002h	; 95cd  ........
	defb 000h,003h,000h,008h,001h,005h,017h,003h	; 95d5  ........
	defb 000h,003h,000h,008h,001h,01ah,017h,008h	; 95dd  ........
	defb 0ffh	; 95e5

; ----------------------------------------------------------------------
; DATOS BOLAS_26: Escenario 26: 6 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x95e6..0x9617  (49 bytes)
DATA_BOLAS_26:
	defb 000h,003h,004h,008h,000h,003h,007h,003h	; 95e6  ........
	defb 001h,003h,00ch,008h,000h,01ch,007h,003h	; 95ee  ........
	defb 001h,003h,00ch,008h,000h,00ch,015h,003h	; 95f6  ........
	defb 000h,003h,004h,008h,000h,013h,015h,003h	; 95fe  ........
	defb 002h,001h,00ch,008h,000h,00dh,00fh,003h	; 9606  ........
	defb 002h,001h,004h,008h,000h,012h,00fh,003h	; 960e  ........
	defb 0ffh	; 9616

; ----------------------------------------------------------------------
; DATOS BOLAS_27: Escenario 27: 4 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9617..0x9638  (33 bytes)
DATA_BOLAS_27:
	defb 001h,003h,00ch,008h,000h,01ch,003h,003h	; 9617  ........
	defb 000h,003h,000h,008h,000h,012h,017h,004h	; 961f  ........
	defb 003h,001h,008h,008h,000h,010h,013h,002h	; 9627  ........
	defb 003h,001h,004h,008h,000h,00fh,00eh,002h	; 962f  ........
	defb 0ffh	; 9637

; ----------------------------------------------------------------------
; DATOS BOLAS_28: Escenario 28: 7 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9638..0x9671  (57 bytes)
DATA_BOLAS_28:
	defb 001h,003h,004h,008h,001h,003h,003h,003h	; 9638  ........
	defb 001h,003h,004h,008h,001h,007h,003h,003h	; 9640  ........
	defb 001h,003h,004h,008h,001h,00bh,003h,003h	; 9648  ........
	defb 000h,003h,004h,008h,000h,004h,015h,004h	; 9650  ........
	defb 000h,003h,004h,008h,000h,014h,011h,003h	; 9658  ........
	defb 000h,003h,00ch,008h,000h,01ch,015h,003h	; 9660  ........
	defb 003h,003h,00ch,008h,000h,006h,009h,002h	; 9668  ........
	defb 0ffh	; 9670

; ----------------------------------------------------------------------
; DATOS BOLAS_29: Escenario 29: 6 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x9671..0x96a2  (49 bytes)
DATA_BOLAS_29:
	defb 001h,003h,004h,008h,002h,003h,002h,003h	; 9671  ........
	defb 000h,003h,004h,008h,002h,003h,008h,002h	; 9679  ........
	defb 001h,003h,00ch,008h,000h,00fh,013h,005h	; 9681  ........
	defb 000h,003h,00ch,008h,000h,017h,013h,005h	; 9689  ........
	defb 003h,003h,00ch,008h,000h,019h,00fh,003h	; 9691  ........
	defb 003h,003h,004h,008h,000h,018h,00dh,003h	; 9699  ........
	defb 0ffh	; 96a1

; ----------------------------------------------------------------------
; DATOS BOLAS_30: Escenario 30: 4 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x96a2..0x96c3  (33 bytes)
DATA_BOLAS_30:
	defb 001h,003h,004h,008h,000h,003h,000h,003h	; 96a2  ........
	defb 000h,003h,004h,008h,000h,003h,016h,001h	; 96aa  ........
	defb 002h,001h,00ch,008h,000h,00dh,014h,012h	; 96b2  ........
	defb 003h,001h,004h,008h,000h,01bh,008h,003h	; 96ba  ........
	defb 0ffh	; 96c2

; ----------------------------------------------------------------------
; DATOS BOLAS_31: Escenario 31: 3 bolas de 8 bytes (tipo, estado, rumbo,
;   medida de la primera casilla, altura, X, Y, velocidad) y 0xFF
;   0x96c3..0x96dc  (25 bytes)
DATA_BOLAS_31:
	defb 001h,001h,008h,008h,000h,002h,002h,003h	; 96c3  ........
	defb 000h,001h,008h,008h,000h,00eh,002h,003h	; 96cb  ........
	defb 002h,001h,008h,008h,000h,013h,002h,003h	; 96d3  ........
	defb 0ffh	; 96db

; ======================================================================
; CODIGO 0x96dc..0x99bd  (737 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MOVIMIENTO =====
; ----------------------------------------------------------------------
vacia_luces:		; Todas las listas de flechas y hoyos, vacias
	xor a			;96dc
	ld (0ccdeh),a		;96dd   ; 0xCCDE partida perdida
	ld a,0ffh		;96e0
	ld (0cc5fh),a		;96e2   ; 0xCC5F flechas que se encienden en esta vuelta
	ld (0cc8ch),a		;96e5   ; 0xCC8C flechas de la vuelta anterior
	ld (0ccbbh),a		;96e8   ; 0xCCBB hoyos que cambian en esta vuelta
	ld (0cd5ch),a		;96eb   ; 0xCD5C flechas de hace dos vueltas
	ld (0cd89h),a		;96ee   ; 0xCD89 flechas de hace tres
	ld (0cdb6h),a		;96f1   ; 0xCDB6 flechas de hace cuatro
	call parpadeo_vacio		;96f4   ; parpadeo_vacio: Vacia las doce listas
	ld hl,0ccbbh		;96f7   ; 0xCCBB hoyos que cambian en esta vuelta
	ld a,0ffh		;96fa   ; 0xFF: la lista esta vacia
	ld (hl),a			;96fc
	ld (0ccd9h),hl		;96fd   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld hl,0cc5fh		;9700   ; 0xCC5F flechas que se encienden en esta vuelta
	ld (0ccb9h),hl		;9703   ; 0xCCB9 donde se apunta la siguiente flecha
	ld (hl),a			;9706
	ret			;9707
hoyos_llegada:		; Apunta el hoyo de cada bola de color, como si acabara de llegar
	ld hl,0ccbbh		;9708   ; 0xCCBB hoyos que cambian en esta vuelta
	ld a,0ffh		;970b   ; 0xFF: la lista esta vacia
	ld (hl),a			;970d
	ld (0ccd9h),hl		;970e   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld ix,0ca53h		;9711   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_9715:
	ld a,(ix+000h)		;9715   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;9718
	ret z			;971a
	cp 002h		;971b   ; solo las de color
	jr nc,hoyos_siguiente		;971d   ; hoyos_siguiente: La siguiente
	ld a,(ix+003h)		;971f   ; +0x03 rumbo (0 a 15)
	push af			;9722   ; el rumbo, para devolverlo
	add a,008h		;9723   ; mirando al hoyo
	and 00fh		;9725   ; modulo 16
	ld (ix+003h),a		;9727   ; +0x03 rumbo (0 a 15)
	call orden_hoyo		;972a   ; orden_hoyo: La bola se queda en el hoyo y se enciende su luz
	pop af			;972d
	ld (ix+003h),a		;972e   ; +0x03 rumbo (0 a 15)
hoyos_siguiente:		; La siguiente
	ld de,0000fh		;9731   ; la bola siguiente: 15 bytes
	add ix,de		;9734
	jr L_9715		;9736
mueve_bolas:		; Una vuelta: las flechas encendidas pasan a la lista de la vuelta anterior y se mueven todas las bolas
	xor a			;9738
	ld (0ccdeh),a		;9739   ; 0xCCDE partida perdida
	ld hl,0cc5fh		;973c   ; 0xCC5F flechas que se encienden en esta vuelta
	ld (0ccb9h),hl		;973f   ; 0xCCB9 donde se apunta la siguiente flecha
	ld de,0cc8ch		;9742   ; 0xCC8C flechas de la vuelta anterior
	ld bc,0002ch		;9745
	ldir		;9748   ; 45 bytes: 14 flechas y el 0xFF
	ld a,0ffh		;974a
	ld (0cc5fh),a		;974c   ; 0xCC5F flechas que se encienden en esta vuelta
	ld hl,0ccbbh		;974f   ; 0xCCBB hoyos que cambian en esta vuelta
	ld a,0ffh		;9752   ; la lista de hoyos, vacia
	ld (hl),a			;9754
	ld (0ccd9h),hl		;9755   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld ix,0ca53h		;9758   ; 0xCA53 las fichas de las bolas, de 15 bytes
mueve_lista:		; Bola a bola, en el orden de la lista
	ld a,(ix+000h)		;975c   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;975f
	jr z,L_976D		;9761
	call mueve_bola		;9763   ; mueve_bola: Tantos pasos como su velocidad
	ld de,0000fh		;9766   ; la bola siguiente: 15 bytes
	add ix,de		;9769
	jr mueve_lista		;976b   ; mueve_lista: Bola a bola, en el orden de la lista
L_976D:
	ret			;976d
mueve_bola:		; Tantos pasos como su velocidad
	ld a,(ix+002h)		;976e   ; +0x02 velocidad: pasos por vuelta
	ld (ix+006h),a		;9771   ; +0x06 pasos que quedan
	xor a			;9774
	ld a,(ix+001h)		;9775   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 002h		;9778   ; en un hoyo: quieta
	ret nz			;977a
	ld a,(ix+004h)		;977b   ; +0x04 paso dentro de la casilla
	cp (ix+00bh)		;977e   ; ha llegado al borde de la casilla
	call z,mueve_casilla		;9781   ; mueve_casilla: Pasa a la casilla siguiente y mira que hay en el borde
mueve_paso:		; Un paso
	call avanza		;9784   ; un punto
	ld a,(ix+001h)		;9787   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 004h		;978a   ; ya no esta recien soltada: puede volver a caer en el hoyo
	jr z,L_9792		;978c
	xor a			;978e
	ld (ix+001h),a		;978f   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
L_9792:
	call choques		;9792   ; choca con alguna?
	call casilla		;9795   ; y lo que haga la casilla
	ld a,(ix+001h)		;9798   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 002h		;979b   ; ha caido en un hoyo
	ret nz			;979d
	ld a,(ix+004h)		;979e   ; +0x04 paso dentro de la casilla
	cp (ix+00bh)		;97a1   ; el borde
	call z,mueve_casilla		;97a4   ; mueve_casilla: Pasa a la casilla siguiente y mira que hay en el borde
	ld a,(ix+006h)		;97a7   ; +0x06 pasos que quedan
	dec a			;97aa   ; un paso menos
	ld (ix+006h),a		;97ab   ; +0x06 pasos que quedan
	or a			;97ae
	jp nz,mueve_paso		;97af   ; mueve_paso: Un paso
	ret			;97b2
mueve_casilla:		; Pasa a la casilla siguiente y mira que hay en el borde
	call pasa_casilla		;97b3   ; pasa_casilla: A la casilla vecina, segun el rumbo
	call casilla		;97b6   ; casilla: Lo que la casilla le hace a la bola en el paso en que esta
	ret			;97b9
casilla:		; Lo que la casilla le hace a la bola en el paso en que esta
	ld a,(ix+007h)		;97ba   ; +0x07 casilla: X
	ld l,(ix+008h)		;97bd   ; +0x08 casilla: Y
	ld h,000h		;97c0
	add hl,hl			;97c2   ; Y por 32
	add hl,hl			;97c3   ; x4
	add hl,hl			;97c4   ; x8
	add hl,hl			;97c5   ; x16
	add hl,hl			;97c6   ; x32
	add a,l			;97c7   ; HL + A
	ld l,a			;97c8
	jr nc,L_97CC		;97c9   ; sin pasar de pagina
	inc h			;97cb
L_97CC:
	ld de,0c126h		;97cc   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	add hl,de			;97cf
	ld a,(hl)			;97d0
	ld (ix+005h),a		;97d1   ; +0x05 casilla que pisa
	ld b,a			;97d4
	cp 005h		;97d5   ; 1 a 4: via recta
	ret c			;97d7
	cp 010h		;97d8   ; 5 a 0x0F: curva
	jp c,L_97E5		;97da
	cp 020h		;97dd   ; 0x10 a 0x1F: topes, hoyos y curvas que doblan en otro paso
	jr c,L_97EB		;97df
	cp 060h		;97e1   ; 0x20 a 0x5F: agujas
	jr nc,L_97EB		;97e3
L_97E5:
	ld a,(ix+004h)		;97e5   ; +0x04 paso dentro de la casilla
	cp 004h		;97e8   ; las curvas y las agujas, solo en el centro
	ret nz			;97ea
L_97EB:
	cp 0b2h		;97eb   ; 0xB2 en adelante: un cruce, se pasa de largo
	ret nc			;97ed
	ld h,000h		;97ee
	ld l,b			;97f0
	add hl,hl			;97f1   ; palabras
	ld de,099bdh		;97f2   ; 0x99BD tabla REGLAS
	add hl,de			;97f5
	ld a,(hl)			;97f6
	inc hl			;97f7
	ld h,(hl)			;97f8
	ld l,a			;97f9
	ld b,(ix+003h)		;97fa   ; +0x03 rumbo (0 a 15)
casilla_regla:		; Fichas de tres bytes: paso, rumbo que trae u orden, rumbo nuevo
	ld a,(hl)			;97fd
	cp 0ffh		;97fe
	ret z			;9800
	sub (ix+004h)		;9801   ; este paso?
	jr nz,L_981A		;9804
	inc hl			;9806
	ld b,(hl)			;9807
	ld a,b			;9808
	and 0f0h		;9809   ; nible alto: es una orden
	jr nz,casilla_orden		;980b   ; casilla_orden: Las cinco ordenes
	ld a,b			;980d
	sub (ix+003h)		;980e   ; viene por ahi?
	jr nz,L_981B		;9811
	inc hl			;9813
	ld a,(hl)			;9814   ; el rumbo nuevo
	ld (ix+003h),a		;9815   ; +0x03 rumbo (0 a 15)
	inc hl			;9818
	ret			;9819
L_981A:
	inc hl			;981a
L_981B:
	inc hl			;981b
	inc hl			;981c
	jr casilla_regla		;981d   ; casilla_regla: Fichas de tres bytes
casilla_orden:		; Las cinco ordenes
	cp 010h		;981f   ; 1: tope
	jr z,orden_tope		;9821   ; orden_tope: Media vuelta, y se enciende
	cp 020h		;9823   ; 2: hoyo
	jr z,orden_hoyo		;9825   ; orden_hoyo: La bola se queda en el hoyo y se enciende su luz
	cp 030h		;9827   ; 3: flecha
	jp z,orden_flecha		;9829   ; orden_flecha: A favor, un paso mas por vuelta
	cp 040h		;982c   ; 4: cuesta, en el centro
	jp z,orden_cuesta		;982e   ; orden_cuesta: Hacia abajo baja una altura y corre mas
	cp 050h		;9831   ; 5: cuesta que es a la vez aguja o curva
	jp z,orden_cuesta_2		;9833   ; orden_cuesta_2: La cuesta de una curva o un cambio
orden_tope:		; Media vuelta, y se enciende
	ld a,(ix+003h)		;9836   ; +0x03 rumbo (0 a 15)
	add a,008h		;9839   ; media vuelta
	and 00fh		;983b   ; modulo 16
	ld (ix+003h),a		;983d   ; +0x03 rumbo (0 a 15)
	ld a,(ix+00bh)		;9840   ; +0x0B pasos que mide la casilla
	sub (ix+004h)		;9843   ; lo que le quedaba de casilla es lo que lleva andado
	ld (ix+004h),a		;9846   ; +0x04 paso dentro de la casilla
	ld a,008h		;9849   ; luz 8: la del tope
	ld b,(ix+007h)		;984b   ; +0x07 casilla: X
	ld c,(ix+008h)		;984e   ; +0x08 casilla: Y
	call apunta_luz		;9851   ; apunta_luz: Luz A en la casilla B, C
	ret			;9854
orden_hoyo:		; La bola se queda en el hoyo y se enciende su luz
	ld h,(ix+007h)		;9855   ; +0x07 casilla: X
	ld l,(ix+008h)		;9858   ; +0x08 casilla: Y
	ld a,(ix+003h)		;985b   ; +0x03 rumbo (0 a 15)
	or a			;985e   ; el hoyo esta en la casilla a la que iba
	jr z,L_986F		;985f
	cp 008h		;9861
	jr z,L_9872		;9863
	cp 004h		;9865
	jr z,L_986C		;9867
	dec h			;9869
	jr L_9873		;986a
L_986C:
	inc h			;986c
	jr L_9873		;986d
L_986F:
	dec l			;986f
	jr L_9873		;9870
L_9872:
	inc l			;9872
L_9873:
	push hl			;9873
	ld a,h			;9874
	ld h,000h		;9875
	add hl,hl			;9877   ; x2
	add hl,hl			;9878   ; x4
	add hl,hl			;9879   ; x8
	add hl,hl			;987a   ; x16
	add hl,hl			;987b   ; x32
	add a,l			;987c   ; HL + A
	ld l,a			;987d
	jr nc,L_9881		;987e   ; sin pasar de pagina
	inc h			;9880
L_9881:
	ld de,0c126h		;9881   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	add hl,de			;9884
	ld a,(hl)			;9885
	and 001h		;9886   ; par o impar
	xor 001h		;9888   ; 0 naranja, 1 azul
	add a,002h		;988a   ; bit 1: en un hoyo
	ld (ix+001h),a		;988c   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 001h		;988f
	pop de			;9891
	ld hl,(0ccd9h)		;9892   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld (hl),a			;9895
	inc hl			;9896
	ld a,d			;9897
	add a,a			;9898   ; x2
	add a,a			;9899   ; x4
	add a,a			;989a   ; x8
	ld (hl),a			;989b
	inc hl			;989c
	ld a,e			;989d
	add a,a			;989e   ; x2
	add a,a			;989f   ; x4
	add a,a			;98a0   ; x8
	ld (hl),a			;98a1   ; la lista se cierra con 0xFF
	inc hl			;98a2
	ld a,0ffh		;98a3   ; 0xFF: la lista esta vacia
	ld (hl),a			;98a5
	ld (0ccd9h),hl		;98a6   ; 0xCCD9 donde se apunta el siguiente hoyo
	ld a,(ix+003h)		;98a9   ; y al soltarla saldra por donde vino
	add a,008h		;98ac   ; media vuelta
	and 00fh		;98ae   ; modulo 16
	ld (ix+003h),a		;98b0   ; +0x03 rumbo (0 a 15)
	ret			;98b3
orden_flecha:		; A favor, un paso mas por vuelta (hasta 16); en contra, uno menos, y si se queda en 0, media vuelta
	inc hl			;98b4
	ld a,(hl)			;98b5
	ld d,a			;98b6
	sub (ix+003h)		;98b7   ; va hacia donde dice la flecha?
	jr z,L_98D9		;98ba
	ld a,(ix+002h)		;98bc   ; +0x02 velocidad: pasos por vuelta
	dec a			;98bf   ; en contra
	jr nz,flecha_luz		;98c0   ; flecha_luz: Las flechas de los lados, que se encienden
	ld a,(ix+003h)		;98c2   ; se ha parado: vuelve por donde venia
	add a,008h		;98c5   ; media vuelta
	and 00fh		;98c7   ; modulo 16
	ld (ix+003h),a		;98c9   ; +0x03 rumbo (0 a 15)
	ld a,(ix+00bh)		;98cc   ; +0x0B pasos que mide la casilla
	sub (ix+004h)		;98cf   ; desde el mismo punto
	ld (ix+004h),a		;98d2   ; +0x04 paso dentro de la casilla
	ld a,001h		;98d5   ; con velocidad 1
	jr flecha_luz		;98d7   ; flecha_luz: Las flechas de los lados, que se encienden
L_98D9:
	ld a,(ix+002h)		;98d9   ; +0x02 velocidad: pasos por vuelta
	inc a			;98dc   ; a favor
	cp 010h		;98dd   ; como mucho, 16
	jr c,flecha_luz		;98df   ; flecha_luz: Las flechas de los lados, que se encienden
	ld a,010h		;98e1
flecha_luz:		; Las flechas de los lados, que se encienden
	ld (ix+002h),a		;98e3   ; +0x02 velocidad: pasos por vuelta
	ld a,d			;98e6
	and 00fh		;98e7   ; hacia donde apunta
	cp 000h		;98e9
	jr z,flecha_arriba		;98eb   ; flecha_arriba: Arriba
	cp 008h		;98ed
	jr z,L_9911		;98ef
	cp 004h		;98f1
	jr z,L_98F8		;98f3
	xor a			;98f5   ; izquierda: luces 0 y 1
	jr L_98FA		;98f6
L_98F8:
	ld a,002h		;98f8   ; derecha: luces 2 y 3
L_98FA:
	ld b,(ix+007h)		;98fa   ; +0x07 casilla: X
	ld c,(ix+008h)		;98fd   ; +0x08 casilla: Y
	dec c			;9900   ; la de encima
	push af			;9901
	call apunta_luz		;9902   ; apunta_luz: Luz A en la casilla B, C
	pop af			;9905
	inc c			;9906   ; y la de debajo
	inc c			;9907
	inc a			;9908
	call apunta_luz		;9909   ; apunta_luz: Luz A en la casilla B, C
	ret			;990c
flecha_arriba:		; Arriba: luces 4 y 5
	ld a,004h		;990d
	jr L_9913		;990f
L_9911:
	ld a,006h		;9911
L_9913:
	ld b,(ix+007h)		;9913   ; +0x07 casilla: X
	ld c,(ix+008h)		;9916   ; +0x08 casilla: Y
	dec b			;9919   ; la de la izquierda
	push af			;991a
	call apunta_luz		;991b   ; apunta_luz: Luz A en la casilla B, C
	pop af			;991e
	inc b			;991f   ; y la de la derecha
	inc b			;9920
	inc a			;9921
	call apunta_luz		;9922   ; apunta_luz: Luz A en la casilla B, C
	ret			;9925
apunta_luz:		; Luz A en la casilla B, C
	ld hl,(0ccb9h)		;9926   ; 0xCCB9 donde se apunta la siguiente flecha
	ld (hl),a			;9929
	inc hl			;992a
	ld a,b			;992b
	add a,a			;992c   ; X por 8
	add a,a			;992d   ; x4
	add a,a			;992e   ; x8
	ld (hl),a			;992f
	inc hl			;9930
	ld a,c			;9931
	add a,a			;9932   ; Y por 8
	add a,a			;9933   ; x4
	add a,a			;9934   ; x8
	ld (hl),a			;9935
	inc hl			;9936
	ld a,0ffh		;9937   ; la lista se cierra con 0xFF
	ld (hl),a			;9939
	ld (0ccb9h),hl		;993a   ; 0xCCB9 donde se apunta la siguiente flecha
	ret			;993d
orden_cuesta:		; Hacia abajo baja una altura y corre mas; hacia arriba sube una altura y corre menos
	inc hl			;993e
	ld d,(hl)			;993f
	ld a,d			;9940
	sub (ix+003h)		;9941   ; baja?
	jr nz,L_9957		;9944
	dec (ix+00ch)		;9946   ; una altura menos
	ld a,(ix+002h)		;9949   ; +0x02 velocidad: pasos por vuelta
	inc a			;994c
	cp 010h		;994d   ; como mucho, 16
	jr c,L_9953		;994f
	ld a,010h		;9951
L_9953:
	ld (ix+002h),a		;9953   ; +0x02 velocidad: pasos por vuelta
	ret			;9956
L_9957:
	inc (ix+00ch)		;9957   ; sube: una altura mas
	ld a,(ix+002h)		;995a   ; +0x02 velocidad: pasos por vuelta
	dec a			;995d   ; y mas despacio
	jr nz,L_9973		;995e
	ld a,(ix+003h)		;9960   ; no llega arriba: vuelve
	add a,008h		;9963   ; media vuelta
	and 00fh		;9965   ; modulo 16
	ld (ix+003h),a		;9967   ; +0x03 rumbo (0 a 15)
	dec (ix+00ch)		;996a   ; y no ha subido
	ld a,001h		;996d
	ld (ix+002h),a		;996f   ; +0x02 velocidad: pasos por vuelta
	ret			;9972
L_9973:
	ld (ix+002h),a		;9973   ; +0x02 velocidad: pasos por vuelta
	ret			;9976
orden_cuesta_2:		; La cuesta de una curva o un cambio: solo si viene por ahi
	inc hl			;9977
	ld d,(hl)			;9978
	ld a,d			;9979
	sub (ix+003h)		;997a   ; +0x03 rumbo (0 a 15)
	ret nz			;997d
	ld a,b			;997e
	and 00fh		;997f   ; 0x50 sube, 0x51 baja
	jr nz,L_99AC		;9981
	inc (ix+00ch)		;9983   ; una altura mas
	ld a,(ix+002h)		;9986   ; +0x02 velocidad: pasos por vuelta
	dec a			;9989   ; mas despacio
	jr nz,L_99A8		;998a
	ld a,(ix+003h)		;998c   ; no llega arriba: vuelve
	add a,008h		;998f   ; media vuelta
	and 00fh		;9991   ; modulo 16
	ld (ix+003h),a		;9993   ; +0x03 rumbo (0 a 15)
	ld a,(ix+00bh)		;9996   ; +0x0B pasos que mide la casilla
	sub (ix+004h)		;9999   ; +0x04 paso dentro de la casilla
	ld (ix+004h),a		;999c   ; +0x04 paso dentro de la casilla
	dec (ix+00ch)		;999f   ; +0x0C altura
	ld a,001h		;99a2
	ld (ix+002h),a		;99a4   ; +0x02 velocidad: pasos por vuelta
	ret			;99a7
L_99A8:
	ld (ix+002h),a		;99a8   ; +0x02 velocidad: pasos por vuelta
	ret			;99ab
L_99AC:
	ld a,(ix+002h)		;99ac   ; baja: mas deprisa
	inc a			;99af
	cp 010h		;99b0   ; como mucho, 16
	jr c,L_99B6		;99b2
	ld a,010h		;99b4
L_99B6:
	ld (ix+002h),a		;99b6   ; +0x02 velocidad: pasos por vuelta
	dec (ix+00ch)		;99b9   ; una altura menos
	ret			;99bc

; ----------------------------------------------------------------------
; DATOS REGLAS: 178 punteros: lo que hace cada casilla de 0 a 0xB1. Las de
;   0x9C a 0xAF estan a cero: ningun escenario las lleva
;   0x99bd..0x9b21  (356 bytes)
DATA_REGLAS:
	defw 09b21h,09b21h,09b21h,09b21h,09b21h,09b22h,09b29h,09b30h	; 99bd
	defw 09b37h,09b3eh,09b45h,09b4ch,09b53h,09b5ah,09b5eh,09b62h	; 99cd
	defw 09b66h,09b6ah,09b6bh,09b6ch,09b70h,09b7dh,09b8ah,09b97h	; 99dd
	defw 09ba4h,09bb1h,09bbeh,09bcbh,09bd8h,09be5h,09bf2h,09bffh	; 99ed
	defw 09c0ch,09c10h,09c14h,09c18h,09c1ch,09c20h,09c24h,09c28h	; 99fd
	defw 09c2ch,09c30h,09c34h,09c38h,09c3ch,09c40h,09c44h,09c48h	; 9a0d
	defw 09c0ch,09c10h,09c14h,09c18h,09c1ch,09c20h,09c24h,09c28h	; 9a1d
	defw 09c2ch,09c30h,09c34h,09c38h,09c3ch,09c40h,09c44h,09c48h	; 9a2d
	defw 09c4ch,09c53h,09c5ah,09c61h,09c68h,09c6fh,09c76h,09c7dh	; 9a3d
	defw 09c84h,09c8bh,09c92h,09c99h,09ca0h,09ca7h,09caeh,09cb5h	; 9a4d
	defw 09c4ch,09c53h,09c5ah,09c61h,09c68h,09c6fh,09c76h,09c7dh	; 9a5d
	defw 09c84h,09c8bh,09c92h,09c99h,09ca0h,09ca7h,09caeh,09cb5h	; 9a6d
	defw 09cbch,09cc6h,09cd0h,09cdah,09ce4h,09ceeh,09cf8h,09d02h	; 9a7d
	defw 09c10h,09c18h,09c34h,09c30h,09c0ch,09c14h,09c38h,09c2ch	; 9a8d
	defw 09b21h,09b21h,09b21h,09b21h,09b21h,09b21h,09b21h,09b21h	; 9a9d
	defw 09d0ch,09d16h,09d20h,09d2ah,09d34h,09d3eh,09d48h,09d52h	; 9aad
	defw 09d5ch,09d60h,09d64h,09d68h,09d6ch,09d70h,09d70h,09d71h	; 9abd
	defw 09d84h,09d97h,09da4h,09db1h,09dcah,09dceh,09dd2h,09dd6h	; 9acd
	defw 09ddah,09de4h,09deeh,09df2h,09df6h,09dfah,09dfeh,09dfeh	; 9add
	defw 09dffh,09e0fh,09e1ch,09e29h,00000h,00000h,00000h,00000h	; 9aed
	defw 00000h,00000h,00000h,00000h,00000h,00000h,00000h,00000h	; 9afd
	defw 00000h,00000h,00000h,00000h,00000h,00000h,00000h,00000h	; 9b0d
	defw 09e39h,09e43h	; 9b1d

; ----------------------------------------------------------------------
; DATOS REGLAS_FICHAS: Fichas de tres bytes hasta un 0xFF: paso, rumbo que
;   trae y rumbo nuevo; o paso, orden (0x10 tope, 0x20 hoyo, 0x30 flecha, 0x40
;   cuesta, 0x50 y 0x51 cuesta en curva) y rumbo
;   0x9b21..0x9e4d  (812 bytes)
DATA_REGLAS_FICHAS:
	defb 0ffh,004h,004h,006h,004h,00eh,00ch,0ffh,004h,002h,004h,004h,00ch,00ah,0ffh,004h	; 9b21  ................
	defb 006h,008h,004h,000h,00eh,0ffh,004h,008h,00ah,004h,002h,000h,0ffh,004h,004h,002h	; 9b31  ................
	defb 004h,00ah,00ch,0ffh,004h,006h,004h,004h,00ch,00eh,0ffh,004h,008h,006h,004h,00eh	; 9b41  ................
	defb 000h,0ffh,004h,000h,002h,004h,00ah,008h,0ffh,004h,00ch,00ah,0ffh,004h,00ch,00eh	; 9b51  ................
	defb 0ffh,004h,004h,002h,0ffh,001h,010h,000h,0ffh,0ffh,0ffh,004h,020h,001h,0ffh,001h	; 9b61  ............ ...
	defb 004h,005h,007h,005h,006h,001h,00eh,00dh,007h,00dh,00ch,0ffh,001h,006h,007h,007h	; 9b71  ................
	defb 007h,008h,001h,000h,00fh,007h,00fh,00eh,0ffh,001h,004h,003h,007h,003h,002h,001h	; 9b81  ................
	defb 00ah,00bh,007h,00bh,00ch,0ffh,001h,002h,001h,007h,001h,000h,001h,008h,009h,007h	; 9b91  ................
	defb 009h,00ah,0ffh,001h,00ch,00dh,007h,00dh,00eh,001h,006h,005h,007h,005h,004h,0ffh	; 9ba1  ................
	defb 001h,008h,007h,007h,007h,006h,001h,00eh,00fh,007h,00fh,000h,0ffh,001h,002h,003h	; 9bb1  ................
	defb 007h,003h,004h,001h,00ch,00bh,007h,00bh,00ah,0ffh,001h,000h,001h,007h,001h,002h	; 9bc1  ................
	defb 002h,00ah,009h,007h,009h,008h,0ffh,000h,008h,00ah,000h,004h,002h,004h,00ah,00ch	; 9bd1  ................
	defb 004h,002h,000h,0ffh,000h,004h,006h,000h,000h,00eh,004h,006h,008h,004h,00eh,00ch	; 9be1  ................
	defb 0ffh,000h,000h,002h,000h,00ch,00ah,004h,002h,004h,004h,00ah,008h,0ffh,000h,008h	; 9bf1  ................
	defb 006h,000h,00ch,00eh,004h,006h,004h,004h,00eh,000h,0ffh,004h,00ah,008h,0ffh,004h	; 9c01  ................
	defb 00eh,000h,0ffh,004h,002h,000h,0ffh,004h,006h,008h,0ffh,004h,008h,00ah,0ffh,004h	; 9c11  ................
	defb 00ch,00ah,0ffh,004h,000h,002h,0ffh,004h,004h,002h,0ffh,004h,00ah,00ch,0ffh,004h	; 9c21  ................
	defb 00eh,00ch,0ffh,004h,002h,004h,0ffh,004h,006h,004h,0ffh,004h,008h,006h,0ffh,004h	; 9c31  ................
	defb 00ch,00eh,0ffh,004h,000h,00eh,0ffh,004h,004h,006h,0ffh,004h,000h,002h,004h,00ah	; 9c41  ................
	defb 008h,0ffh,004h,008h,006h,004h,00eh,000h,0ffh,004h,008h,00ah,004h,002h,000h,0ffh	; 9c51  ................
	defb 004h,000h,00eh,004h,006h,008h,0ffh,004h,008h,00ah,004h,002h,000h,0ffh,004h,002h	; 9c61  ................
	defb 004h,004h,00ch,00ah,0ffh,004h,00ah,008h,004h,000h,002h,0ffh,004h,004h,002h,004h	; 9c71  ................
	defb 00ah,00ch,0ffh,004h,00ah,00ch,004h,004h,002h,0ffh,004h,004h,006h,004h,00eh,00ch	; 9c81  ................
	defb 0ffh,004h,002h,004h,004h,00ch,00ah,0ffh,004h,006h,004h,004h,00ch,00eh,0ffh,004h	; 9c91  ................
	defb 008h,006h,004h,00eh,000h,0ffh,004h,00ch,00eh,004h,006h,004h,0ffh,004h,006h,008h	; 9ca1  ................
	defb 004h,000h,00eh,0ffh,004h,004h,006h,004h,00eh,00ch,0ffh,001h,00eh,00fh,007h,00fh	; 9cb1  ................
	defb 000h,007h,007h,006h,0ffh,001h,006h,007h,007h,007h,008h,007h,00fh,00eh,0ffh,001h	; 9cc1  ................
	defb 002h,003h,007h,003h,004h,007h,00bh,00ah,0ffh,001h,00eh,00dh,007h,00dh,00ch,007h	; 9cd1  ................
	defb 005h,006h,0ffh,001h,00ah,009h,007h,009h,008h,007h,001h,002h,0ffh,001h,002h,001h	; 9ce1  ................
	defb 007h,001h,000h,007h,009h,00ah,0ffh,001h,006h,005h,007h,005h,004h,007h,00dh,00eh	; 9cf1  ................
	defb 0ffh,001h,00ah,00bh,007h,00bh,00ch,007h,003h,002h,0ffh,000h,00ch,00eh,004h,006h	; 9d01  ................
	defb 004h,004h,00eh,000h,0ffh,000h,004h,006h,004h,006h,008h,004h,00eh,00ch,0ffh,000h	; 9d11  ................
	defb 000h,002h,004h,002h,004h,004h,00ah,008h,0ffh,000h,000h,00eh,004h,00eh,00ch,004h	; 9d21  ................
	defb 006h,008h,0ffh,000h,00ch,00ah,004h,00ah,008h,004h,002h,004h,0ffh,000h,004h,002h	; 9d31  ................
	defb 004h,002h,000h,004h,00ah,00ch,0ffh,000h,008h,006h,004h,006h,004h,004h,00eh,000h	; 9d41  ................
	defb 0ffh,000h,008h,00ah,004h,00ah,00ch,004h,002h,000h,0ffh,004h,020h,001h,0ffh,004h	; 9d51  ............ ...
	defb 030h,00ch,0ffh,004h,030h,004h,0ffh,004h,030h,008h,0ffh,004h,030h,000h,0ffh,0ffh	; 9d61  0...0...0...0...
	defb 000h,006h,005h,000h,00ch,00dh,001h,051h,005h,007h,050h,00dh,008h,005h,004h,008h	; 9d71  .......Q..P.....
	defb 00dh,00eh,0ffh,000h,004h,003h,000h,00ah,00bh,001h,051h,00bh,007h,050h,003h,008h	; 9d81  ..........Q..P..
	defb 003h,002h,008h,00bh,00ch,0ffh,000h,002h,003h,000h,00ch,00bh,008h,003h,004h,008h	; 9d91  ................
	defb 00bh,00ah,0ffh,000h,004h,005h,000h,00eh,00dh,008h,00dh,00ch,008h,005h,006h,0ffh	; 9da1  ................
	defb 000h,006h,005h,000h,00ch,00dh,005h,050h,00dh,007h,050h,00dh,001h,051h,005h,003h	; 9db1  .......P..P..Q..
	defb 051h,005h,008h,005h,004h,008h,00dh,00eh,0ffh,004h,040h,006h,0ffh,004h,040h,00ah	; 9dc1  Q.........@...@.
	defb 0ffh,004h,040h,002h,0ffh,004h,040h,00eh,0ffh,004h,000h,002h,004h,00ah,008h,004h	; 9dd1  ..@...@.........
	defb 006h,008h,0ffh,004h,008h,006h,004h,00eh,000h,004h,002h,000h,0ffh,004h,040h,00ch	; 9de1  ..............@.
	defb 0ffh,004h,040h,004h,0ffh,004h,040h,008h,0ffh,004h,040h,000h,0ffh,0ffh,000h,000h	; 9df1  ..@...@...@.....
	defb 001h,008h,001h,002h,000h,00ah,009h,008h,009h,008h,004h,040h,009h,0ffh,000h,002h	; 9e01  ...........@....
	defb 001h,008h,001h,000h,000h,008h,009h,008h,009h,00ah,0ffh,000h,008h,007h,008h,007h	; 9e11  ................
	defb 006h,000h,00eh,00fh,008h,00fh,000h,0ffh,000h,000h,00fh,008h,00fh,00eh,000h,006h	; 9e21  ................
	defb 007h,008h,007h,008h,004h,040h,007h,0ffh,004h,000h,00eh,004h,006h,008h,004h,00ah	; 9e31  .....@..........
	defb 008h,0ffh,004h,008h,00ah,004h,002h,000h,004h,00eh,000h,0ffh	; 9e41  ............

; ======================================================================
; CODIGO 0x9e4d..0x9f49  (252 bytes)
; ======================================================================


avanza:		; Un punto en su rumbo. 16 rumbos: los pares son rectas y diagonales; los impares alternan un punto recto y uno en diagonal
	ld d,(ix+009h)		;9e4d   ; +0x09 punto: X
	ld e,(ix+00ah)		;9e50   ; +0x0A punto: Y
	ld b,(ix+004h)		;9e53   ; el paso, par o impar
	ld a,(ix+003h)		;9e56   ; +0x03 rumbo (0 a 15)
	inc a			;9e59   ; cual de los 16
	dec a			;9e5a
	jp z,av_0		;9e5b   ; av_0: Arriba
	dec a			;9e5e
	jp z,av_1		;9e5f   ; av_1: Arriba, y a la derecha los pares
	dec a			;9e62
	jp z,av_2		;9e63   ; av_2: Arriba y a la derecha
	dec a			;9e66
	jp z,av_3		;9e67   ; av_3: A la derecha, y arriba los impares
	dec a			;9e6a
	jp z,av_4		;9e6b   ; av_4: A la derecha
	dec a			;9e6e
	jp z,av_5		;9e6f   ; av_5: A la derecha, y abajo los impares
	dec a			;9e72
	jp z,av_6		;9e73   ; av_6: Abajo y a la derecha
	dec a			;9e76
	jp z,av_7		;9e77   ; av_7: Abajo, y a la derecha los impares
	dec a			;9e7a
	jp z,av_8		;9e7b   ; av_8: Abajo
	dec a			;9e7e
	jp z,av_9		;9e7f   ; av_9: Abajo, y a la izquierda los impares
	dec a			;9e82
	jp z,av_10		;9e83   ; av_10: Abajo y a la izquierda
	dec a			;9e86
	jp z,av_11		;9e87   ; av_11: A la izquierda, y abajo los pares
	dec a			;9e8a
	jp z,av_12		;9e8b   ; av_12: A la izquierda
	dec a			;9e8e
	jp z,av_13		;9e8f   ; av_13: A la izquierda, y arriba los pares
	dec a			;9e92
	jp z,av_14		;9e93   ; av_14: Arriba y a la izquierda
	dec a			;9e96
	jp z,av_15		;9e97   ; av_15: Arriba, y a la izquierda los pares
av_0:		; Arriba
	dec e			;9e9a
	jr av_fin		;9e9b   ; av_fin: Guarda el punto
av_1:		; Arriba, y a la derecha los pares
	dec e			;9e9d
	ld a,b			;9e9e
	and 001h		;9e9f
	jp nz,av_fin		;9ea1   ; av_fin: Guarda el punto
	inc d			;9ea4
	jp av_fin		;9ea5   ; av_fin: Guarda el punto
av_2:		; Arriba y a la derecha
	dec e			;9ea8
	inc d			;9ea9
	jp av_fin		;9eaa   ; av_fin: Guarda el punto
av_3:		; A la derecha, y arriba los impares
	inc d			;9ead
	ld a,b			;9eae
	and 001h		;9eaf
	jp z,av_fin		;9eb1   ; av_fin: Guarda el punto
	dec e			;9eb4
	jp av_fin		;9eb5   ; av_fin: Guarda el punto
av_4:		; A la derecha
	inc d			;9eb8
	jp av_fin		;9eb9   ; av_fin: Guarda el punto
av_5:		; A la derecha, y abajo los impares
	inc d			;9ebc
	ld a,b			;9ebd
	and 001h		;9ebe
	jp z,av_fin		;9ec0   ; av_fin: Guarda el punto
	inc e			;9ec3
	jp av_fin		;9ec4   ; av_fin: Guarda el punto
av_6:		; Abajo y a la derecha
	inc d			;9ec7
	inc e			;9ec8
	jp av_fin		;9ec9   ; av_fin: Guarda el punto
av_7:		; Abajo, y a la derecha los impares
	inc e			;9ecc
	ld a,b			;9ecd
	and 001h		;9ece
	jp z,av_fin		;9ed0   ; av_fin: Guarda el punto
	inc d			;9ed3
	jp av_fin		;9ed4   ; av_fin: Guarda el punto
av_8:		; Abajo
	inc e			;9ed7
	jp av_fin		;9ed8   ; av_fin: Guarda el punto
av_9:		; Abajo, y a la izquierda los impares
	inc e			;9edb
	ld a,b			;9edc
	and 001h		;9edd
	jp z,av_fin		;9edf   ; av_fin: Guarda el punto
	dec d			;9ee2
	jp av_fin		;9ee3   ; av_fin: Guarda el punto
av_10:		; Abajo y a la izquierda
	inc e			;9ee6
	dec d			;9ee7
	jp av_fin		;9ee8   ; av_fin: Guarda el punto
av_11:		; A la izquierda, y abajo los pares
	dec d			;9eeb
	ld a,b			;9eec
	and 001h		;9eed
	jp nz,av_fin		;9eef   ; av_fin: Guarda el punto
	inc e			;9ef2
	jp av_fin		;9ef3   ; av_fin: Guarda el punto
av_12:		; A la izquierda
	dec d			;9ef6
	jp av_fin		;9ef7   ; av_fin: Guarda el punto
av_13:		; A la izquierda, y arriba los pares
	dec d			;9efa
	ld a,b			;9efb
	and 001h		;9efc
	jp nz,av_fin		;9efe   ; av_fin: Guarda el punto
	dec e			;9f01
	jp av_fin		;9f02   ; av_fin: Guarda el punto
av_14:		; Arriba y a la izquierda
	dec e			;9f05
	dec d			;9f06
	jp av_fin		;9f07   ; av_fin: Guarda el punto
av_15:		; Arriba, y a la izquierda los pares
	dec e			;9f0a
	ld a,b			;9f0b
	and 001h		;9f0c
	jp nz,av_fin		;9f0e   ; av_fin: Guarda el punto
	dec d			;9f11
	jp av_fin		;9f12   ; av_fin: Guarda el punto
av_fin:		; Guarda el punto; un paso mas
	ld (ix+009h),d		;9f15   ; +0x09 punto: X
	ld (ix+00ah),e		;9f18   ; +0x0A punto: Y
	ld a,(ix+004h)		;9f1b   ; +0x04 paso dentro de la casilla
	inc a			;9f1e
	ld (ix+004h),a		;9f1f   ; +0x04 paso dentro de la casilla
	ret			;9f22
nadie_choca:		; Un salto suelto. Ningun salto llega aqui
	jp choques		;9f23   ; choques: Mira la bola IX contra todas
nadie_paso:		; El final de `mueve_paso`, repetido. Ningun salto llega aqui
	ld a,(ix+006h)		;9f26   ; +0x06 pasos que quedan
	dec a			;9f29
	ld (ix+006h),a		;9f2a   ; +0x06 pasos que quedan
	or a			;9f2d
	jp nz,mueve_paso		;9f2e   ; mueve_paso: Un paso
	ret			;9f31
pasa_casilla:		; A la casilla vecina, segun el rumbo
	ld b,(ix+007h)		;9f32   ; +0x07 casilla: X
	ld c,(ix+008h)		;9f35   ; +0x08 casilla: Y
	ld a,(ix+003h)		;9f38   ; +0x03 rumbo (0 a 15)
	add a,a			;9f3b
	ld hl,09f49h		;9f3c   ; 0x9F49 tabla PASA
	add a,l			;9f3f   ; HL + A
	ld l,a			;9f40
	jr nc,L_9F44		;9f41   ; sin pasar de pagina
	inc h			;9f43
L_9F44:
	ld a,(hl)			;9f44
	inc hl			;9f45
	ld h,(hl)			;9f46
	ld l,a			;9f47
	jp (hl)			;9f48

; ----------------------------------------------------------------------
; DATOS PASA: Adonde va cada uno de los 16 rumbos
;   0x9f49..0x9f69  (32 bytes)
DATA_PASA:
	defw 09f69h,09f69h,09f6ch,09f70h,09f70h,09f70h,09f73h,09f77h	; 9f49
	defw 09f77h,09f77h,09f7ah,09f7eh,09f7eh,09f7eh,09f81h,09f69h	; 9f59

; ======================================================================
; CODIGO 0x9f69..0x9fd6  (109 bytes)
; ======================================================================


pasa_arriba:		; Rumbos 15, 0 y 1
	dec c			;9f69
	jr pasa_fin		;9f6a   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_ne:		; Rumbo 2
	dec c			;9f6c
	inc b			;9f6d
	jr pasa_fin		;9f6e   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_derecha:		; Rumbos 3, 4 y 5
	inc b			;9f70
	jr pasa_fin		;9f71   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_se:		; Rumbo 6
	inc b			;9f73
	inc c			;9f74
	jr pasa_fin		;9f75   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_abajo:		; Rumbos 7, 8 y 9
	inc c			;9f77
	jr pasa_fin		;9f78   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_so:		; Rumbo 10
	inc c			;9f7a
	dec b			;9f7b
	jr pasa_fin		;9f7c   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_izquierda:		; Rumbos 11, 12 y 13
	dec b			;9f7e
	jr pasa_fin		;9f7f   ; pasa_fin: Guarda la casilla y mira cuantos pasos mide
pasa_no:		; Rumbo 14
	dec b			;9f81
	dec c			;9f82
pasa_fin:		; Guarda la casilla y mira cuantos pasos mide
	ld (ix+007h),b		;9f83   ; +0x07 casilla: X
	ld (ix+008h),c		;9f86   ; +0x08 casilla: Y
	xor a			;9f89
	ld (ix+004h),a		;9f8a   ; paso 0
	ld a,(ix+007h)		;9f8d   ; +0x07 casilla: X
	ld l,(ix+008h)		;9f90   ; +0x08 casilla: Y
	ld h,000h		;9f93
	add hl,hl			;9f95   ; Y por 32
	add hl,hl			;9f96   ; x4
	add hl,hl			;9f97   ; x8
	add hl,hl			;9f98   ; x16
	add hl,hl			;9f99   ; x32
	add a,l			;9f9a   ; HL + A
	ld l,a			;9f9b
	jr nc,L_9F9F		;9f9c   ; sin pasar de pagina
	inc h			;9f9e
L_9F9F:
	ld de,0c126h		;9f9f   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	add hl,de			;9fa2
	ld a,(hl)			;9fa3
	cp 01ch		;9fa4   ; menos de 0x1C: ocho
	jr c,mide_8		;9fa6   ; mide_8: Ocho pasos
	cp 020h		;9fa8   ; 0x1C a 0x1F: cuatro, media casilla
	jr c,mide_4		;9faa   ; mide_4: Cuatro pasos
	cp 078h		;9fac   ; hasta 0x77: ocho
	jr c,mide_8		;9fae   ; mide_8: Ocho pasos
	cp 080h		;9fb0   ; 0x78 a 0x7F: segun por donde entre
	jr c,mide_corta		;9fb2   ; mide_corta: Las vias 0x78 a 0x7F
	cp 080h		;9fb4   ; 0x80: la medida que hubiera
	ret z			;9fb6
	jr mide_8		;9fb7   ; mide_8: Ocho pasos
nadie_ret:		; Un `ret` que el `jr` de antes se salta
	ret			;9fb9
mide_8:		; Ocho pasos
	ld a,008h		;9fba
	ld (ix+00bh),a		;9fbc   ; +0x0B pasos que mide la casilla
	ret			;9fbf
mide_corta:		; Las vias 0x78 a 0x7F: cuatro pasos por un lado y ocho por el otro
	sub 078h		;9fc0
	ld hl,09fd6h		;9fc2   ; 0x9FD6 RUMBO_CORTO
	add a,l			;9fc5   ; HL + A
	ld l,a			;9fc6
	jr nc,L_9FCA		;9fc7   ; sin pasar de pagina
	inc h			;9fc9
L_9FCA:
	ld a,(hl)			;9fca
	sub (ix+003h)		;9fcb   ; +0x03 rumbo (0 a 15)
	jr nz,mide_8		;9fce   ; mide_8: Ocho pasos
mide_4:		; Cuatro pasos
	ld a,004h		;9fd0
	ld (ix+00bh),a		;9fd2   ; +0x0B pasos que mide la casilla
	ret			;9fd5

; ----------------------------------------------------------------------
; DATOS RUMBO_CORTO: El rumbo con el que cada una de las casillas 0x78 a 0x7F
;   mide cuatro
;   0x9fd6..0x9fde  (8 bytes)
DATA_RUMBO_CORTO:
	defb 00ch,004h,000h,000h,00ch,004h,008h,008h	; 9fd6  ........

; ======================================================================
; CODIGO 0x9fde..0xa17c  (414 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS CHOQUES =====
; ----------------------------------------------------------------------
choques:		; Mira la bola IX contra todas; choca con una como mucho por paso
	xor a			;9fde
	ld (0ccdbh),a		;9fdf   ; 0xCCDB ha habido choque
	ld iy,0ca53h		;9fe2   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_9FE6:
	ld a,(iy+000h)		;9fe6   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;9fe9
	jr z,L_A009		;9feb
	push iy		;9fed
	push ix		;9fef
	xor a			;9ff1
	ld (0ccdbh),a		;9ff2   ; 0xCCDB ha habido choque
	call choca		;9ff5   ; IY, la otra
	ld a,(0ccdbh)		;9ff8   ; 0xCCDB ha habido choque
	or a			;9ffb
	jr nz,choques_aparta		;9ffc   ; han chocado: no se miran mas
	pop ix		;9ffe
	pop iy		;a000
	ld de,0000fh		;a002   ; la bola siguiente: 15 bytes
	add iy,de		;a005
	jr L_9FE6		;a007
L_A009:
	ret			;a009
choques_aparta:		; Un paso mas, para despegarse
	call avanza		;a00a   ; avanza: Un punto en su rumbo. 16 rumbos
	pop ix		;a00d
	pop iy		;a00f
	ret			;a011
choca:		; Choca si estan a la misma altura y a menos de ocho puntos en X y en Y
	ld a,(ix+005h)		;a012   ; +0x05 casilla que pisa
	cp 086h		;a015   ; casillas 0x86 a 0x9B: las de cuestas y cambios
	jr c,choca_altura		;a017   ; choca_altura: La misma altura
	cp 090h		;a019   ; menos las dos agujas de cruce
	jr z,choca_altura		;a01b   ; choca_altura: La misma altura
	cp 091h		;a01d
	jr z,choca_altura		;a01f   ; choca_altura: La misma altura
	cp 09ch		;a021
	jr nc,choca_altura		;a023   ; choca_altura: La misma altura
	ld a,(iy+005h)		;a025   ; +0x05 casilla que pisa
	cp 086h		;a028
	jr c,choca_altura		;a02a   ; choca_altura: La misma altura
	cp 090h		;a02c
	jr z,choca_altura		;a02e   ; choca_altura: La misma altura
	cp 091h		;a030
	jr z,choca_altura		;a032   ; choca_altura: La misma altura
	cp 09ch		;a034
	jr nc,choca_altura		;a036   ; choca_altura: La misma altura
	jr choca_cerca		;a038   ; las dos en una de esas: no se mira la altura
choca_altura:		; La misma altura
	ld a,(iy+00ch)		;a03a   ; +0x0C altura
	sub (ix+00ch)		;a03d   ; +0x0C altura
	ret nz			;a040
choca_cerca:		; La distancia en X y en Y
	ld a,(ix+009h)		;a041   ; +0x09 punto: X
	sub (iy+009h)		;a044   ; +0x09 punto: X
	ld d,a			;a047
	jp p,L_A04D		;a048
	neg		;a04b
L_A04D:
	ld b,a			;a04d
	ld a,(ix+00ah)		;a04e   ; +0x0A punto: Y
	sub (iy+00ah)		;a051   ; +0x0A punto: Y
	ld e,a			;a054
	jp p,L_A05A		;a055
	neg		;a058
L_A05A:
	ld c,a			;a05a
	or b			;a05b   ; en el mismo punto exacto: no choca. Asi se salta a si misma
	ret z			;a05c
	ld a,c			;a05d   ; compara cual es mayor y no hace nada con ello
	cp b			;a05e
	jr nc,L_A061		;a05f
L_A061:
	ld a,c			;a061
	cp 008h		;a062   ; ocho puntos
	ret nc			;a064
	ld a,b			;a065
	cp 008h		;a066
	ret nc			;a068
	ld a,(ix+003h)		;a069   ; +0x03 rumbo (0 a 15)
	sub (iy+003h)		;a06c   ; los rumbos
	and 00fh		;a06f
	sub 004h		;a071   ; de frente o de lado?
	cp 009h		;a073
	jr c,choca_frente		;a075   ; choca_frente: Vienen de frente
choca_vuelta:		; IX da media vuelta y las dos se cambian la velocidad
	ld a,001h		;a077
	ld (0ccdbh),a		;a079   ; 0xCCDB ha habido choque
	ld a,(ix+001h)		;a07c   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 002h		;a07f   ; parada en un hoyo: no se mueve
	jr nz,L_A096		;a081
	ld a,(ix+003h)		;a083   ; +0x03 rumbo (0 a 15)
	add a,008h		;a086   ; media vuelta
	and 00fh		;a088   ; modulo 16
	ld (ix+003h),a		;a08a   ; +0x03 rumbo (0 a 15)
	ld a,(ix+00bh)		;a08d   ; +0x0B pasos que mide la casilla
	sub (ix+004h)		;a090   ; +0x04 paso dentro de la casilla
	ld (ix+004h),a		;a093   ; +0x04 paso dentro de la casilla
L_A096:
	ld a,(iy+001h)		;a096   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 002h		;a099   ; la otra esta en un hoyo: tampoco cambia la velocidad
	jr nz,L_A0A9		;a09b
	ld b,(ix+002h)		;a09d   ; +0x02 velocidad: pasos por vuelta
	ld a,(iy+002h)		;a0a0   ; +0x02 velocidad: pasos por vuelta
	ld (ix+002h),a		;a0a3   ; +0x02 velocidad: pasos por vuelta
	ld (iy+002h),b		;a0a6   ; +0x02 velocidad: pasos por vuelta
L_A0A9:
	call 04b26h		;a0a9   ; el mismo sonido que los hoyos
	ld a,001h		;a0ac
	ld (0ccdbh),a		;a0ae   ; 0xCCDB ha habido choque
	ld a,(ix+000h)		;a0b1   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 003h		;a0b4   ; una roja...
	jr nz,choca_roja_2		;a0b6   ; choca_roja_2: La roja es la otra
	sub (iy+000h)		;a0b8   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
choca_roja:		; ...contra roja o plateada, nada; contra una de color, se ha perdido
	or a			;a0bb
	ret z			;a0bc
	cp 001h		;a0bd
	ret z			;a0bf
	ld a,001h		;a0c0
	ld (0ccdeh),a		;a0c2   ; 0xCCDE partida perdida
	ret			;a0c5
choca_roja_2:		; La roja es la otra
	ld a,(iy+000h)		;a0c6   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 003h		;a0c9
	ret nz			;a0cb
	sub (ix+000h)		;a0cc   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	jr choca_roja		;a0cf   ; choca_roja: ...contra roja o plateada, nada
choca_frente:		; Vienen de frente: la otra tambien da media vuelta, si no esta en un hoyo
	ld a,(iy+001h)		;a0d1   ; +0x01 estado: bit 0 color del hoyo, 1 en un hoyo, 2 recien soltada
	and 002h		;a0d4
	jr nz,choca_vuelta		;a0d6   ; choca_vuelta: IX da media vuelta y las dos se cambian la velocidad
	ld a,(iy+003h)		;a0d8   ; +0x03 rumbo (0 a 15)
	add a,008h		;a0db   ; media vuelta
	and 00fh		;a0dd   ; modulo 16
	ld (iy+003h),a		;a0df   ; +0x03 rumbo (0 a 15)
	ld a,(iy+00bh)		;a0e2   ; +0x0B pasos que mide la casilla
	sub (iy+004h)		;a0e5   ; +0x04 paso dentro de la casilla
	ld (iy+004h),a		;a0e8   ; +0x04 paso dentro de la casilla
	push ix		;a0eb
	push iy		;a0ed
	push iy		;a0ef
	pop ix		;a0f1
	call casilla		;a0f3   ; y lo que le haga la casilla, con el rumbo nuevo
	pop iy		;a0f6
	pop ix		;a0f8
	jp choca_vuelta		;a0fa   ; choca_vuelta: IX da media vuelta y las dos se cambian la velocidad

; ----------------------------------------------------------------------
; ===== DIBUJAR LAS BOLAS =====
; ----------------------------------------------------------------------
dibuja_bolas_1:		; La primera vez: pintarlas, sin fondo que recuperar
	call lista_dibujos		;a0fd   ; lista_dibujos: La lista de lo que hay que pintar
	call pinta_primera		;a100   ; pinta_primera: Pinta la lista y apunta donde ha quedado cada bola
	ret			;a103
dibuja_bolas:		; Cada vuelta: recupera el fondo de donde estaban y las pinta donde estan
	call lista_dibujos		;a104   ; lista_dibujos: La lista de lo que hay que pintar
	call pinta_lista		;a107   ; pinta_lista: Lo mismo, recuperando antes lo que tapaba
	ret			;a10a
lista_dibujos:		; La lista de lo que hay que pintar: cada bola y, si va por debajo de otra via, la via encima
	call dibujos_vacios		;a10b   ; dibujos_vacios: La lista, desde el principio
	ld ix,0ca53h		;a10e   ; 0xCA53 las fichas de las bolas, de 15 bytes
L_A112:
	ld a,(ix+000h)		;a112   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	cp 0ffh		;a115
	jr z,L_A17B		;a117
	ld d,(ix+000h)		;a119   ; +0x00 tipo: 0 naranja, 1 azul, 2 plateada, 3 roja
	ld a,(ix+009h)		;a11c   ; +0x09 punto: X
	sub 004h		;a11f   ; la figura es de 12 x 12 y su centro esta 4 puntos adentro
	ld b,a			;a121
	ld a,(ix+00ah)		;a122   ; +0x0A punto: Y
	sub 004h		;a125
	ld c,a			;a127
	call apunta_dibujo		;a128   ; apunta_dibujo: Figura D en X, Y = C, B... en puntos
	ld a,(ix+005h)		;a12b   ; +0x05 casilla que pisa
	ld d,a			;a12e
	cp 0c0h		;a12f   ; es un cruce?
	jr c,L_A174		;a131
	ld a,d			;a133
	and 00fh		;a134   ; la figura de la via de arriba
	add a,a			;a136
	ld hl,0a17ah		;a137   ; 0xA17A tabla CRUCES, menos 2
	add a,l			;a13a   ; HL + A
	ld l,a			;a13b
	jr nc,L_A13F		;a13c   ; sin pasar de pagina
	inc h			;a13e
L_A13F:
	ld a,(ix+003h)		;a13f   ; +0x03 rumbo (0 a 15)
	cp (hl)			;a142   ; la bola va cruzada con esa via: va por debajo
	jr z,dibuja_cruce		;a143   ; dibuja_cruce: La via de arriba, encima de la bola
	inc hl			;a145
	cp (hl)			;a146
	jr nz,L_A174		;a147
dibuja_cruce:		; La via de arriba, encima de la bola
	ld a,d			;a149
	and 00fh		;a14a
	add a,003h		;a14c   ; las figuras 4 a 7
	ld e,a			;a14e
	ld a,d			;a14f
	and 030h		;a150   ; de que capa
	jr z,L_A162		;a152
	cp 010h		;a154
	jr z,L_A15E		;a156
	ld a,e			;a158
	add a,008h		;a159   ; de la tercera: 8 mas
	ld e,a			;a15b
	jr L_A162		;a15c
L_A15E:
	ld a,e			;a15e
	add a,004h		;a15f   ; de la segunda: 4 mas
	ld e,a			;a161
L_A162:
	ld d,e			;a162
	ld a,(ix+007h)		;a163   ; +0x07 casilla: X
	add a,a			;a166   ; x2
	add a,a			;a167   ; x4
	add a,a			;a168   ; x8
	ld b,a			;a169
	ld a,(ix+008h)		;a16a   ; +0x08 casilla: Y
	add a,a			;a16d   ; x2
	add a,a			;a16e   ; x4
	add a,a			;a16f   ; x8
	ld c,a			;a170
	call apunta_dibujo		;a171   ; apunta_dibujo: Figura D en X, Y = C, B... en puntos
L_A174:
	ld de,0000fh		;a174   ; la bola siguiente: 15 bytes
	add ix,de		;a177
	jr L_A112		;a179
L_A17B:
	ret			;a17b

; ----------------------------------------------------------------------
; DATOS CRUCES: Los dos rumbos que pasan por debajo de cada via recta: `\`,
;   `|`, `/` y `-`
;   0xa17c..0xa184  (8 bytes)
DATA_CRUCES:
	defb 002h,00ah	; a17c
	defb 004h,00ch	; a17e
	defb 006h,00eh	; a180
	defb 000h,008h	; a182

; ======================================================================
; CODIGO 0xa184..0xa20f  (139 bytes)
; ======================================================================


dibujos_vacios:		; La lista, desde el principio
	push hl			;a184
	ld hl,0cce3h		;a185   ; 0xCCE3 dibujos de esta vuelta: X, Y y figura
	ld (0ccdfh),hl		;a188   ; 0xCCDF donde se apunta el siguiente dibujo
	pop hl			;a18b
	ret			;a18c
apunta_dibujo:		; Figura D en X, Y = C, B... en puntos
	push hl			;a18d
	ld hl,(0ccdfh)		;a18e   ; 0xCCDF donde se apunta el siguiente dibujo
	ld (hl),c			;a191
	inc hl			;a192
	ld (hl),b			;a193
	inc hl			;a194
	ld (hl),d			;a195
	inc hl			;a196
	ld a,0ffh		;a197   ; la lista se cierra con 0xFF
	ld (hl),a			;a199
	ld (0ccdfh),hl		;a19a   ; 0xCCDF donde se apunta el siguiente dibujo
	pop hl			;a19d
	ret			;a19e
pinta_primera:		; Pinta la lista y apunta donde ha quedado cada bola
	ld iy,0cd1fh		;a19f   ; 0xCD1F donde se pinto cada bola la vez anterior
	ld ix,0cce3h		;a1a3   ; 0xCCE3 dibujos de esta vuelta: X, Y y figura
L_A1A7:
	ld a,(ix+000h)		;a1a7   ; +0x00 X (0xFF: se acabo)
	cp 0ffh		;a1aa
	ret z			;a1ac
	call pinta_primera_1		;a1ad   ; pinta_primera_1: Una figura
	jr L_A1A7		;a1b0
quita_bolas:		; Devuelve el fondo de toda la lista
	ld iy,0cce3h		;a1b2   ; 0xCCE3 dibujos de esta vuelta: X, Y y figura
L_A1B6:
	ld a,(iy+000h)		;a1b6   ; +0x00 X de antes
	cp 0ffh		;a1b9
	ret z			;a1bb
	call devuelve_fondo		;a1bc   ; devuelve_fondo: 24 x 12 puntos de la pagina 1 a la 0, en el mismo sitio
	inc iy		;a1bf
	inc iy		;a1c1
	inc iy		;a1c3
	jr L_A1B6		;a1c5
pinta_primera_1:		; Una figura
	ld b,000h		;a1c7
	ld c,(ix+000h)		;a1c9   ; +0x00 X (0xFF: se acabo)
	ld e,(ix+001h)		;a1cc   ; +0x01 Y
	ld a,(ix+002h)		;a1cf   ; +0x02 figura
	inc ix		;a1d2
	inc ix		;a1d4
	inc ix		;a1d6
	cp 004h		;a1d8   ; de 4 en adelante son vias: no hace falta recordarlas
	jr nc,L_A1E6		;a1da
	ld (iy+000h),c		;a1dc   ; +0x00 X de antes
	ld (iy+001h),e		;a1df   ; +0x01 Y de antes
	inc iy		;a1e2
	inc iy		;a1e4
L_A1E6:
	add a,a			;a1e6
	ld hl,0a20fh		;a1e7   ; 0xA20F tabla FIG_BOLAS
	add a,l			;a1ea   ; HL + A
	ld l,a			;a1eb
	jr nc,L_A1EF		;a1ec   ; sin pasar de pagina
	inc h			;a1ee
L_A1EF:
	ld d,(hl)			;a1ef   ; X y linea en la fila de debajo de la pantalla
	inc hl			;a1f0
	ld a,(hl)			;a1f1
	ld l,a			;a1f2
	ld h,000h		;a1f3
	call 0484fh		;a1f5
	ret			;a1f8
nadie_compara:		; Mira si una figura es una bola. Ningun salto llega aqui
	ld a,(ix+002h)		;a1f9
	cp 004h		;a1fc
	ret nc			;a1fe
devuelve_fondo:		; 24 x 12 puntos de la pagina 1 a la 0, en el mismo sitio
	ld b,000h		;a1ff
	ld c,(iy+000h)		;a201   ; +0x00 X (0xFF: se acabo)
	ld e,(iy+001h)		;a204   ; +0x01 Y
	ld d,e			;a207
	ld h,001h		;a208
	ld l,c			;a20a
	call 04924h		;a20b
	ret			;a20e

; ----------------------------------------------------------------------
; DATOS FIG_BOLAS: Donde esta cada figura (byte, linea): las cuatro bolas y
;   las vias rectas de las tres capas, para los cruces
;   0xa20f..0xa22f  (32 bytes)
DATA_FIG_BOLAS:
	defb 06ch,0e0h,084h,0e0h,090h,0e0h,078h,0e0h	; a20f  l.....x.
	defb 09ch,0e0h,0a8h,0e0h,0b4h,0e0h,0c0h,0e0h	; a217  ........
	defb 0cch,0e0h,0d8h,0e0h,0e4h,0e0h,0f0h,0e0h	; a21f  ........
	defb 000h,0ech,00ch,0ech,018h,0ech,024h,0ech	; a227  ......$.

; ======================================================================
; CODIGO 0xa22f..0xa40a  (475 bytes)
; ======================================================================


pinta_lista:		; Lo mismo, recuperando antes lo que tapaba
	ld ix,0cce3h		;a22f   ; 0xCCE3 dibujos de esta vuelta: X, Y y figura
	ld iy,0cd1fh		;a233   ; 0xCD1F donde se pinto cada bola la vez anterior
L_A237:
	ld a,(ix+000h)		;a237   ; +0x00 X (0xFF: se acabo)
	cp 0ffh		;a23a
	ret z			;a23c
	call pinta_figura		;a23d   ; pinta_figura: Prepara las dos ordenes del VDP antes de mandar ninguna
	jr L_A237		;a240
pinta_figura:		; Prepara las dos ordenes del VDP antes de mandar ninguna: el hueco entre borrar y pintar es minimo
	ld a,(ix+002h)		;a242   ; +0x02 figura
	ld (0cd5bh),a		;a245   ; 0xCD5B figura en curso
	cp 004h		;a248   ; una via: no tapaba nada
	jp nc,L_A25C		;a24a
	ld b,000h		;a24d
	ld c,(iy+000h)		;a24f   ; +0x00 X de antes
	ld e,(iy+001h)		;a252   ; +0x01 Y de antes
	ld d,e			;a255
	ld h,001h		;a256
	ld l,c			;a258
	call prepara_recupera		;a259   ; prepara_recupera: La orden HMMM de 24 x 12 en 0xC01E
L_A25C:
	ld b,000h		;a25c
	ld c,(ix+000h)		;a25e   ; +0x00 X (0xFF: se acabo)
	ld e,(ix+001h)		;a261   ; +0x01 Y
	ld a,(ix+002h)		;a264   ; +0x02 figura
	inc ix		;a267
	inc ix		;a269
	inc ix		;a26b
	cp 004h		;a26d
	jr nc,L_A27B		;a26f
	ld (iy+000h),c		;a271   ; +0x00 X de antes
	ld (iy+001h),e		;a274   ; +0x01 Y de antes
	inc iy		;a277
	inc iy		;a279
L_A27B:
	add a,a			;a27b
	ld hl,0a20fh		;a27c   ; 0xA20F tabla FIG_BOLAS
	add a,l			;a27f   ; HL + A
	ld l,a			;a280
	jr nc,L_A284		;a281   ; sin pasar de pagina
	inc h			;a283
L_A284:
	ld d,(hl)			;a284
	inc hl			;a285
	ld a,(hl)			;a286
	ld l,a			;a287
	ld h,000h		;a288
	call prepara_pinta		;a28a   ; prepara_pinta: La orden LMMM transparente de 24 x 12 en 0xC00E
	ld a,(0cd5bh)		;a28d   ; 0xCD5B figura en curso
	cp 004h		;a290
	jr nc,L_A2AB		;a292
	ld hl,0c022h		;a294
	ld de,0c012h		;a297   ; si no se ha movido, no hace falta borrar
	ld a,(de)			;a29a   ; compara la X de antes y la de ahora
	cp (hl)			;a29b
	jr nz,L_A2A8		;a29c
	ld hl,0c024h		;a29e   ; y la Y
	ld de,0c014h		;a2a1
	ld a,(de)			;a2a4
	cp (hl)			;a2a5
	jr z,L_A2AB		;a2a6
L_A2A8:
	call 048f0h		;a2a8
L_A2AB:
	call 0490ah		;a2ab
	ret			;a2ae
prepara_recupera:		; La orden HMMM de 24 x 12 en 0xC01E
	push ix		;a2af
	push bc			;a2b1
	ld ix,0c01eh		;a2b2   ; 0xC01E orden que recupera el fondo
	ld b,000h		;a2b6
	ld a,d			;a2b8
	add a,a			;a2b9   ; dos puntos por byte
	ld (ix+000h),a		;a2ba   ; +0x00 X de origen (bajo)
	ld a,b			;a2bd
	adc a,b			;a2be
	ld (ix+001h),a		;a2bf   ; +0x01 X de origen (alto)
	ld (ix+002h),l		;a2c2   ; +0x02 Y de origen (bajo)
	ld (ix+003h),h		;a2c5   ; +0x03 pagina de origen
	ld a,e			;a2c8
	add a,a			;a2c9
	ld (ix+004h),a		;a2ca   ; +0x04 X de destino (bajo)
	ld a,b			;a2cd
	adc a,b			;a2ce
	ld (ix+005h),a		;a2cf   ; +0x05 X de destino (alto)
	pop bc			;a2d2
	ld (ix+006h),c		;a2d3   ; +0x06 Y de destino (bajo)
	ld (ix+007h),b		;a2d6   ; +0x07 pagina de destino
	ld a,018h		;a2d9   ; 24
	ld (ix+008h),a		;a2db   ; +0x08 ancho (bajo)
	xor a			;a2de
	ld (ix+009h),a		;a2df   ; +0x09 ancho (alto)
	ld a,00ch		;a2e2   ; 12
	ld (ix+00ah),a		;a2e4   ; +0x0A alto (bajo)
	xor a			;a2e7
	ld (ix+00bh),a		;a2e8   ; +0x0B alto (alto)
	ld (ix+00ch),a		;a2eb   ; +0x0C color
	xor a			;a2ee
	ld (ix+00dh),a		;a2ef   ; +0x0D sentido
	ld a,0d0h		;a2f2   ; 0xD0: HMMM
	ld (ix+00eh),a		;a2f4   ; +0x0E la orden
	pop ix		;a2f7
	ret			;a2f9
prepara_pinta:		; La orden LMMM transparente de 24 x 12 en 0xC00E
	push ix		;a2fa
	push bc			;a2fc
	ld ix,0c00eh		;a2fd   ; 0xC00E orden del VDP: 15 registros desde R#32
	ld b,000h		;a301
	ld a,d			;a303
	add a,a			;a304   ; dos puntos por byte
	ld (ix+000h),a		;a305   ; +0x00 X de origen (bajo)
	ld a,b			;a308
	adc a,b			;a309
	ld (ix+001h),a		;a30a   ; +0x01 X de origen (alto)
	ld (ix+002h),l		;a30d   ; +0x02 Y de origen (bajo)
	ld (ix+003h),h		;a310   ; +0x03 pagina de origen
	ld a,e			;a313
	add a,a			;a314
	ld (ix+004h),a		;a315   ; +0x04 X de destino (bajo)
	ld a,b			;a318
	adc a,b			;a319
	ld (ix+005h),a		;a31a   ; +0x05 X de destino (alto)
	pop bc			;a31d
	ld (ix+006h),c		;a31e   ; +0x06 Y de destino (bajo)
	ld (ix+007h),b		;a321   ; +0x07 pagina de destino
	ld a,018h		;a324   ; 24
	ld (ix+008h),a		;a326   ; +0x08 ancho (bajo)
	xor a			;a329
	ld (ix+009h),a		;a32a   ; +0x09 ancho (alto)
	ld a,00ch		;a32d   ; 12
	ld (ix+00ah),a		;a32f   ; +0x0A alto (bajo)
	xor a			;a332
	ld (ix+00bh),a		;a333   ; +0x0B alto (alto)
	ld (ix+00ch),a		;a336   ; +0x0C color
	xor a			;a339
	ld (ix+00dh),a		;a33a   ; +0x0D sentido
	ld a,098h		;a33d   ; 0x98: LMMM con TIMP
	ld (ix+00eh),a		;a33f   ; +0x0E la orden
	pop ix		;a342
	ret			;a344

; ----------------------------------------------------------------------
; ===== LAS LUCES =====
; ----------------------------------------------------------------------
luces_flechas:		; Las flechas y los topes por los que pasa una bola: se encienden cuatro vueltas y se apagan
	call apaga_viejas		;a345   ; apaga
	ld ix,0cd5ch		;a348   ; 0xCD5C flechas de hace dos vueltas
	call apaga_flechas		;a34c   ; apaga_flechas: Una lista, con las figuras apagadas
	ld ix,0cd89h		;a34f   ; 0xCD89 flechas de hace tres
	call apaga_flechas		;a353   ; apaga_flechas: Una lista, con las figuras apagadas
	ld ix,0cdb6h		;a356   ; 0xCDB6 flechas de hace cuatro
	call apaga_flechas		;a35a   ; apaga_flechas: Una lista, con las figuras apagadas
	ld hl,0cdb6h		;a35d   ; y todas las listas, un puesto mas viejas
	ld de,0cde3h		;a360   ; 0xCDE3 flechas de hace cinco
	ld bc,0002dh		;a363   ; 45 bytes
	ldir		;a366
	ld hl,0cd89h		;a368   ; 0xCD89 flechas de hace tres
	ld de,0cdb6h		;a36b   ; 0xCDB6 flechas de hace cuatro
	ld bc,0002dh		;a36e
	ldir		;a371
	ld hl,0cd5ch		;a373   ; 0xCD5C flechas de hace dos vueltas
	ld de,0cd89h		;a376   ; 0xCD89 flechas de hace tres
	ld bc,0002dh		;a379
	ldir		;a37c
	ld hl,0cc8ch		;a37e   ; 0xCC8C flechas de la vuelta anterior
	ld de,0cd5ch		;a381   ; 0xCD5C flechas de hace dos vueltas
	ld bc,0002dh		;a384
	ldir		;a387
	call enciende_nuevas		;a389   ; las nuevas, con su sonido
	ld ix,0cc8ch		;a38c   ; 0xCC8C flechas de la vuelta anterior
	call enciende_flechas		;a390   ; y las que siguen encendidas: el sonido otra vez
	ld ix,0cd5ch		;a393   ; 0xCD5C flechas de hace dos vueltas
	call enciende_flechas		;a397   ; enciende_flechas: Una lista
	ld ix,0cd89h		;a39a   ; 0xCD89 flechas de hace tres
	call enciende_flechas		;a39e   ; enciende_flechas: Una lista
	ld ix,0cdb6h		;a3a1   ; 0xCDB6 flechas de hace cuatro
	call enciende_flechas		;a3a5   ; enciende_flechas: Una lista
	ret			;a3a8
luces_quita:		; Al abrir CONFIG: las deja apagadas
	call apaga_viejas		;a3a9   ; apaga_viejas: Las de la vuelta anterior
	ld ix,0cc8ch		;a3ac   ; 0xCC8C flechas de la vuelta anterior
	call enciende_flechas		;a3b0   ; enciende_flechas: Una lista
	ld ix,0cd5ch		;a3b3   ; 0xCD5C flechas de hace dos vueltas
	call apaga_flechas		;a3b7   ; apaga_flechas: Una lista, con las figuras apagadas
	ld ix,0cd89h		;a3ba   ; 0xCD89 flechas de hace tres
	call apaga_flechas		;a3be   ; apaga_flechas: Una lista, con las figuras apagadas
	ld ix,0cdb6h		;a3c1   ; 0xCDB6 flechas de hace cuatro
	call apaga_flechas		;a3c5   ; apaga_flechas: Una lista, con las figuras apagadas
	ld ix,0cde3h		;a3c8   ; 0xCDE3 flechas de hace cinco
	call apaga_flechas		;a3cc   ; apaga_flechas: Una lista, con las figuras apagadas
	ret			;a3cf
enciende_nuevas:		; Las de esta vuelta
	ld ix,0cc5fh		;a3d0   ; 0xCC5F flechas que se encienden en esta vuelta
enciende_flechas:		; Una lista: el toque y la luz de cada una
	ld a,(ix+000h)		;a3d4   ; +0x00 clase (0xFF: se acabo), X, Y
	cp 0ffh		;a3d7
	ret z			;a3d9
	call 04affh		;a3da
	add a,a			;a3dd
	ld hl,0a40ah		;a3de   ; 0xA40A tabla FIG_FLECHA_LUZ
	add a,l			;a3e1   ; HL + A
	ld l,a			;a3e2
	jr nc,L_A3E6		;a3e3   ; sin pasar de pagina
	inc h			;a3e5
L_A3E6:
	ld d,(hl)			;a3e6   ; byte de la hoja
	inc hl			;a3e7
	ld a,(hl)			;a3e8   ; linea
	ld l,a			;a3e9
	ld h,000h		;a3ea
	inc ix		;a3ec
	ld e,(ix+000h)		;a3ee   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a3f1
	ld c,(ix+000h)		;a3f3   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a3f6
	ld b,000h		;a3f8
	push hl			;a3fa
	push de			;a3fb
	push bc			;a3fc
	call 0484fh		;a3fd   ; en la pagina que se ve
	pop bc			;a400
	pop de			;a401
	pop hl			;a402
	ld b,001h		;a403   ; y en la limpia
	call 0484fh		;a405
	jr enciende_flechas		;a408   ; enciende_flechas: Una lista

; ----------------------------------------------------------------------
; DATOS FIG_FLECHA_LUZ: Las figuras encendidas: ocho flechas y el tope
;   0xa40a..0xa41c  (18 bytes)
DATA_FIG_FLECHA_LUZ:
	defb 0c0h,0d4h	; a40a
	defb 0cch,0d4h	; a40c
	defb 0d8h,0d4h	; a40e
	defb 0e4h,0d4h	; a410
	defb 0f0h,0d4h	; a412
	defb 000h,0e0h	; a414
	defb 00ch,0e0h	; a416
	defb 018h,0e0h	; a418
	defb 048h,0e0h	; a41a

; ======================================================================
; CODIGO 0xa41c..0xa453  (55 bytes)
; ======================================================================


apaga_viejas:		; Las de la vuelta anterior
	ld ix,0cc8ch		;a41c   ; 0xCC8C flechas de la vuelta anterior
apaga_flechas:		; Una lista, con las figuras apagadas
	ld a,(ix+000h)		;a420   ; +0x00 clase (0xFF: se acabo), X, Y
	cp 0ffh		;a423
	ret z			;a425
	add a,a			;a426
	ld hl,0a453h		;a427   ; 0xA453 tabla FIG_FLECHA
	add a,l			;a42a   ; HL + A
	ld l,a			;a42b
	jr nc,L_A42F		;a42c   ; sin pasar de pagina
	inc h			;a42e
L_A42F:
	ld d,(hl)			;a42f
	inc hl			;a430
	ld a,(hl)			;a431
	ld l,a			;a432
	ld h,000h		;a433
	inc ix		;a435
	ld e,(ix+000h)		;a437   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a43a
	ld c,(ix+000h)		;a43c   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a43f
	ld b,000h		;a441
	push hl			;a443
	push de			;a444
	push bc			;a445
	call 0484fh		;a446   ; en la pagina que se ve
	pop bc			;a449
	pop de			;a44a
	pop hl			;a44b
	ld b,001h		;a44c   ; y en la limpia
	call 0484fh		;a44e
	jr apaga_flechas		;a451   ; apaga_flechas: Una lista, con las figuras apagadas

; ----------------------------------------------------------------------
; DATOS FIG_FLECHA: Las figuras apagadas: ocho flechas y el tope
;   0xa453..0xa465  (18 bytes)
DATA_FIG_FLECHA:
	defb 060h,0d4h	; a453
	defb 06ch,0d4h	; a455
	defb 078h,0d4h	; a457
	defb 084h,0d4h	; a459
	defb 090h,0d4h	; a45b
	defb 09ch,0d4h	; a45d
	defb 0a8h,0d4h	; a45f
	defb 0b4h,0d4h	; a461
	defb 024h,0e0h	; a463

; ======================================================================
; CODIGO 0xa465..0xa4b6  (81 bytes)
; ======================================================================


hoyos_apaga:		; Los que se vacian en esta vuelta
	ld ix,0ccbbh		;a465   ; 0xCCBB hoyos que cambian en esta vuelta
	ld a,(ix+000h)		;a469   ; +0x00 clase (0xFF: se acabo), X, Y
	cp 0ffh		;a46c
	ret z			;a46e
	call corta_parpadeo		;a46f   ; y que dejen de parpadear
	ld ix,0ccbbh		;a472   ; 0xCCBB hoyos que cambian en esta vuelta
apaga_hoyos:		; Una lista, con las figuras apagadas
	ld a,(ix+000h)		;a476   ; +0x00 clase (0xFF: se acabo), X, Y
	cp 0ffh		;a479
	ret z			;a47b
	add a,a			;a47c
	ld hl,0a4b6h		;a47d   ; 0xA4B6 tabla FIG_HOYO
	add a,l			;a480   ; HL + A
	ld l,a			;a481
	jr nc,L_A485		;a482   ; sin pasar de pagina
	inc h			;a484
L_A485:
	ld d,(hl)			;a485
	ld a,d			;a486
	cp 0ffh		;a487   ; color 2: tachado
	jr z,apaga_hoyos_salta		;a489   ; apaga_hoyos_salta: Este no
	inc hl			;a48b
	ld a,(hl)			;a48c
	ld l,a			;a48d
	ld h,000h		;a48e
	inc ix		;a490
	ld e,(ix+000h)		;a492   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a495
	ld c,(ix+000h)		;a497   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a49a
	ld b,000h		;a49c
	push hl			;a49e
	push de			;a49f
	push bc			;a4a0
	call 0484fh		;a4a1   ; en la pagina que se ve
	pop bc			;a4a4
	pop de			;a4a5
	pop hl			;a4a6
	ld b,001h		;a4a7   ; y en la limpia
	call 0484fh		;a4a9
	jr apaga_hoyos		;a4ac   ; apaga_hoyos: Una lista, con las figuras apagadas
apaga_hoyos_salta:		; Este no
	inc ix		;a4ae
	inc ix		;a4b0
	inc ix		;a4b2
	jr apaga_hoyos		;a4b4   ; apaga_hoyos: Una lista, con las figuras apagadas

; ----------------------------------------------------------------------
; DATOS FIG_HOYO: Los hoyos apagados: naranja, azul y 0xFF
;   0xa4b6..0xa4bb  (5 bytes)
DATA_FIG_HOYO:
	defb 054h,0e0h	; a4b6
	defb 060h,0e0h	; a4b8
	defb 0ffh	; a4ba

; ======================================================================
; CODIGO 0xa4bb..0xa4ed  (50 bytes)
; ======================================================================


corta_parpadeo:		; Tacha los de un color en las doce listas del parpadeo; con color 2 las vacia todas
	ld a,(0d02ch)		;a4bb   ; 0xD02C color de los hoyos que se vacian (2: ninguno)
	cp 002h		;a4be   ; ninguno en particular
	jr z,$+71		;a4c0
	push ix		;a4c2
	ld ix,0a4edh		;a4c4   ; 0xA4ED tabla LISTAS_HOYOS
corta_lista:		; Lista a lista
	ld l,(ix+000h)		;a4c8   ; +0x00 una lista de hoyos
	inc ix		;a4cb
	ld a,(ix+000h)		;a4cd   ; +0x00 una lista de hoyos
	inc ix		;a4d0
	cp 0ffh		;a4d2   ; 0xFF: no hay mas listas
	jr z,L_A4EA		;a4d4
	ld h,a			;a4d6
corta_hoyo:		; Un hoyo
	ld a,(hl)			;a4d7
	cp 0ffh		;a4d8
	jr z,corta_lista		;a4da   ; corta_lista: Lista a lista
	ld a,(0d02ch)		;a4dc   ; 0xD02C color de los hoyos que se vacian (2: ninguno)
	cp (hl)			;a4df
	jr nz,L_A4E5		;a4e0
	ld a,002h		;a4e2   ; 2: ya no se pinta
	ld (hl),a			;a4e4
L_A4E5:
	inc hl			;a4e5
	inc hl			;a4e6
	inc hl			;a4e7
	jr corta_hoyo		;a4e8   ; corta_hoyo: Un hoyo
L_A4EA:
	pop ix		;a4ea
	ret			;a4ec

; ----------------------------------------------------------------------
; DATOS LISTAS_HOYOS: Las doce listas de 45 bytes, desde 0xCE10, y 0xFF
;   0xa4ed..0xa507  (26 bytes)
DATA_LISTAS_HOYOS:
	defw 0ce10h,0ce3dh,0ce6ah,0ce97h,0cec4h,0cef1h,0cf1eh,0cf4bh,0cf78h,0cfa5h,0cfd2h,0cfffh	; a4ed
	defb 0ffh,00fh	; a505

; ======================================================================
; CODIGO 0xa507..0xa63c  (309 bytes)
; ======================================================================


parpadeo_vacio:		; Vacia las doce listas
	ld a,0ffh		;a507
	ld (0ce10h),a		;a509   ; 0xCE10 hoyos: parpadeo, paso 2
	ld (0ce3dh),a		;a50c   ; 0xCE3D hoyos: parpadeo, paso 4
	ld (0ce6ah),a		;a50f   ; 0xCE6A hoyos: parpadeo, paso 6
	ld (0ce97h),a		;a512   ; 0xCE97 hoyos: parpadeo, paso 8
	ld (0cec4h),a		;a515   ; 0xCEC4 hoyos: parpadeo, paso 10
	ld (0cef1h),a		;a518   ; 0xCEF1 hoyos: parpadeo, paso 12
	ld (0cf1eh),a		;a51b   ; 0xCF1E hoyos: parpadeo, paso 1
	ld (0cf4bh),a		;a51e   ; 0xCF4B hoyos: parpadeo, paso 3
	ld (0cf78h),a		;a521   ; 0xCF78 hoyos: parpadeo, paso 5
	ld (0cfa5h),a		;a524   ; 0xCFA5 hoyos: parpadeo, paso 7
	ld (0cfd2h),a		;a527   ; 0xCFD2 hoyos: parpadeo, paso 9
	ld (0cfffh),a		;a52a   ; 0xCFFF hoyos: parpadeo, paso 11
	ret			;a52d
hoyos_enciende:		; El parpadeo del hoyo al que llega una bola: encendido en las vueltas 1, 3, 7, 9, 11 y 13, y asi se queda
	ld ix,0ce10h		;a52e   ; apaga los que toca
	call apaga_hoyos		;a532   ; apaga_hoyos: Una lista, con las figuras apagadas
	ld ix,0ce6ah		;a535   ; 0xCE6A hoyos: parpadeo, paso 6
	call apaga_hoyos		;a539   ; apaga_hoyos: Una lista, con las figuras apagadas
	ld ix,0ce97h		;a53c   ; 0xCE97 hoyos: parpadeo, paso 8
	call apaga_hoyos		;a540   ; apaga_hoyos: Una lista, con las figuras apagadas
	ld ix,0cec4h		;a543   ; 0xCEC4 hoyos: parpadeo, paso 10
	call apaga_hoyos		;a547   ; apaga_hoyos: Una lista, con las figuras apagadas
	ld hl,0cfffh		;a54a   ; y cada lista pasa a la siguiente
	ld de,0cef1h		;a54d   ; 0xCEF1 hoyos: parpadeo, paso 12
	ld bc,0002dh		;a550   ; 45 bytes
	ldir		;a553
	ld hl,0cec4h		;a555   ; 0xCEC4 hoyos: parpadeo, paso 10
	ld de,0cfffh		;a558   ; 0xCFFF hoyos: parpadeo, paso 11
	ld bc,0002dh		;a55b
	ldir		;a55e
	ld hl,0cfd2h		;a560   ; 0xCFD2 hoyos: parpadeo, paso 9
	ld de,0cec4h		;a563   ; 0xCEC4 hoyos: parpadeo, paso 10
	ld bc,0002dh		;a566
	ldir		;a569
	ld hl,0ce97h		;a56b   ; 0xCE97 hoyos: parpadeo, paso 8
	ld de,0cfd2h		;a56e   ; 0xCFD2 hoyos: parpadeo, paso 9
	ld bc,0002dh		;a571
	ldir		;a574
	ld hl,0cfa5h		;a576   ; 0xCFA5 hoyos: parpadeo, paso 7
	ld de,0ce97h		;a579   ; 0xCE97 hoyos: parpadeo, paso 8
	ld bc,0002dh		;a57c
	ldir		;a57f
	ld hl,0ce6ah		;a581   ; 0xCE6A hoyos: parpadeo, paso 6
	ld de,0cfa5h		;a584   ; 0xCFA5 hoyos: parpadeo, paso 7
	ld bc,0002dh		;a587
	ldir		;a58a
	ld hl,0cf78h		;a58c   ; 0xCF78 hoyos: parpadeo, paso 5
	ld de,0ce6ah		;a58f   ; 0xCE6A hoyos: parpadeo, paso 6
	ld bc,0002dh		;a592
	ldir		;a595
	ld hl,0ce3dh		;a597   ; 0xCE3D hoyos: parpadeo, paso 4
	ld de,0cf78h		;a59a   ; 0xCF78 hoyos: parpadeo, paso 5
	ld bc,0002dh		;a59d
	ldir		;a5a0
	ld hl,0cf4bh		;a5a2   ; 0xCF4B hoyos: parpadeo, paso 3
	ld de,0ce3dh		;a5a5   ; 0xCE3D hoyos: parpadeo, paso 4
	ld bc,0002dh		;a5a8
	ldir		;a5ab
	ld hl,0ce10h		;a5ad   ; 0xCE10 hoyos: parpadeo, paso 2
	ld de,0cf4bh		;a5b0   ; 0xCF4B hoyos: parpadeo, paso 3
	ld bc,0002dh		;a5b3
	ldir		;a5b6
	ld hl,0cf1eh		;a5b8   ; 0xCF1E hoyos: parpadeo, paso 1
	ld de,0ce10h		;a5bb   ; 0xCE10 hoyos: parpadeo, paso 2
	ld bc,0002dh		;a5be
	ldir		;a5c1
	ld hl,0ccbbh		;a5c3   ; 0xCCBB hoyos que cambian en esta vuelta
	ld de,0cf1eh		;a5c6   ; 0xCF1E hoyos: parpadeo, paso 1
	ld bc,0002dh		;a5c9
	ldir		;a5cc
	call enciende_nuevos		;a5ce   ; los nuevos
	ld ix,0ce10h		;a5d1   ; y los que toca encender otra vez
	call enciende_hoyos		;a5d5   ; enciende_hoyos: Una lista
	ld ix,0ce6ah		;a5d8   ; 0xCE6A hoyos: parpadeo, paso 6
	call enciende_hoyos		;a5dc   ; enciende_hoyos: Una lista
	ld ix,0ce97h		;a5df   ; 0xCE97 hoyos: parpadeo, paso 8
	call enciende_hoyos		;a5e3   ; enciende_hoyos: Una lista
	ld ix,0cec4h		;a5e6   ; 0xCEC4 hoyos: parpadeo, paso 10
	call enciende_hoyos		;a5ea   ; enciende_hoyos: Una lista
	ld ix,0cef1h		;a5ed   ; 0xCEF1 hoyos: parpadeo, paso 12
	call enciende_hoyos		;a5f1   ; enciende_hoyos: Una lista
	ret			;a5f4
enciende_nuevos:		; Los de esta vuelta
	ld ix,0ccbbh		;a5f5   ; 0xCCBB hoyos que cambian en esta vuelta
enciende_hoyos:		; Una lista: el sonido y la luz de cada uno
	ld a,(ix+000h)		;a5f9   ; +0x00 clase (0xFF: se acabo), X, Y
	cp 0ffh		;a5fc
	ret z			;a5fe
	call 04b26h		;a5ff
	add a,a			;a602
	ld hl,0a63ch		;a603   ; 0xA63C tabla FIG_HOYO_LUZ
	add a,l			;a606   ; HL + A
	ld l,a			;a607
	jr nc,L_A60B		;a608   ; sin pasar de pagina
	inc h			;a60a
L_A60B:
	ld d,(hl)			;a60b
	ld a,d			;a60c
	cp 0ffh		;a60d   ; color 2: tachado
	jr z,enciende_hoyos_salta		;a60f   ; enciende_hoyos_salta: Este no
	inc hl			;a611
	ld a,(hl)			;a612
	ld l,a			;a613
	ld h,000h		;a614
	inc ix		;a616
	ld e,(ix+000h)		;a618   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a61b
	ld c,(ix+000h)		;a61d   ; +0x00 clase (0xFF: se acabo), X, Y
	inc ix		;a620
	ld b,000h		;a622
	push hl			;a624
	push de			;a625
	push bc			;a626
	call 0484fh		;a627   ; en la pagina que se ve
	pop bc			;a62a
	pop de			;a62b
	pop hl			;a62c
	ld b,001h		;a62d   ; y en la limpia
	call 0484fh		;a62f
	jr enciende_hoyos		;a632   ; enciende_hoyos: Una lista
enciende_hoyos_salta:		; Este no
	inc ix		;a634
	inc ix		;a636
	inc ix		;a638
	jr enciende_hoyos		;a63a   ; enciende_hoyos: Una lista

; ----------------------------------------------------------------------
; DATOS FIG_HOYO_LUZ: Los hoyos encendidos: naranja, azul y 0xFF
;   0xa63c..0xa641  (5 bytes)
DATA_FIG_HOYO_LUZ:
	defb 030h,0e0h	; a63c
	defb 03ch,0e0h	; a63e
	defb 0ffh	; a640

; ----------------------------------------------------------------------
; DATOS SOBRA_B1: Relleno hasta el final del banco: tramos de bytes sueltos y
;   de 0xFF que no lee nadie
;   0xa641..0xc000  (6591 bytes)
DATA_SOBRA_B1:
	defb 0fah,01ch,0b5h,032h,0cdh,081h,090h,000h,004h,0c0h,048h,083h,012h,000h,000h,024h,011h,021h,00ch,000h,020h,012h,051h,000h,000h,031h,0a2h,000h,004h,000h,008h,000h	; a641  ...2......H....$.!.. .Q..1......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,005h,000h,008h,002h,000h,000h,000h,080h,000h,001h,000h,000h,010h,021h,000h,000h,004h,000h,000h,000h,0adh	; a661  ........................!.......
	defb 020h,088h,095h,016h,049h,026h,061h,031h,010h,080h,089h,030h,081h,010h,004h,009h,098h,041h,025h,020h,001h,002h,012h,040h,004h,040h,062h,000h,001h,010h,010h,000h	; a681   ...I&a1...0.....A% ...@.@b.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,001h,0c0h,000h,000h,000h,000h,002h,000h,000h,0f7h	; a6a1  ................................
	defb 016h,043h,059h,011h,090h,094h,0fch,020h,010h,001h,095h,004h,02ch,036h,011h,007h,040h,026h,091h,007h,091h,041h,026h,030h,049h,040h,045h,00ah,0a1h,000h,002h,000h	; a6c1  .CY.... ....,6..@&...A&0I@E.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,028h,004h,000h,000h,000h,040h,000h,000h,040h,000h,000h,002h,000h,000h,042h,001h,000h,000h,000h,000h,000h,000h,028h	; a6e1  .........(....@..@.....B.......(
	defb 026h,042h,090h,0abh,050h,054h,000h,020h,000h,021h,001h,001h,00ch,000h,0e0h,032h,0c0h,000h,008h,0c0h,000h,020h,010h,000h,024h,000h,000h,082h,000h,040h,010h,000h	; a701  &B..PT. .!.....2..... ..$....@..
	defb 000h,000h,000h,040h,000h,000h,000h,000h,000h,000h,000h,000h,028h,028h,080h,001h,000h,080h,010h,000h,000h,000h,000h,000h,040h,00ah,000h,080h,040h,000h,024h,029h	; a721  ...@........((..........@...@.$)
	defb 0b3h,020h,044h,08bh,006h,0aeh,020h,015h,020h,0b1h,004h,005h,004h,085h,031h,051h,084h,000h,000h,042h,020h,041h,002h,094h,041h,009h,002h,008h,040h,0a0h,00ah,000h	; a741  . D... . .....1Q...B A..A...@...
	defb 003h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,004h,001h,000h,000h,000h,001h,000h,010h,000h,000h,000h,000h,000h,000h,001h,040h,004h,000h,000h,0fbh	; a761  .........@.................@....
	defb 0d1h,014h,034h,05ah,097h,050h,000h,040h,024h,082h,002h,050h,006h,069h,001h,010h,02ah,070h,008h,060h,0b4h,080h,000h,020h,000h,041h,008h,005h,040h,001h,0a0h,000h	; a781  ..4Z.P.@$..P.i..*p.`... .A..@...
	defb 000h,000h,000h,004h,000h,000h,000h,004h,004h,020h,000h,00ch,025h,010h,000h,000h,000h,000h,040h,000h,010h,044h,000h,028h,020h,000h,040h,000h,000h,000h,001h,023h	; a7a1  ......... ..%.....@..D.( .@....#
	defb 0e4h,057h,0d3h,060h,008h,039h,0a0h,004h,002h,001h,014h,041h,04ah,021h,081h,00bh,008h,04fh,082h,090h,020h,026h,000h,0a4h,002h,04ch,002h,089h,014h,010h,000h,000h	; a7c1  .W.`.9.....AJ!...O.. &...L......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,080h,000h,040h,002h,002h,020h,001h,000h,080h,000h,000h,000h,000h,000h,030h,050h,010h,010h,000h,000h,080h,080h,0ffh	; a7e1  ...........@.. ........0P.......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0a1h	; a801  ................................
	defb 008h,00ah,008h,080h,080h,000h,002h,000h,020h,080h,080h,000h,02ah,001h,040h,000h,012h,050h,0a2h,084h,000h,0c0h,000h,000h,015h,002h,048h,008h,000h,017h,081h,0ffh	; a821  ........ ...*.@..P........H.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h	; a841  ................................
	defb 000h,018h,028h,020h,040h,090h,004h,041h,02ch,040h,004h,020h,0d4h,010h,002h,004h,081h,0a0h,081h,004h,000h,010h,002h,010h,040h,000h,00ah,000h,021h,014h,000h,0ffh	; a861  ..( @..A,@. ............@...!...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h	; a881  ...............................@
	defb 000h,002h,020h,082h,008h,000h,0b0h,0c0h,000h,007h,084h,004h,000h,020h,048h,098h,080h,0a0h,090h,01ah,000h,040h,021h,010h,09dh,008h,05ah,061h,021h,02ch,029h,0ffh	; a8a1  .. .......... H......@!...Za!,).
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; a8c1  ................................
	defb 040h,000h,000h,090h,000h,0c0h,000h,098h,001h,00dh,005h,000h,060h,010h,000h,010h,008h,006h,042h,040h,038h,000h,001h,010h,042h,02ch,0c1h,002h,042h,006h,00ah,0ffh	; a8e1  @...........`.....B@8...B,..B...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; a901  ................................
	defb 008h,000h,002h,000h,030h,000h,059h,021h,090h,0a4h,006h,025h,019h,047h,010h,004h,00ch,040h,080h,044h,080h,002h,08ah,0a0h,005h,0e3h,003h,0c0h,001h,001h,041h,0ffh	; a921  ....0.Y!...%.G...@.D..........A.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h	; a941  ...............................@
	defb 000h,012h,000h,030h,001h,004h,089h,002h,000h,000h,028h,064h,08ch,040h,008h,038h,000h,000h,000h,004h,000h,010h,001h,040h,030h,011h,0c0h,000h,011h,098h,060h,0ffh	; a961  ...0......(d.@.8.......@0.....`.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,082h	; a981  ................................
	defb 002h,008h,040h,000h,000h,010h,098h,0b5h,022h,002h,006h,096h,090h,044h,020h,010h,002h,004h,000h,040h,002h,010h,003h,000h,024h,028h,051h,012h,023h,006h,082h,0ffh	; a9a1  ..@....."....D ....@....$(Q.#...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; a9c1  ................................
	defb 000h,000h,060h,000h,000h,000h,001h,020h,008h,008h,002h,000h,0c0h,010h,062h,021h,000h,008h,005h,042h,080h,000h,000h,010h,080h,080h,000h,008h,001h,040h,040h,0fbh	; a9e1  ..`.... ......b!...B.........@@.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,020h	; aa01  ...............................
	defb 000h,000h,00ch,000h,024h,078h,080h,080h,094h,004h,002h,0d0h,081h,046h,001h,000h,004h,000h,000h,002h,0c2h,021h,000h,002h,010h,084h,022h,000h,0b0h,0a8h,000h,0ffh	; aa21  ....$x.......F.......!....".....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h	; aa41  ................................
	defb 008h,00ch,080h,090h,000h,0a0h,025h,000h,010h,080h,000h,010h,000h,011h,008h,000h,040h,082h,001h,020h,000h,004h,080h,020h,004h,000h,041h,000h,005h,001h,010h,0ffh	; aa61  ......%.........@.. ... ..A.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; aa81  ................................
	defb 080h,081h,000h,000h,000h,000h,000h,081h,030h,009h,040h,000h,04ch,081h,020h,006h,080h,044h,000h,021h,000h,026h,061h,000h,082h,001h,080h,028h,009h,081h,075h,0ffh	; aaa1  ........0.@.L. ..D.!.&a....(..u.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; aac1  ................................
	defb 002h,000h,001h,040h,004h,020h,002h,00bh,041h,020h,049h,009h,0c0h,080h,044h,019h,041h,000h,000h,000h,010h,010h,014h,000h,092h,078h,002h,000h,031h,000h,080h,0ffh	; aae1  ...@. ..A I...D.A........x..1...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,020h	; ab01  ...............................
	defb 008h,010h,080h,000h,022h,04ah,000h,090h,002h,012h,004h,008h,006h,002h,024h,000h,002h,000h,080h,028h,000h,000h,000h,010h,040h,006h,001h,001h,000h,040h,024h,0ffh	; ab21  ...."J........$....(....@....@$.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; ab41  ................................
	defb 000h,000h,000h,080h,008h,090h,042h,001h,0a0h,080h,0d3h,072h,01dh,088h,020h,010h,001h,000h,044h,00ch,0c2h,002h,030h,000h,001h,0b2h,001h,001h,080h,018h,000h,0ffh	; ab61  ......B....r.. ...D...0.........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,028h	; ab81  ...............................(
	defb 088h,000h,000h,030h,000h,000h,004h,042h,000h,001h,030h,000h,065h,028h,001h,010h,000h,000h,009h,000h,008h,000h,001h,020h,000h,080h,0e1h,048h,040h,008h,048h,0ffh	; aba1  ...0...B..0.e(......... ...H@.H.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,010h	; abc1  ................................
	defb 030h,050h,080h,050h,000h,000h,000h,000h,000h,010h,0a0h,050h,044h,026h,014h,001h,0a0h,000h,000h,014h,020h,003h,024h,000h,003h,020h,080h,000h,004h,000h,042h,0f7h	; abe1  0P.P.......PD&...... .$.. ....B.
	defb 0ffh,0d7h,0efh,0e7h,03fh,0efh,0fdh,0f5h,046h,0a1h,0dbh,07eh,0c7h,02eh,0a3h,0ffh,059h,0ffh,0efh,0edh,0fdh,07dh,03fh,06bh,0bch,04fh,0ffh,0f6h,08fh,096h,0f9h,000h	; ac01  ....?...F..~....Y....}?k.O......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; ac21  .................... ...........
	defb 0ffh,0d6h,0ffh,0bch,0f3h,07fh,0ffh,0ffh,069h,0fdh,0afh,07eh,0bfh,065h,0f7h,0ffh,0efh,0feh,07fh,0efh,0fch,0f7h,0f7h,07fh,0b8h,0edh,0f7h,0e6h,07eh,08bh,0feh,000h	; ac41  ........i..~.e..............~...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,0fch	; ac61  ................................
	defb 0e5h,0fdh,07eh,0ffh,0ffh,03fh,0eeh,0bfh,05bh,0dbh,0f3h,07eh,055h,03bh,07bh,0ffh,0ffh,07bh,0ffh,0dfh,07fh,0ffh,0f7h,0fbh,0d7h,0ebh,0f0h,0ffh,0ffh,075h,0f9h,000h	; ac81  ..~..?..[..~U.{..{...........u..
	defb 000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f3h	; aca1  . ..............................
	defb 0cfh,06fh,0ffh,0deh,0ffh,0bfh,0feh,0c8h,0feh,0fbh,0bfh,03eh,0f7h,0f5h,05bh,07fh,0fbh,03ah,0efh,03fh,0f9h,0ffh,0bfh,07fh,0b7h,0deh,0ddh,05bh,0f1h,0cbh,0f9h,000h	; acc1  .o.........>..[..:.?.......[....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,06fh	; ace1  ...............................o
	defb 0ffh,0fbh,0dbh,0ffh,0ffh,0f5h,0ffh,0b9h,0fch,0cdh,0aeh,0fbh,0fbh,05ch,035h,0f6h,05fh,07fh,0f3h,05eh,0f7h,07eh,03fh,09ch,017h,068h,07fh,0c9h,0ech,05eh,04bh,000h	; ad01  .............\5._..^.~?..h...^K.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,0fbh	; ad21  ................................
	defb 0ffh,0bdh,0bdh,07fh,0ffh,0ffh,0ffh,076h,07eh,0adh,0a6h,03ch,0b7h,03fh,0dfh,0ffh,0fdh,0feh,0eeh,0edh,0ffh,0e7h,0f5h,0dfh,03eh,0ddh,09bh,077h,0ffh,0fch,0f7h,000h	; ad41  .......v~..<.?..........>..w....
	defb 000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0dbh	; ad61  ..... ..........................
	defb 0efh,0ffh,0f7h,0ffh,0fah,0ffh,07fh,0ffh,0cfh,0ech,0fdh,0b6h,0f7h,07fh,07fh,0feh,0b7h,0fbh,0ffh,037h,0ebh,0ffh,0ffh,0f7h,0ffh,0beh,0dbh,08fh,056h,0ffh,0bbh,000h	; ad81  ...................7........V...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh	; ada1  ................................
	defb 0eeh,07fh,07bh,0f9h,0ffh,0efh,0fbh,0f7h,05fh,0ffh,0dfh,05eh,0d7h,05bh,077h,0fbh,0ffh,0ffh,0ffh,07eh,0f6h,0deh,0bfh,0f6h,0f7h,06fh,0fdh,0aeh,0efh,0d0h,06bh,000h	; adc1  ..{....._..^.[w....~.....o....k.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,040h,000h,000h,000h,0fdh	; ade1  ...........................@....
	defb 0ffh,0e2h,0feh,0dfh,0efh,0fdh,0dfh,0fdh,053h,0fah,07fh,07fh,0cbh,06bh,0bfh,0fch,0dfh,07fh,076h,0e7h,037h,0f5h,0efh,0ffh,0f9h,07eh,0efh,05fh,0f6h,096h,0feh,000h	; ae01  ........S....k....v.7....~._....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fbh	; ae21  ................................
	defb 0ffh,0f6h,0ffh,0ffh,0ffh,0efh,0ffh,0efh,0eeh,048h,0e3h,0eeh,09fh,0cbh,0d1h,0dfh,0d7h,09bh,0efh,0c3h,076h,0bah,07fh,0cbh,0afh,07fh,0f9h,0a7h,0bfh,0f7h,0e5h,000h	; ae41  .........H..........v...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,0fdh	; ae61  ................................
	defb 0ffh,0feh,0efh,0ffh,0bbh,0bfh,0ffh,0f9h,043h,0abh,07fh,0fdh,0bdh,0cbh,06fh,05fh,0f3h,07fh,0ffh,07fh,0fdh,0ffh,09eh,0efh,0dah,0fdh,0beh,0eeh,04fh,087h,0bfh,000h	; ae81  ........C.....o_............O...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; aea1  ................................
	defb 0ffh,0ffh,0ffh,07fh,0efh,0bbh,0ffh,043h,03dh,0ffh,07dh,0f7h,0aeh,0efh,0ddh,0bdh,0dfh,0fdh,0bfh,0efh,0deh,0efh,0fdh,0ddh,0b3h,0f5h,0c5h,0ffh,0ffh,0f7h,0ddh,000h	; aec1  .......C=.}.....................
	defb 000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,044h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,0ddh	; aee1  ...........D....................
	defb 0ffh,0fdh,0ffh,0f7h,0feh,0fch,0f7h,0ffh,0d9h,03dh,0aeh,0fdh,07fh,0efh,07bh,0dfh,0ffh,07fh,0ffh,07ah,0bbh,06bh,0ddh,0feh,04ah,0abh,07ch,0cdh,05fh,0ddh,0d2h,000h	; af01  .........=....{....z.k..J.|._...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,0dbh	; af21  ................................
	defb 0f9h,0efh,0ffh,05dh,0bfh,0ffh,0d7h,0ffh,072h,0bfh,039h,0cfh,03fh,07ch,0f3h,0b4h,0ffh,03dh,0ffh,0cfh,04fh,0f9h,0f7h,0bch,03eh,0f7h,0dbh,09bh,0abh,0e2h,03ah,000h	; af41  ...]....r.9.?|...=..O...>.....:.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; af61  .............. .................
	defb 0ffh,0ffh,0ffh,057h,0ffh,0bfh,0efh,07fh,08dh,0ffh,0fdh,0feh,0dfh,0f2h,0dfh,0fbh,0fbh,0ffh,07bh,07fh,0ffh,063h,0dfh,01dh,0bbh,0f6h,07fh,0bfh,027h,09ah,06ch,000h	; af81  ...W..............{..c......'.l.
	defb 000h,000h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,07fh	; afa1  ..@.............................
	defb 0fdh,0fbh,0f5h,0a7h,0fbh,0ffh,0ffh,0dfh,0ffh,0fbh,07ah,0f5h,0f9h,0feh,0eah,0ffh,0ffh,0efh,0beh,0f3h,0f7h,0f7h,0d6h,0f6h,0dbh,01fh,0deh,0feh,0bch,0ffh,0feh,000h	; afc1  ..........z.....................
	defb 000h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,080h,000h,0ffh	; afe1  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh,0feh,0fdh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0bfh,0ffh,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,075h	; b001  ...............................u
	defb 0b4h,013h,0b5h,0f1h,0bbh,07bh,0fdh,0fah,02bh,0f6h,0d7h,0cbh,0a7h,07fh,0feh,03fh,0f9h,0bch,0f1h,05fh,0aeh,0cch,03bh,0ddh,09fh,0bfh,07fh,0fdh,0aeh,07eh,08fh,0ffh	; b021  .....{..+......?..._.........~..
	defb 0ffh,0ffh,07fh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0f7h,0ffh,0ffh,0bfh,0efh,0ffh,0ffh,0ffh,0ffh,0dbh,0ffh,0f7h,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,07fh,0ffh,0ffh,0efh,0e6h	; b041  ................................
	defb 05bh,0b1h,09ch,09fh,018h,0b6h,0ebh,0b7h,05fh,0ebh,0b9h,0d3h,0a9h,09fh,0b3h,0fdh,0fch,077h,0ffh,07fh,069h,0a4h,076h,043h,096h,0e6h,0f9h,076h,0e3h,0f7h,077h,0ffh	; b061  [......._........w..i.vC...v..w.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,0ffh,0feh,0ffh,0cfh,0ffh,0deh,0ffh,0ffh,0bfh,0ffh,0f9h,0fbh,0ffh,0ffh,0fbh,0dfh,0fch,0fdh,0fdh,0ffh,0ffh,0ffh,023h	; b081  ...............................#
	defb 03fh,056h,062h,058h,031h,0b7h,0fbh,0ebh,0e8h,0f3h,0f9h,0bbh,0e1h,0deh,06fh,0aeh,0ffh,0f4h,0bah,09eh,067h,05fh,0fah,0feh,0e7h,066h,0beh,07fh,0e5h,0f7h,07dh,0ffh	; b0a1  ?VbX1.........o.....g_...f....}.
	defb 0ffh,0ffh,0ffh,0f7h,0bfh,0efh,0ffh,0ddh,0f7h,0bbh,0ffh,0ffh,0dfh,0ffh,09fh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,07fh,07fh,0f5h,0f7h,0ffh,0ffh,0bfh,0b5h,0ffh,07fh,0f6h	; b0c1  ................................
	defb 0bfh,0f6h,0fch,091h,0b2h,0b8h,077h,0beh,0abh,066h,09ch,0ddh,04eh,0d9h,07ch,07bh,06bh,06dh,0d4h,09eh,0ffh,03fh,07ch,0dah,0dbh,0f4h,0e5h,0bbh,0c1h,0ffh,09dh,0ffh	; b0e1  ......w..f..N.|{km...?|.........
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0b7h,0fdh,0b7h,0e7h,0ffh,0f3h,0bfh,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0b7h,09eh	; b101  ................................
	defb 0ebh,065h,0fbh,0c6h,0bah,0beh,0d1h,09ch,0dbh,0feh,08dh,076h,0deh,0e9h,0c7h,03fh,0abh,0f2h,06eh,054h,047h,0fbh,0dfh,0f5h,076h,0b7h,0cfh,0f7h,03fh,0fch,0ffh,0ffh	; b121  .e.........v...?..nTG...v...?...
	defb 0ffh,0ffh,0bfh,0fdh,0ffh,0f7h,0ffh,0ffh,0ffh,0feh,0cbh,0feh,0f7h,077h,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0f7h,0fbh,0f7h,0f7h,0f7h,0ffh,0f7h,0feh,0ffh,0ffh,0ffh,0d6h	; b141  .............w..................
	defb 0e2h,095h,03fh,0e5h,0ach,07fh,06ch,0f7h,0dfh,0f4h,067h,07ch,0fdh,04fh,05fh,02eh,0deh,0deh,0feh,06dh,00fh,01fh,0ddh,0ffh,0f7h,0bdh,0e9h,0fah,0b6h,07eh,033h,0ffh	; b161  ..?...l...g|.O_....m.........~3.
	defb 0fbh,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0bfh,0fdh,0fdh,07fh,07fh,0f7h,0e7h,0ffh,0ffh,0ffh,07eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0dbh,06fh,0efh,0fdh,0ffh,0ffh,0b0h	; b181  .................~........o.....
	defb 056h,072h,09bh,0e7h,0afh,0dfh,0a5h,0afh,06fh,0cdh,07dh,051h,05dh,0cch,066h,0f5h,02fh,034h,0d4h,07fh,0ffh,0bch,0fbh,0d6h,0f9h,03eh,0dfh,054h,035h,01fh,0fbh,0ffh	; b1a1  Vr......o.}Q].f./4.......>.T5...
	defb 0efh,0ffh,0ffh,0dfh,0ffh,0feh,0ffh,0ffh,0ffh,02fh,0bfh,0ffh,0f4h,0efh,0dfh,0fdh,0ffh,0ffh,0dfh,0dfh,0ffh,0dfh,0f7h,0fbh,0fdh,0fdh,0efh,0ffh,0ffh,0ffh,0d7h,027h	; b1c1  ........./.....................'
	defb 0c9h,0efh,0cfh,03eh,0c8h,0c5h,0bdh,00bh,0f9h,0bfh,09dh,0f5h,048h,0feh,09ch,0e7h,003h,031h,0c8h,0eeh,0ebh,067h,0c6h,0fbh,0bah,082h,01eh,06eh,0afh,0efh,09ah,0ffh	; b1e1  ...>........H....1...g.....n....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0fdh,0ffh,0dfh,0ffh,0fbh,0dfh,0fbh,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh,0efh,0f7h,03fh,0ffh,0feh,0efh,0ffh,0ffh,0ffh,0ffh,0aah	; b201  .......................?........
	defb 0c8h,049h,054h,0f2h,04eh,0f1h,0ffh,0ffh,0bbh,0afh,073h,0ddh,0f9h,0fch,0bdh,07eh,0d7h,037h,0dbh,0dbh,0f5h,0d6h,0c3h,070h,07eh,0eeh,0fbh,0b3h,0d7h,0cfh,0dfh,0bfh	; b221  .IT.N.....s....~.7.....p~.......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0dfh,0ffh,0ffh,0dfh,0feh,0fdh,0bfh,0dfh,0f9h,0feh,0ffh,0ffh,0ffh,0ffh,0f7h,0ffh,0ffh,0f7h,0ffh,0dfh,0ffh,0ffh,0ffh,0ffh,0fdh,039h	; b241  ...............................9
	defb 0dah,0f2h,0f6h,0fbh,0f5h,065h,03fh,0e7h,06eh,070h,07ch,0b7h,07bh,08fh,0dch,052h,0ebh,0b7h,0b6h,0edh,089h,08bh,033h,0c6h,04dh,0eah,01dh,0f7h,0c6h,01fh,077h,0ffh	; b261  .....e?.np|.{..R......3.M.....w.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ddh,0ffh,0fdh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0afh,0dfh,0ffh,0ffh,0f7h,05fh,0bfh,0dfh,0ffh,0ffh,0ffh,0ffh,0d1h	; b281  ........................_.......
	defb 02ah,05fh,03fh,0e7h,00fh,0f7h,08fh,051h,09bh,05eh,075h,07eh,022h,0a9h,0e7h,0d3h,0b0h,0e6h,0d4h,04bh,077h,0f6h,05eh,06eh,0efh,0a8h,0f5h,0bah,07fh,077h,03fh,0ffh	; b2a1  *_?....Q.^u~"......Kw.^n.....w?.
	defb 0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0f7h,0dfh,0bfh,0ffh,0ffh,0fdh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh,0feh,0ffh,047h	; b2c1  ...............................G
	defb 06fh,056h,002h,070h,043h,09eh,0cah,008h,078h,0e9h,02ch,074h,021h,0cfh,065h,0ebh,0c8h,05ch,0dbh,0ceh,06eh,023h,0a1h,02fh,0afh,0e7h,0fch,05fh,0cdh,0f7h,0afh,0ffh	; b2e1  oV.pC...x.,t!.e..\..n#./..._....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fah,0fdh,0ffh,0ffh,03fh,0fdh,0f5h,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0feh,0e9h	; b301  ...........?....................
	defb 09fh,0bfh,074h,0c2h,0deh,022h,0a6h,043h,088h,0ceh,0f6h,07dh,0bbh,0f3h,0f7h,0fah,0fbh,0efh,06fh,0bfh,0cfh,0f2h,03eh,0b7h,0dch,0ffh,0bfh,09fh,07dh,0b7h,0f7h,0ffh	; b321  ..t..".C...}......o...>.....}...
	defb 0ffh,0ffh,0ffh,0dfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,0fch,0abh,0ffh,0ffh,0f7h,0ffh,0ffh,0ffh,0ffh,09fh,0ffh,0ffh,0dfh,0ffh,0ffh,03fh,0ffh,0ffh,0ffh,0feh	; b341  ...........................?....
	defb 0eah,016h,0d3h,0d7h,057h,056h,099h,03fh,0bbh,03fh,0b2h,0bdh,01bh,0efh,065h,040h,009h,071h,09dh,0e8h,06ch,0b9h,0c8h,0b4h,0e7h,0bbh,0fbh,0b3h,0f9h,0dbh,0dbh,0ffh	; b361  ....WV.?.?....e@.q..l...........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0feh,0fdh,0ffh,0ffh,0ffh,0ffh,0deh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,0ffh,0ffh,0d7h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c2h	; b381  ................................
	defb 0aah,059h,069h,0f3h,04dh,0b1h,059h,0dfh,0eah,0cbh,0b6h,0fdh,09ah,05dh,0a9h,04bh,072h,0fdh,0fdh,0fdh,0eah,07eh,027h,0bfh,0efh,0bbh,0beh,0b6h,0feh,096h,09bh,0ffh	; b3a1  .Yi.M.Y......].Kr....~'.........
	defb 0ffh,0ffh,0ffh,0f6h,0ffh,0beh,0ffh,0ffh,0efh,0ffh,0ffh,0fdh,05fh,0dfh,0ffh,0ffh,0feh,0ddh,0ffh,0ffh,0f5h,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,089h	; b3c1  ............_...................
	defb 027h,0e7h,0bfh,0e8h,053h,0fah,0c6h,0d6h,0bbh,0c3h,0d6h,036h,0fdh,0c7h,04dh,00fh,04ah,0f5h,04fh,0fbh,08ch,0bfh,0b1h,07ah,036h,0fch,0f5h,0f5h,0b8h,0beh,0fbh,070h	; b3e1  '...S......6..M.J.O....z6......p
	defb 00ch,026h,0c0h,013h,041h,040h,012h,000h,003h,000h,041h,016h,041h,094h,0c2h,00ah,020h,00ch,000h,084h,000h,021h,000h,008h,012h,000h,004h,040h,000h,002h,000h,000h	; b401  .&..A@....A.A... ....!.....@....
	defb 000h,010h,000h,008h,000h,009h,080h,00ah,004h,080h,000h,002h,000h,000h,002h,000h,000h,000h,010h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,080h,000h,044h	; b421  ...............................D
	defb 065h,018h,00ah,004h,092h,082h,0d1h,010h,050h,060h,028h,010h,00bh,002h,080h,030h,000h,019h,000h,006h,000h,010h,0c0h,010h,009h,082h,009h,068h,025h,040h,000h,000h	; b441  e.......P`(....0...........h%@..
	defb 000h,000h,000h,000h,000h,000h,000h,001h,0a0h,000h,002h,020h,040h,000h,002h,000h,000h,000h,000h,020h,000h,000h,000h,010h,008h,000h,040h,010h,000h,040h,004h,002h	; b461  ........... @...... ......@..@..
	defb 000h,06bh,003h,032h,080h,0a6h,094h,001h,008h,042h,080h,030h,003h,010h,080h,090h,082h,08bh,080h,01ch,042h,049h,084h,009h,060h,001h,00ah,020h,018h,020h,0b8h,000h	; b481  .k.2.....B.0........BI..`.. . ..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,040h,004h,000h,003h,000h,000h,000h,080h,040h,000h,004h,000h,010h,008h,000h,000h,040h,080h,080h,000h,010h,082h	; b4a1  ..........@.......@.......@.....
	defb 042h,0a2h,082h,02dh,01eh,0c4h,09bh,020h,004h,001h,010h,0a8h,041h,000h,004h,013h,041h,001h,04dh,0eah,02ch,001h,010h,090h,004h,011h,054h,043h,090h,020h,0a0h,000h	; b4c1  B..-... ....A...A.M.,.....TC. ..
	defb 000h,000h,000h,000h,040h,000h,002h,048h,000h,020h,062h,000h,000h,010h,010h,000h,000h,000h,000h,000h,000h,000h,004h,008h,040h,000h,014h,041h,000h,002h,000h,04dh	; b4e1  ....@..H. b.............@..A...M
	defb 0c6h,0bah,00ah,003h,008h,08ch,0a5h,010h,000h,012h,002h,084h,089h,002h,000h,084h,042h,018h,049h,0f3h,000h,001h,005h,000h,008h,018h,001h,041h,008h,008h,040h,002h	; b501  ................B.I........A..@.
	defb 000h,000h,000h,000h,010h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,015h,000h,000h,000h,040h,000h,000h,000h,000h,081h,000h,001h,088h,000h,080h,000h,028h	; b521  ...................@...........(
	defb 008h,08ch,030h,090h,021h,004h,005h,030h,011h,0e0h,060h,006h,003h,000h,018h,031h,051h,08eh,010h,023h,009h,013h,000h,000h,024h,022h,093h,010h,001h,0e0h,020h,000h	; b541  ..0.!..0..`....1Q..#....$".... .
	defb 000h,008h,000h,000h,000h,000h,000h,018h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,080h,020h,000h,082h,004h,000h,000h,020h	; b561  ......................... .....
	defb 056h,00ah,009h,068h,066h,015h,0c4h,032h,080h,000h,002h,040h,040h,019h,000h,088h,000h,000h,030h,048h,020h,080h,008h,002h,091h,040h,00fh,08ah,0a1h,002h,020h,000h	; b581  V..hf..2...@@.....0H ....@.... .
	defb 000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,004h,000h,008h,091h,000h,004h,000h,000h,000h,010h,000h,000h,000h,062h,000h,000h,000h,001h,000h,000h,020h,011h	; b5a1  ......@................b...... .
	defb 0c8h,030h,08dh,0e5h,0c6h,002h,054h,000h,012h,040h,082h,0c0h,004h,020h,02ch,012h,028h,02fh,061h,031h,070h,003h,058h,002h,000h,001h,016h,044h,090h,00fh,00ch,000h	; b5c1  .0....T..@... ,.(/a1p.X....D....
	defb 008h,000h,000h,000h,000h,000h,000h,000h,030h,000h,000h,000h,000h,008h,040h,000h,000h,000h,000h,000h,000h,000h,010h,008h,000h,000h,000h,082h,040h,000h,000h,008h	; b5e1  ........0.....@.............@...
	defb 0c9h,000h,013h,080h,02bh,0d1h,004h,080h,004h,010h,028h,001h,000h,010h,084h,019h,008h,000h,000h,000h,002h,042h,014h,029h,002h,001h,008h,004h,008h,041h,000h,000h	; b601  ....+.....(..........B.).....A..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,000h,008h,010h,020h,000h,000h,000h,000h,000h,000h,000h,004h,002h,008h,020h,000h,004h,000h,000h,004h,000h,0a0h	; b621  ........ .... .......... .......
	defb 091h,045h,080h,0e9h,037h,021h,095h,02ch,001h,028h,008h,040h,003h,028h,000h,08ch,001h,0deh,000h,090h,031h,008h,010h,092h,00ah,010h,005h,009h,001h,020h,080h,000h	; b641  .E..7!.,.(.@.(......1........ ..
	defb 020h,000h,000h,000h,000h,000h,000h,000h,002h,040h,000h,000h,004h,026h,000h,000h,000h,000h,000h,000h,000h,000h,020h,010h,000h,001h,000h,080h,000h,000h,000h,098h	; b661   ........@...&........ .........
	defb 082h,028h,032h,0a0h,012h,098h,0c3h,040h,010h,008h,01ah,012h,020h,0cch,000h,08fh,011h,095h,046h,010h,034h,004h,028h,044h,000h,041h,000h,084h,000h,040h,080h,000h	; b681  .(2....@.... .....F.4.(D.A...@..
	defb 000h,000h,000h,000h,004h,000h,000h,000h,022h,000h,000h,000h,020h,000h,020h,000h,000h,000h,000h,080h,000h,004h,000h,040h,000h,000h,040h,000h,000h,000h,000h,057h	; b6a1  ........"... . ........@..@....W
	defb 0feh,029h,022h,0f1h,001h,041h,020h,06ch,040h,043h,084h,009h,031h,001h,022h,022h,023h,000h,04bh,041h,085h,002h,0c0h,00eh,080h,0c2h,001h,005h,066h,090h,010h,000h	; b6c1  .)"..A l@C..1.""#.KA........f...
	defb 008h,000h,010h,000h,000h,000h,002h,000h,000h,080h,011h,040h,000h,004h,080h,000h,001h,040h,000h,0a0h,000h,000h,008h,002h,001h,000h,008h,000h,020h,000h,000h,001h	; b6e1  ...........@.....@.......... ...
	defb 033h,0b8h,092h,069h,0d5h,004h,001h,011h,060h,000h,00ah,0a0h,003h,002h,00ah,087h,009h,080h,0d2h,022h,030h,000h,084h,090h,094h,000h,012h,020h,0c2h,008h,000h,000h	; b701  3..i....`.........."0...... ....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,002h,000h,000h,000h,000h,000h,000h,000h,0c0h,020h,021h,000h,002h,088h,000h,000h,000h,000h,000h,000h,090h	; b721  .................... !..........
	defb 004h,008h,003h,000h,071h,091h,085h,025h,000h,040h,000h,000h,000h,008h,0a0h,006h,0d9h,00dh,040h,026h,084h,082h,060h,080h,000h,00eh,028h,004h,040h,00ch,0b1h,000h	; b741  ....q..%.@........@&..`...(.@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,016h,001h,048h,000h,028h,000h,000h,000h,000h,000h,0a0h,008h,000h,008h,000h,080h,068h,010h,000h,000h,000h,000h,020h,019h	; b761  ..........H.(...........h..... .
	defb 0e4h,05ch,09ah,0c3h,011h,096h,040h,000h,024h,008h,00ch,000h,041h,002h,080h,000h,0e4h,049h,020h,042h,080h,042h,012h,090h,006h,041h,094h,020h,000h,0a8h,091h,020h	; b781  .\....@.$...A....I B.B...A. ...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,020h,0b0h,020h,044h,010h,000h,050h,008h,000h,000h,000h,000h,020h,010h,000h,008h,041h,000h,040h,000h,000h,050h	; b7a1  .......... . D..P..... ...A.@..P
	defb 005h,0aeh,028h,006h,024h,027h,0b8h,001h,062h,004h,022h,010h,081h,020h,002h,0c0h,048h,080h,048h,025h,020h,080h,082h,020h,089h,000h,0a0h,0e8h,0c0h,006h,000h,000h	; b7c1  ..(.$'..b.".. ..H.H% .. ........
	defb 000h,000h,000h,000h,000h,000h,000h,001h,089h,041h,000h,000h,000h,008h,021h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,010h,000h,000h,000h,080h,000h,0ffh	; b7e1  .........A....!........@........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,004h	; b801  ................................
	defb 000h,004h,000h,002h,040h,005h,000h,009h,091h,000h,000h,061h,095h,080h,000h,038h,000h,010h,000h,084h,02ch,020h,044h,060h,000h,08ah,022h,080h,000h,068h,091h,0ffh	; b821  ....@......a...8...., D`.."..h..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h	; b841  ................................
	defb 010h,041h,020h,000h,000h,001h,002h,082h,000h,000h,010h,004h,048h,000h,048h,004h,002h,083h,041h,00ch,040h,002h,00ah,022h,091h,059h,006h,080h,026h,030h,050h,0ffh	; b861  .A .........H.H...A.@..".Y..&0P.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,004h	; b881  ................................
	defb 040h,004h,000h,040h,040h,000h,00bh,003h,005h,010h,060h,025h,004h,08ch,000h,080h,000h,000h,004h,000h,040h,0b2h,021h,001h,09ch,082h,091h,000h,082h,090h,012h,0ffh	; b8a1  @..@@.....`%........@.!.........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; b8c1  ................................
	defb 000h,000h,020h,000h,008h,010h,000h,005h,000h,040h,080h,000h,086h,012h,030h,080h,000h,001h,000h,0c0h,040h,020h,040h,002h,000h,024h,000h,000h,080h,080h,028h,0ffh	; b8e1  .. ......@....0.....@ @..$....(.
	defb 0ffh,0ffh,0ffh,0ffh,0bfh,0ffh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,010h	; b901  ................................
	defb 018h,000h,043h,000h,000h,000h,020h,00ch,080h,002h,04bh,020h,0c0h,00eh,068h,0b8h,000h,0c0h,040h,008h,004h,00ah,00ah,021h,000h,01eh,000h,082h,000h,000h,000h,0ffh	; b921  ..C... ...K ..h...@....!........
	defb 0ffh,0ffh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; b941  ................................
	defb 050h,002h,001h,000h,048h,084h,000h,0b2h,000h,04ah,020h,010h,089h,050h,0a8h,080h,010h,000h,000h,000h,081h,040h,001h,084h,004h,040h,000h,009h,0cch,02ah,020h,0ffh	; b961  P...H....J ..P.......@...@...* .
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h	; b981  ...............................@
	defb 040h,010h,010h,081h,000h,011h,004h,040h,020h,086h,000h,001h,0eah,08ah,010h,000h,084h,094h,000h,007h,010h,026h,003h,0c0h,01ah,040h,048h,04eh,000h,008h,008h,0ffh	; b9a1  @......@ ............&...@HN....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; b9c1  ................................
	defb 000h,040h,050h,004h,000h,002h,010h,044h,011h,000h,008h,090h,03ah,007h,044h,081h,000h,010h,080h,000h,010h,038h,042h,010h,028h,01ah,040h,040h,00ch,018h,0c2h,0ffh	; b9e1  .@P....D....:.D......8B.(.@@....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h	; ba01  ................................
	defb 000h,000h,021h,000h,085h,0a0h,082h,085h,024h,05ch,000h,050h,000h,000h,014h,000h,001h,028h,003h,050h,006h,010h,008h,084h,048h,00ch,005h,000h,048h,004h,0a4h,0ffh	; ba21  ..!.....$\.P.....(.P....H...H...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0ffh,0ffh,0ffh,0ffh,0ffh,010h	; ba41  ................................
	defb 010h,040h,000h,000h,000h,000h,000h,001h,00ah,041h,008h,0a3h,000h,010h,008h,00ch,000h,006h,090h,001h,00ah,022h,080h,00ah,000h,001h,010h,002h,0a0h,021h,000h,0ffh	; ba61  .@.......A...........".......!..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,004h	; ba81  ................................
	defb 000h,002h,002h,004h,000h,00eh,081h,001h,009h,082h,008h,082h,0c8h,000h,020h,040h,021h,080h,000h,000h,000h,014h,000h,002h,080h,000h,064h,034h,006h,024h,0c9h,0ffh	; baa1  .............. @!.........d4.$..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,020h	; bac1  ...............................
	defb 040h,008h,000h,004h,000h,044h,000h,000h,040h,047h,0d0h,000h,042h,000h,008h,000h,008h,014h,0c8h,040h,001h,016h,001h,000h,000h,06ah,000h,000h,061h,011h,000h,0ffh	; bae1  @....D..@G..B......@.....j..a...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,02bh	; bb01  ...............................+
	defb 040h,008h,044h,000h,000h,000h,080h,000h,010h,042h,000h,006h,0a8h,0a2h,033h,042h,002h,010h,001h,024h,0a4h,0e0h,021h,000h,053h,058h,0b3h,000h,080h,08bh,002h,0ffh	; bb21  @.D......B....3B...$..!.SX......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,090h	; bb41  ................................
	defb 000h,080h,000h,008h,001h,038h,080h,001h,000h,008h,011h,001h,012h,020h,040h,000h,020h,008h,020h,020h,004h,004h,004h,040h,0a3h,008h,00ah,094h,083h,002h,010h,0ffh	; bb61  .....8....... @. .  ...@........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; bb81  ................................
	defb 001h,000h,000h,000h,000h,080h,002h,000h,0a0h,001h,000h,010h,030h,001h,044h,030h,000h,004h,000h,000h,010h,061h,010h,000h,009h,00ch,042h,000h,026h,088h,020h,0ffh	; bba1  ............0.D0.....a....B.&. .
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,004h	; bbc1  ................................
	defb 080h,080h,00bh,008h,000h,010h,080h,003h,000h,004h,020h,021h,048h,008h,020h,004h,050h,008h,002h,038h,000h,002h,004h,041h,000h,010h,005h,031h,002h,004h,008h,0ffh	; bbe1  .......... !H. .P..8...A...1....
	defb 0f3h,0ffh,0f5h,0efh,0dfh,0ffh,0ffh,0cfh,02dh,0bbh,0feh,07bh,0aah,0f6h,0d5h,0beh,07fh,0f9h,0deh,0f6h,0ffh,0fch,0dfh,0adh,0efh,08fh,0ebh,0dbh,034h,0fdh,03ah,000h	; bc01  ........-..{................4.:.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; bc21  ................................
	defb 0ffh,07fh,0b5h,0ffh,07fh,0ffh,0ffh,0f2h,0efh,0ebh,0fdh,0e8h,07bh,0e7h,0ebh,0feh,0ffh,0afh,07fh,086h,0fdh,0feh,0f1h,064h,0f6h,0f8h,0e7h,0fbh,07eh,041h,0bfh,000h	; bc41  ............{..........d....~A..
	defb 000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,0fdh	; bc61  ................................
	defb 0f7h,0dfh,0fdh,077h,0ffh,0ffh,0ffh,0bfh,07bh,08dh,0ffh,093h,077h,07eh,06eh,0efh,0efh,0ffh,0dbh,097h,07eh,0afh,0f7h,0feh,08ch,07fh,03fh,0ddh,078h,0efh,07fh,000h	; bc81  ...w....{...w~n.....~.....?.x...
	defb 000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0bfh	; bca1  ..... ..........................
	defb 0f7h,0dfh,0fbh,0ffh,06ch,0ffh,0bfh,0cdh,074h,05bh,0beh,07dh,0fah,070h,0ffh,0ffh,0f9h,0adh,0ffh,0bfh,0ffh,0fbh,0bfh,0bfh,0ffh,0aah,0ffh,0bfh,037h,0afh,0deh,000h	; bcc1  ....l...t[.}.p..............7...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fdh	; bce1  ................................
	defb 0f6h,0ffh,0feh,0feh,07dh,0bfh,0fdh,05fh,0deh,0e9h,0e3h,0efh,0f3h,0cdh,02eh,0fdh,0ffh,07ah,0ffh,03fh,0feh,0f6h,05dh,0e5h,0c3h,047h,0feh,0ffh,02fh,0b9h,0cfh,000h	; bd01  ....}.._.........z.?..]..G../...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,080h,000h,0f7h	; bd21  ...................... .........
	defb 0ffh,07fh,0fbh,0ffh,0ffh,0fbh,0ffh,0ffh,0fdh,0d3h,0efh,0fbh,0bfh,0ffh,0fbh,0ffh,0f9h,0ffh,0ffh,0ebh,0b7h,0ffh,0fbh,0bdh,0f3h,0efh,097h,08dh,0bfh,0cbh,0ech,000h	; bd41  ................................
	defb 000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; bd61  ................................
	defb 0fdh,0ddh,0bah,0f7h,0feh,0ffh,03fh,0ffh,0f7h,0ffh,0ffh,0ffh,0b5h,07ah,0efh,0bdh,0bfh,0bfh,0f7h,0efh,0ffh,0d7h,0f4h,0f6h,07eh,0ffh,0eeh,08bh,0aah,036h,0bdh,000h	; bd81  ......?......z..........~....6..
	defb 000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f7h	; bda1  ................................
	defb 0f7h,0fah,0e6h,0dbh,067h,07bh,0dfh,05fh,076h,0fdh,0e6h,0ffh,05fh,066h,070h,0f7h,0dbh,01dh,0dfh,0ffh,0fdh,0f9h,0fch,002h,07bh,03eh,0ech,0cbh,07fh,0ebh,0b9h,000h	; bdc1  ....g{._v..._fp.........{>......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0beh	; bde1  ................................
	defb 0ffh,0ffh,0fbh,0f7h,0ffh,07fh,0efh,033h,0deh,09bh,0cdh,0cfh,0d5h,093h,0efh,0ffh,0feh,0bch,0fbh,07fh,0ffh,0fbh,07fh,0e6h,06eh,0fah,0ebh,01dh,039h,087h,0bfh,000h	; be01  .......3................n...9...
	defb 000h,000h,000h,000h,000h,000h,000h,081h,000h,000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,008h,000h,000h,000h,000h,000h,0bdh	; be21  ................................
	defb 0eeh,0feh,0fbh,0ffh,077h,07fh,0ffh,0fbh,0ffh,0dbh,0bfh,0e7h,0d5h,0ffh,0fdh,0fbh,06fh,0ffh,0beh,07fh,0ffh,0f9h,07fh,07bh,0ffh,0b9h,0adh,0f7h,0feh,0f3h,0cfh,000h	; be41  ....w...........o......{........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh	; be61  ................................
	defb 0ffh,0efh,0fbh,0ffh,07fh,07fh,0fdh,0f3h,023h,0cfh,07eh,072h,06dh,0d1h,08eh,0dfh,0eeh,0feh,0bfh,06dh,0ffh,0ffh,0ffh,055h,0fah,0fdh,077h,0fdh,0bbh,0efh,0f6h,000h	; be81  ........#.~rm......m...U..w.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fbh	; bea1  ................................
	defb 0ffh,0fbh,0f7h,0ffh,0fdh,0f9h,07bh,039h,03fh,0f3h,0fdh,03dh,0f7h,0fdh,085h,0ffh,0bdh,0fbh,0beh,0f3h,0adh,0f7h,077h,0ddh,0c6h,07fh,07dh,0b6h,0fdh,03fh,057h,000h	; bec1  ......{9?..=..........w...}..?W.
	defb 000h,000h,000h,000h,000h,000h,000h,020h,000h,002h,000h,000h,014h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; bee1  ....... ........................
	defb 0f5h,07fh,0f3h,0f7h,0f9h,0bfh,0fdh,0f7h,0f8h,0f3h,0afh,07eh,0fbh,0ffh,0ech,0ffh,0fdh,0edh,06dh,0bbh,0feh,0f3h,07fh,084h,0a6h,0ffh,0a9h,07dh,039h,06bh,07eh,000h	; bf01  ...........~......m........}9k~.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; bf21  ................................
	defb 0beh,0feh,0ffh,0feh,0ffh,0ffh,0eah,0d9h,0cdh,0ffh,0ddh,07ch,0dfh,0ffh,0efh,0ffh,0ffh,0ffh,0fbh,0bfh,05fh,043h,0ffh,0f3h,03fh,09dh,0fdh,0feh,0fbh,03dh,0bbh,000h	; bf41  ...........|........_C..?....=..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h,000h,0fch	; bf61  ............ ...........@.......
	defb 0ffh,0ffh,0ffh,0ebh,0ffh,0feh,0bfh,0ddh,0deh,0dfh,0efh,0dfh,0fbh,0d9h,0bdh,073h,05fh,076h,0f7h,0f7h,0ffh,0feh,0feh,09fh,0ffh,0f5h,0ech,0dfh,09fh,0bfh,077h,000h	; bf81  ...............s_v............w.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,075h	; bfa1  ...............................u
	defb 097h,0dch,0ffh,0dfh,05eh,0fbh,0b7h,0f8h,0f3h,0fdh,01fh,0beh,067h,0ffh,073h,07fh,0efh,0ffh,0ffh,096h,0dbh,0ffh,08fh,0bbh,0d7h,0ffh,0ffh,0f7h,05eh,0bfh,07fh,000h	; bfc1  ....^.......g.s.............^...
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfe1  ... ............ ..............
