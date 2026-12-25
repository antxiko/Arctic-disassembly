; ==========================================================================
; Arctic - Artdink, Pony Canyon - MSX2 - MegaROM de 128 KB (bancos de 16 KB) - banco 00
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS CABECERA: "AB" e INIT = 0x4010; lo demas, ceros
;   0x4000..0x4010  (16 bytes)
DATA_CABECERA:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x4442  (1074 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
INIT:		; La BIOS entra aqui: vacia la RAM, busca las ranuras y pasa al titulo
	di			;4010   ; desde aqui no hay interrupcion hasta que el juego pone la suya
	ld a,0c9h		;4011   ; un `ret`
	ld (0fd9fh),a		;4013   ; en H.TIMI: nadie cuelga nada de la interrupcion
	ld sp,0f37fh		;4016   ; 0xF37F la pila
	ld hl,0c000h		;4019   ; 0xC000 ranura del cartucho
	ld bc,03380h		;401c   ; de 0xC000 a 0xF37F, toda la RAM del juego
L_401F:
	ld (hl),000h		;401f
	inc hl			;4021
	dec bc			;4022
	ld a,b			;4023
	or c			;4024   ; quedan?
	jr nz,L_401F		;4025
	ld a,r		;4027   ; el refresco: lo unico que cambia de un arranque a otro
	ld (0c004h),a		;4029   ; 0xC004 semilla del azar
	ld b,a			;402c
L_402D:
	call azar		;402d   ; gasta de 1 a 256 numeros al azar... que despues nadie usa
	djnz L_402D		;4030
	call busca_ranuras		;4032   ; busca_ranuras: Apunta donde esta el cartucho y donde la RAM, y copia a RAM el cambio
	jp sigue_arranque		;4035   ; el resto del arranque
busca_ranuras:		; Apunta donde esta el cartucho y donde la RAM, y copia a RAM el cambio de banco
	call mi_ranura		;4038   ; mi_ranura: A = la ranura en la que corre 0x4000, con su subranura
	ld (0c000h),a		;403b   ; 0xC000 ranura del cartucho
	ld h,080h		;403e
	call 00024h		;4040   ; BIOS ENASLT - Switches to specified slot and page definitively | el cartucho tambien en 0x8000
	ld a,001h		;4043   ; banco 1: el resto del codigo
	ld (07000h),a		;4045
	call ranura_ram		;4048   ; ranura_ram: A = la ranura de la RAM
	ld (0c001h),a		;404b   ; 0xC001 ranura de la RAM en 0x8000
	ld hl,pon_banco_ei		;404e   ; la rutina que cambia de banco tiene que verse
	ld de,0f080h		;4051   ; aunque la ventana 0x8000 este en la RAM
	ld bc,00006h		;4054   ; seis bytes
	ldir		;4057
	ret			;4059
mi_ranura:		; A = la ranura en la que corre 0x4000, con su subranura
	call 00138h		;405a   ; BIOS RSLREG - Reads the primary slot register | RSLREG
	rrca			;405d   ; los bits 2 y 3: la pagina de 0x4000
	rrca			;405e
	and 003h		;405f
	ld c,a			;4061
	ld hl,0fcc1h		;4062   ; esta expandida?
	add a,l			;4065   ; HL + A
	ld l,a			;4066
	jr nc,L_406A		;4067   ; sin pasar de pagina
	inc h			;4069
L_406A:
	ld a,c			;406a
	or (hl)			;406b
	ret p			;406c   ; no: basta con la primaria
	ld c,a			;406d
	inc hl			;406e   ; la copia de la seleccion de subranuras esta cuatro bytes mas alla
	inc hl			;406f
	inc hl			;4070
	inc hl			;4071
	ld a,(hl)			;4072
	and 00ch		;4073   ; los bits de la pagina de 0x4000
	or c			;4075
	ret			;4076
ranura_ram:		; A = la ranura de la RAM: la que hay en 0xC000
	call 00138h		;4077   ; BIOS RSLREG - Reads the primary slot register | RSLREG
	rlca			;407a   ; los bits 6 y 7: la pagina de 0xC000
	rlca			;407b
	and 003h		;407c
	ld c,a			;407e
	ld hl,0fcc1h		;407f   ; 0xFCC1 EXPTBL
	add a,l			;4082   ; HL + A
	ld l,a			;4083
	jr nc,L_4087		;4084   ; sin pasar de pagina
	inc h			;4086
L_4087:
	ld a,c			;4087
	or (hl)			;4088
	ret p			;4089   ; sin expandir
	ld c,a			;408a
	inc hl			;408b
	inc hl			;408c
	inc hl			;408d
	inc hl			;408e
	ld a,(hl)			;408f   ; los bits 6 y 7 de las subranuras
	rlca			;4090
	rlca			;4091
	rlca			;4092
	rlca			;4093
	and 00ch		;4094   ; a los bits 2 y 3
	or c			;4096
	ret			;4097
pon_banco_ei:		; Se copia a 0xF080: banco A en 0x8000 y `ei`
	di			;4098
	ld (07000h),a		;4099   ; mapper: ventana 0x8000
	ei			;409c
	ret			;409d
sigue_arranque:		; Calla el PSG, prepara la pantalla y salta al banco 1
	call 0003bh		;409e   ; BIOS INITIO - Initialises the device | INITIO: el PSG a cero
	call prepara_scr7		;40a1   ; prepara_scr7: Escribe en RAM las rutinas de puerto, pone SCREEN 7, borra las dos pag
	ld e,0bfh		;40a4   ; 0xBF: los tres tonos y los tres ruidos cerrados
	ld a,007h		;40a6
	call 00093h		;40a8   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	call borra_pantalla		;40ab   ; borra_pantalla: Apaga, borra las 212 lineas de la pagina y quita los sprites
	jp 0800ch		;40ae   ; b01:800C, el juego

; ----------------------------------------------------------------------
; ===== LA ROM COMO 128 KB SEGUIDOS =====
; ----------------------------------------------------------------------
a_banco:		; De direccion lineal a banco puesto y HL en la ventana (A = mitad de la ROM, HL = el resto)
	rlc h		;40b1   ; los dos bits altos de HL
	rla			;40b3   ; pasan a A
	rlc h		;40b4
	rla			;40b6
	rrc h		;40b7   ; y se devuelven a su sitio
	rrc h		;40b9
	ld (0c003h),a		;40bb   ; queda apuntado: `siguiente_byte` lo va subiendo
	push bc			;40be
	push de			;40bf
	push hl			;40c0
	call 0f080h		;40c1   ; el banco, por la copia de RAM
	ld a,(0c000h)		;40c4   ; 0xC000 ranura del cartucho
	ld h,080h		;40c7   ; y el cartucho en la ventana, por si estaba la RAM
	call 00024h		;40c9   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;40cc
	pop hl			;40cd
	pop de			;40ce
	pop bc			;40cf
	ld a,h			;40d0   ; lo que queda dentro del banco
	and 03fh		;40d1
	or 080h		;40d3   ; mas 0x8000
	ld h,a			;40d5
	ret			;40d6
a_banco_1:		; Vuelve a poner el cartucho y el banco 1, el del codigo
	ld a,(0c000h)		;40d7   ; 0xC000 ranura del cartucho
	ld h,080h		;40da   ; en la ventana 0x8000
	call 00024h		;40dc   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ld a,001h		;40df
	ld (07000h),a		;40e1   ; mapper: ventana 0x8000
	ei			;40e4
	ret			;40e5
siguiente_byte:		; Lee en A el byte al que apunta DE y avanza; si se sale de la ventana, banco siguiente
	ld a,(de)			;40e6
	inc de			;40e7
	inc e			;40e8   ; solo si E ha dado la vuelta puede haberse salido
	dec e			;40e9
	ret nz			;40ea
	ld e,a			;40eb
	ld a,d			;40ec
	cp 0c0h		;40ed   ; 0xC000: se acabo el banco
	ld a,e			;40ef
	ld e,000h		;40f0
	ret nz			;40f2
	ld e,a			;40f3   ; el byte leido se guarda en E, que vale 0
	ld a,(0c003h)		;40f4   ; 0xC003 banco que se esta leyendo
	inc a			;40f7
	ld (0c003h),a		;40f8   ; 0xC003 banco que se esta leyendo
	call 0f080h		;40fb
	ld a,e			;40fe
	ld de,08000h		;40ff   ; el banco siguiente empieza en 0x8000
	ret			;4102

; ----------------------------------------------------------------------
; ===== EL AZAR (solo lo gasta el arranque) =====
; ----------------------------------------------------------------------
azar:		; Semilla = semilla x 0x3D09 - 1; A = su byte bajo
	push bc			;4103
	push de			;4104
	push hl			;4105
	ld hl,(0c004h)		;4106   ; 0xC004 semilla del azar
	ld de,03d09h		;4109
	call multiplica		;410c   ; multiplica: HL = HL x DE
	dec hl			;410f   ; resta uno en vez de sumar: tambien vale
	ld (0c004h),hl		;4110   ; 0xC004 semilla del azar
	ld a,l			;4113
	pop hl			;4114
	pop de			;4115
	pop bc			;4116
	ret			;4117
multiplica:		; HL = HL x DE
	ld b,h			;4118
	ld c,l			;4119
	ld hl,00000h		;411a
	ld a,d			;411d
	or a			;411e
	call nz,multiplica_8		;411f   ; el byte alto, si no es cero
	ld a,e			;4122
multiplica_8:		; HL = HL x 256 + BC x A, bit a bit, desenrollado
	add hl,hl			;4123   ; bit 7 de A
	rla			;4124
	jr nc,L_4128		;4125
	add hl,bc			;4127
L_4128:
	add hl,hl			;4128   ; bit 6
	rla			;4129
	jr nc,L_412D		;412a
	add hl,bc			;412c
L_412D:
	add hl,hl			;412d   ; bit 5
	rla			;412e
	jr nc,L_4132		;412f
	add hl,bc			;4131
L_4132:
	add hl,hl			;4132   ; bit 4
	rla			;4133
	jr nc,L_4137		;4134
	add hl,bc			;4136
L_4137:
	add hl,hl			;4137   ; bit 3
	rla			;4138
	jr nc,L_413C		;4139
	add hl,bc			;413b
L_413C:
	add hl,hl			;413c   ; bit 2
	rla			;413d
	jr nc,L_4141		;413e
	add hl,bc			;4140
L_4141:
	add hl,hl			;4141   ; bit 1
	rla			;4142
	jr nc,L_4146		;4143
	add hl,bc			;4145
L_4146:
	add hl,hl			;4146   ; bit 0
	rla			;4147
	jr nc,L_414B		;4148
	add hl,bc			;414a
L_414B:
	ret			;414b

; ----------------------------------------------------------------------
; ===== EL VDP =====
; ----------------------------------------------------------------------
enciende:		; Pantalla encendida (R#1, bit 6)
	push af			;414c
	push bc			;414d
	ld a,(0f3e0h)		;414e   ; 0xF3E0 copia de R#1
	set 6,a		;4151   ; bit 6: se ve la pantalla
	ld c,001h		;4153   ; R#0x01
	ld b,a			;4155   ; el valor
	call 00047h		;4156   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;4159
	pop af			;415a
	ret			;415b
apaga:		; Sin sprites y con la pantalla apagada
	push af			;415c
	push bc			;415d
	ld a,(0ffe7h)		;415e   ; 0xFFE7 copia de R#8
	set 1,a		;4161   ; R#8, bit 1: fuera sprites
	ld c,008h		;4163   ; R#0x08
	ld b,a			;4165   ; el valor
	call 00047h		;4166   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld a,(0f3e0h)		;4169   ; 0xF3E0 copia de R#1
	res 6,a		;416c   ; R#1, bit 6: solo se ve el borde
	ld c,001h		;416e   ; R#0x01
	ld b,a			;4170   ; el valor
	call 00047h		;4171   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;4174
	pop af			;4175
	ret			;4176
borra_pantalla:		; Apaga, borra las 212 lineas de la pagina y quita los sprites
	call apaga		;4177   ; apaga: Sin sprites y con la pantalla apagada
	ld a,(0f3dfh)		;417a   ; 0xF3DF copia de R#0
	bit 3,a		;417d   ; SCREEN 7 u 8?
	ld bc,06a00h		;417f   ; 212 lineas de 128 bytes
	jr z,L_4187		;4182
	ld bc,0d400h		;4184   ; 212 lineas de 256 bytes
L_4187:
	ld hl,00000h		;4187
	xor a			;418a
	call 0016bh		;418b   ; BIOS BIGFIL - Same function as FILVRM (with 16-bit VRAM-address) | BIGFIL
	jp quita_sprites		;418e   ; quita_sprites: Los 32 sprites fuera de la pantalla y sus colores sin poner
prepara_scr7:		; Escribe en RAM las rutinas de puerto, pone SCREEN 7, borra las dos paginas y deja la paleta en negro
	ld a,0c9h		;4191   ; un `ret`
	ld de,(00006h)		;4193   ; E = puerto de lectura, D = puerto de escritura
	ld l,0d3h		;4197   ; el codigo de `out (n),a`
	ld h,d			;4199
	ld (0f0a0h),hl		;419a   ; 0xF0A0 en RAM: `out (datos),a / ret`
	ld (0f0a2h),a		;419d   ; 0xF0A2 su `ret`
	inc d			;41a0   ; el puerto siguiente: control
	ld h,d			;41a1
	ld (0f0a6h),hl		;41a2   ; 0xF0A6 en RAM: `out (control),a / ret`
	ld (0f0a8h),a		;41a5   ; 0xF0A8 su `ret`
	inc d			;41a8   ; el siguiente: paleta
	ld h,d			;41a9
	ld (0f0a9h),hl		;41aa   ; 0xF0A9 en RAM: `out (paleta),a / ret`
	ld (0f0abh),a		;41ad   ; 0xF0AB su `ret`
	ld l,0dbh		;41b0   ; el codigo de `in a,(n)`
	ld h,e			;41b2
	ld (0f0a3h),hl		;41b3   ; 0xF0A3 en RAM: `in a,(datos) / ret`
	ld (0f0a5h),a		;41b6   ; 0xF0A5 su `ret`
	inc e			;41b9   ; el siguiente: estado
	ld h,e			;41ba
	ld (0f0ach),hl		;41bb   ; 0xF0AC en RAM: `in a,(estado) / ret`
	ld (0f0aeh),a		;41be   ; 0xF0AE su `ret`
	ld a,007h		;41c1   ; SCREEN 7: 512 x 212, 16 colores
	call 0005fh		;41c3   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD
	xor a			;41c6
	ld (0faf5h),a		;41c7   ; 0xFAF5 DPPAGE: pagina que se ve
	ld (0faf6h),a		;41ca   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;41cd
	call 0015fh		;41d1   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld de,00000h		;41d4   ; color 0, negro
	xor a			;41d7
	ld ix,0014dh		;41d8
	call 0015fh		;41dc   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld c,007h		;41df   ; R#0x07
	ld b,000h		;41e1   ; vale 0x00
	call 00047h		;41e3   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld a,(0ffe7h)		;41e6   ; 0xFFE7 copia de R#8
	set 5,a		;41e9   ; R#8, bit 5: el color 0 no es transparente
	ld c,008h		;41eb   ; R#0x08
	ld b,a			;41ed   ; el valor
	call 00047h		;41ee   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	call apaga		;41f1   ; apaga: Sin sprites y con la pantalla apagada
	ld a,(0ffe8h)		;41f4   ; 0xFFE8 copia de R#9
	set 7,a		;41f7   ; R#9, bit 7: 212 lineas
	ld c,009h		;41f9   ; R#0x09
	ld b,a			;41fb   ; el valor
	call 00047h		;41fc   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld c,012h		;41ff   ; R#0x12
	ld b,00dh		;4201   ; vale 0x0d
	call 00047h		;4203   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld a,(0f3e0h)		;4206   ; 0xF3E0 copia de R#1
	res 0,a		;4209   ; R#1, bit 0: sprites sin ampliar
	ld c,001h		;420b   ; R#0x01
	ld b,a			;420d   ; el valor
	call 00047h		;420e   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld a,(0f3e0h)		;4211   ; 0xF3E0 copia de R#1
	res 1,a		;4214   ; R#1, bit 1: sprites de 8 x 8
	ld c,001h		;4216   ; R#0x01
	ld b,a			;4218   ; el valor
	call 00047h		;4219   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld c,005h		;421c   ; R#0x05
	ld b,0f7h		;421e   ; vale 0xf7
	call 00047h		;4220   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld c,00bh		;4223   ; R#0x0b
	ld b,001h		;4225   ; vale 0x01
	call 00047h		;4227   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld c,006h		;422a   ; R#0x06
	ld b,01eh		;422c   ; vale 0x1e
	call 00047h		;422e   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld bc,0ffffh		;4231   ; la pagina entera
	ld hl,00000h		;4234
	xor a			;4237
	call 0016bh		;4238   ; BIOS BIGFIL - Same function as FILVRM (with 16-bit VRAM-address) | BIGFIL
	ld hl,escribe		;423b
	ld d,000h		;423e
paleta_negra:		; Los 16 colores a cero
	xor a			;4240
	ld e,000h		;4241
	ld ix,0014dh		;4243   ; SETPLT, el color 0
	call 0015fh		;4247   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	inc d			;424a
L_424B:
	xor a			;424b
	call 0f0a9h		;424c   ; el resto, a mano: el VDP avanza solo de color
	xor a			;424f
	call 0f0a9h		;4250
	inc d			;4253
	ld a,d			;4254   ; hasta el 15
	cp 010h		;4255
	jr nz,L_424B		;4257
	ret			;4259

; ----------------------------------------------------------------------
; ===== LETRAS (la lista de melodias) =====
; ----------------------------------------------------------------------
escribe:		; HL -> direccion de VRAM y texto acabado en 0; lo pinta
	ld e,(hl)			;425a
	inc hl			;425b
	ld d,(hl)			;425c
	inc hl			;425d
	ex de,hl			;425e   ; HL = VRAM, DE = texto
L_425F:
	ld a,(de)			;425f   ; la letra
	or a			;4260   ; 0: se acabo
	ret z			;4261
	call pinta_letra		;4262   ; pinta_letra: La letra A en la direccion HL de la VRAM, a 4 bytes por letra en SCREE
	inc de			;4265
	jr L_425F		;4266
pinta_letra:		; La letra A en la direccion HL de la VRAM, a 4 bytes por letra en SCREEN 5 y 8 en SCREEN 7
	push de			;4268
	or a			;4269
	jr z,L_426E		;426a
	sub 020h		;426c   ; la letra 0 es el espacio
L_426E:
	ex de,hl			;426e
	ld l,a			;426f
	ld h,000h		;4270
	add hl,hl			;4272   ; ocho bytes por letra
	add hl,hl			;4273   ; x4
	add hl,hl			;4274   ; x8
	ld bc,04442h		;4275   ; 0x4442 la letra ` `
	add hl,bc			;4278
	ex de,hl			;4279
	ld a,(0c006h)		;427a   ; 0xC006 letras: color y marcas
	and 00fh		;427d   ; el color
	ld b,a			;427f
	rlca			;4280
	rlca			;4281
	rlca			;4282
	rlca			;4283
	or b			;4284   ; en los dos nibles
	ld (0c009h),a		;4285   ; 0xC009 color de la letra en los dos nibles
	ld a,(0c006h)		;4288   ; 0xC006 letras: color y marcas
	and 080h		;428b   ; bit 7: en negativo
	jr z,L_4291		;428d
	ld a,0ffh		;428f
L_4291:
	ld (0c007h),a		;4291   ; 0xC007 letra en negativo
	ld a,(0c006h)		;4294   ; 0xC006 letras: color y marcas
	and 040h		;4297   ; bit 6: doble de alto
	jr z,L_429D		;4299
	ld a,0ffh		;429b
L_429D:
	ld (0c008h),a		;429d   ; 0xC008 letra de doble alto
	push hl			;42a0
	ld b,008h		;42a1   ; ocho lineas
L_42A3:
	call 00171h		;42a3   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ex de,hl			;42a6
	ld c,(hl)			;42a7   ; los ocho puntos de la linea
	call dos_puntos		;42a8   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42ab
	call dos_puntos		;42ae   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42b1
	call dos_puntos		;42b4   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42b7
	call dos_puntos		;42ba   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42bd
	ld a,(0f3dfh)		;42c0   ; 0xF3DF copia de R#0
	bit 3,a		;42c3   ; en SCREEN 7, el doble de bytes
	jr z,L_42DF		;42c5
	call dos_puntos		;42c7   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42ca
	call dos_puntos		;42cd   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42d0
	call dos_puntos		;42d3   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42d6
	call dos_puntos		;42d9   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42dc
L_42DF:
	ex de,hl			;42df
	ld a,(0c008h)		;42e0   ; 0xC008 letra de doble alto
	or a			;42e3
	jr z,L_4333		;42e4   ; a doble altura, la linea otra vez
	inc h			;42e6
	ld a,(0f3dfh)		;42e7   ; cuanto mide una linea
	bit 3,a		;42ea
	jr nz,L_42F6		;42ec
	dec h			;42ee
	ld a,080h		;42ef   ; 128 bytes en SCREEN 5
	add a,l			;42f1   ; HL + A
	ld l,a			;42f2
	jr nc,L_42F6		;42f3   ; sin pasar de pagina
	inc h			;42f5
L_42F6:
	call 00171h		;42f6   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ex de,hl			;42f9
	ld c,(hl)			;42fa
	call dos_puntos		;42fb   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;42fe
	call dos_puntos		;4301   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;4304
	call dos_puntos		;4307   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;430a
	call dos_puntos		;430d   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;4310
	ld a,(0f3dfh)		;4313   ; 0xF3DF copia de R#0
	bit 3,a		;4316
	jr z,L_4332		;4318
	call dos_puntos		;431a   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;431d
	call dos_puntos		;4320   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;4323
	call dos_puntos		;4326   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;4329
	call dos_puntos		;432c   ; dos_puntos: Los dos puntos de arriba de C, como byte de la VRAM en A
	call 0f0a0h		;432f
L_4332:
	ex de,hl			;4332
L_4333:
	inc de			;4333
	inc h			;4334
	ld a,(0f3dfh)		;4335   ; 0xF3DF copia de R#0
	bit 3,a		;4338   ; 256 bytes en SCREEN 7: basta con `inc h`
	jr nz,L_4344		;433a
	dec h			;433c
	ld a,080h		;433d
	add a,l			;433f   ; HL + A
	ld l,a			;4340
	jr nc,L_4344		;4341   ; sin pasar de pagina
	inc h			;4343
L_4344:
	dec b			;4344   ; linea siguiente
	jp nz,L_42A3		;4345
	pop hl			;4348
	ld a,(0f3dfh)		;4349   ; 0xF3DF copia de R#0
	bit 3,a		;434c
	ld a,004h		;434e   ; cuatro bytes por letra
	jr z,L_4354		;4350
	ld a,008h		;4352   ; u ocho
L_4354:
	add a,l			;4354   ; HL + A
	ld l,a			;4355
	jr nc,L_4359		;4356   ; sin pasar de pagina
	inc h			;4358
L_4359:
	pop de			;4359
	ret			;435a
dos_puntos:		; Los dos puntos de arriba de C, como byte de la VRAM en A
	ld a,(0c007h)		;435b   ; 0xC007 letra en negativo
	or a			;435e
	jr nz,dos_puntos_neg		;435f   ; dos_puntos_neg: Lo mismo, con el papel pintado
	ld a,(0f3dfh)		;4361   ; 0xF3DF copia de R#0
	bit 3,a		;4364
	jr nz,un_punto		;4366   ; un_punto: En SCREEN 7, un byte entero por punto
	ld a,c			;4368
	rrc c		;4369
	rrc c		;436b
	and 003h		;436d   ; los dos bits que tocan
	jr nz,L_4373		;436f
	xor a			;4371   ; ninguno: fondo
	ret			;4372
L_4373:
	dec a			;4373
	jr nz,L_437C		;4374
	ld a,(0c009h)		;4376   ; 0xC009 color de la letra en los dos nibles
	and 0f0h		;4379   ; solo el de la izquierda
	ret			;437b
L_437C:
	dec a			;437c
	ld a,(0c009h)		;437d   ; 0xC009 color de la letra en los dos nibles
	ret nz			;4380
	and 00fh		;4381   ; solo el de la derecha
	ret			;4383
un_punto:		; En SCREEN 7, un byte entero por punto
	rrc c		;4384
	ld a,000h		;4386
	ret nc			;4388
	dec a			;4389   ; 0xFF: los dos nibles en blanco
	ret			;438a
dos_puntos_neg:		; Lo mismo, con el papel pintado
	ld a,(0f3dfh)		;438b   ; 0xF3DF copia de R#0
	bit 3,a		;438e
	jr nz,un_punto_neg		;4390   ; un_punto_neg: Y un byte por punto
	ld a,c			;4392
	rrc c		;4393
	rrc c		;4395
	and 003h		;4397
	jr nz,L_439F		;4399
	ld a,(0c009h)		;439b   ; ninguno: los dos pintados
	ret			;439e
L_439F:
	dec a			;439f
	jr nz,L_43A8		;43a0
	ld a,(0c009h)		;43a2   ; 0xC009 color de la letra en los dos nibles
	and 0f0h		;43a5
	ret			;43a7
L_43A8:
	dec a			;43a8
	ld a,000h		;43a9
	ret nz			;43ab
	ld a,(0c009h)		;43ac   ; 0xC009 color de la letra en los dos nibles
	and 00fh		;43af
	ret			;43b1
un_punto_neg:		; Y un byte por punto
	rrc c		;43b2
	ld a,000h		;43b4
	ret c			;43b6
	dec a			;43b7
	ret			;43b8

; ----------------------------------------------------------------------
; ===== ENTRADA DE OTRO PROGRAMA: NADIE LA LLAMA =====
; ----------------------------------------------------------------------
nadie_espera_boton:		; Z si hay disparo en los mandos o el espacio. Ningun salto del cartucho llega aqui
	ld a,(0c00ah)		;43b9   ; 0xC00A mando 1 (codigo sin uso)
	bit 4,a		;43bc   ; bit 4: el disparo
	ret z			;43be
	ld a,(0c00bh)		;43bf   ; 0xC00B mando 2 (codigo sin uso)
	bit 4,a		;43c2
	ret z			;43c4
	ld a,(0c055h)		;43c5   ; 0xC055 teclas: fila 8 y mandos
	bit 0,a		;43c8   ; el espacio
	ret			;43ca
nadie_lee_mandos:		; Mezcla mando 1, mando 2 y teclado en 0xC00C. Ningun salto del cartucho llega aqui
	push af			;43cb
	push bc			;43cc
	push de			;43cd
	ld a,(0c00ah)		;43ce   ; 0xC00A mando 1 (codigo sin uso)
	call nadie_mando		;43d1   ; mando 1
	jr c,L_43E1		;43d4
	ld a,(0c00bh)		;43d6   ; 0xC00B mando 2 (codigo sin uso)
	call nadie_mando		;43d9   ; mando 2
	jr c,L_43E1		;43dc
	call nadie_teclado		;43de   ; y si no, el teclado
L_43E1:
	cpl			;43e1
	and 03fh		;43e2
	ld c,a			;43e4
	ld a,(0c3ffh)		;43e5   ; lee un byte de mitad de la rejilla: resto de otro programa, aqui 0xC3FF no es nada
	or a			;43e8
	jr nz,L_4403		;43e9
	ld a,(0c00dh)		;43eb   ; 0xC00D entrada anterior (codigo sin uso)
	or c			;43ee
	and 010h		;43ef   ; el disparo solo vale recien apretado
	jr nz,L_43F8		;43f1
	ld a,c			;43f3
	set 4,a		;43f4   ; seguia apretado: no cuenta
	jr L_43FC		;43f6
L_43F8:
	ld a,c			;43f8
	ld (0c00dh),a		;43f9   ; 0xC00D entrada anterior (codigo sin uso)
L_43FC:
	ld (0c00ch),a		;43fc   ; 0xC00C entrada filtrada (codigo sin uso)
	pop de			;43ff
	pop bc			;4400
	pop af			;4401
	ret			;4402
L_4403:
	ld a,(0c00dh)		;4403   ; 0xC00D entrada anterior (codigo sin uso)
	cp c			;4406
	jr nz,L_43F8		;4407
	ld a,03fh		;4409   ; igual que antes: nada apretado
	jr L_43FC		;440b
nadie_teclado:		; Las flechas y el espacio como un mando: bits 0 a 5
	ld a,(0c055h)		;440d   ; 0xC055 teclas: fila 8 y mandos
	ld b,000h		;4410
	bit 5,a		;4412   ; arriba
	jr nz,L_4418		;4414
	set 0,b		;4416
L_4418:
	bit 6,a		;4418   ; abajo
	jr nz,L_441E		;441a
	set 1,b		;441c
L_441E:
	bit 4,a		;441e   ; izquierda
	jr nz,L_4424		;4420
	set 2,b		;4422
L_4424:
	bit 7,a		;4424   ; derecha
	jr nz,L_442A		;4426
	set 3,b		;4428
L_442A:
	bit 0,a		;442a   ; espacio
	jr nz,L_4430		;442c
	set 4,b		;442e
L_4430:
	bit 3,a		;4430   ; el bit 3 de la fila 8: DEL
	jr nz,L_4436		;4432
	set 5,b		;4434
L_4436:
	ld a,b			;4436
	ret			;4437
nadie_mando:		; Acarreo si hay algo apretado en A
	cpl			;4438
	and 03fh		;4439   ; seis bits de un mando
	ld b,a			;443b
	ld a,000h		;443c
	ret z			;443e
	ld a,b			;443f
	scf			;4440
	ret			;4441

; ----------------------------------------------------------------------
; DATOS LETRAS: 96 letras de 8 x 8, desde el espacio (0x20); el bit 0 es el
;   punto de la izquierda
;   0x4442..0x4742  (768 bytes)
DATA_LETRAS:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4442  ........
	defb 00ch,00ch,00ch,00ch,000h,00ch,00ch,000h	; 444a  ........
	defb 036h,024h,012h,000h,000h,000h,000h,000h	; 4452  6$......
	defb 016h,03fh,03fh,016h,016h,03fh,016h,000h	; 445a  .??..?..
	defb 008h,03ch,00ah,01ch,028h,01eh,008h,000h	; 4462  .<..(...
	defb 000h,023h,013h,008h,004h,032h,031h,000h	; 446a  .#...21.
	defb 01eh,027h,00eh,007h,037h,027h,01eh,000h	; 4472  .'..7'..
	defb 00ch,008h,004h,000h,000h,000h,000h,000h	; 447a  ........
	defb 018h,01ch,00eh,006h,00eh,01ch,018h,000h	; 4482  ........
	defb 006h,00eh,01ch,018h,01ch,00eh,006h,000h	; 448a  ........
	defb 00ch,02dh,01eh,03fh,01eh,02dh,00ch,000h	; 4492  .-.?.-..
	defb 000h,000h,00ch,01eh,01eh,00ch,000h,000h	; 449a  ........
	defb 000h,000h,000h,000h,000h,00ch,008h,004h	; 44a2  ........
	defb 000h,000h,000h,03eh,03eh,000h,000h,000h	; 44aa  ...>>...
	defb 000h,000h,000h,000h,000h,006h,006h,000h	; 44b2  ........
	defb 040h,020h,010h,008h,004h,002h,001h,000h	; 44ba  @ ......
	defb 01ch,026h,063h,063h,063h,032h,01ch,000h	; 44c2  .&ccc2..
	defb 018h,01ch,018h,018h,018h,018h,07eh,000h	; 44ca  ......~.
	defb 03eh,063h,070h,038h,01eh,007h,07fh,000h	; 44d2  >cp8....
	defb 07eh,030h,018h,03ch,060h,063h,03eh,000h	; 44da  ~0.<`c>.
	defb 038h,03ch,036h,033h,07fh,030h,030h,000h	; 44e2  8<63.00.
	defb 03eh,002h,03eh,060h,060h,063h,03eh,000h	; 44ea  >.>``c>.
	defb 03ch,006h,003h,03fh,063h,063h,03eh,000h	; 44f2  <..?cc>.
	defb 07fh,063h,030h,018h,00ch,00ch,00ch,000h	; 44fa  .c0.....
	defb 01eh,023h,027h,01eh,079h,061h,03eh,000h	; 4502  .#'.ya>.
	defb 03eh,063h,063h,07eh,060h,030h,01eh,000h	; 450a  >cc~`0..
	defb 000h,006h,006h,000h,006h,006h,000h,000h	; 4512  ........
	defb 000h,006h,006h,000h,006h,004h,002h,000h	; 451a  ........
	defb 030h,038h,01ch,00eh,01ch,038h,030h,000h	; 4522  08...80.
	defb 000h,000h,03eh,03eh,000h,03eh,03eh,000h	; 452a  ..>>.>>.
	defb 007h,00eh,01ch,00ch,00eh,007h,003h,000h	; 4532  ........
	defb 01eh,039h,038h,038h,01ch,000h,01ch,000h	; 453a  .988....
	defb 03eh,042h,0d9h,085h,085h,0d9h,042h,03eh	; 4542  >B....B>
	defb 01eh,03fh,039h,039h,03fh,039h,039h,000h	; 454a  .?99?99.
	defb 01fh,027h,027h,01fh,027h,027h,01fh,000h	; 4552  .''.''..
	defb 01eh,027h,007h,007h,007h,027h,01eh,000h	; 455a  .'...'..
	defb 01fh,027h,027h,027h,027h,027h,01fh,000h	; 4562  .'''''..
	defb 03eh,007h,007h,01fh,007h,007h,03eh,000h	; 456a  >.....>.
	defb 03eh,007h,007h,01fh,007h,007h,007h,000h	; 4572  >.......
	defb 01eh,027h,007h,007h,037h,027h,01eh,000h	; 457a  .'..7'..
	defb 027h,027h,027h,03fh,027h,027h,027h,000h	; 4582  '''?'''.
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,000h	; 458a  ........
	defb 038h,038h,038h,038h,038h,03ah,01ch,000h	; 4592  88888:..
	defb 027h,027h,017h,00fh,017h,027h,027h,000h	; 459a  ''...''.
	defb 007h,007h,007h,007h,007h,007h,03fh,000h	; 45a2  ......?.
	defb 016h,03fh,02bh,02bh,02bh,02bh,02bh,000h	; 45aa  .?+++++.
	defb 01eh,027h,027h,027h,027h,027h,027h,000h	; 45b2  .''''''.
	defb 01eh,027h,027h,027h,027h,027h,01eh,000h	; 45ba  .'''''..
	defb 01fh,027h,027h,01fh,007h,007h,007h,000h	; 45c2  .''.....
	defb 01eh,027h,027h,027h,027h,027h,01eh,020h	; 45ca  .'''''.
	defb 01fh,027h,027h,01fh,027h,027h,027h,000h	; 45d2  .''.'''.
	defb 01eh,023h,00fh,01eh,03ch,031h,01eh,000h	; 45da  .#..<1..
	defb 03eh,01ch,01ch,01ch,01ch,01ch,01ch,000h	; 45e2  >.......
	defb 027h,027h,027h,027h,027h,027h,01eh,000h	; 45ea  ''''''..
	defb 027h,027h,027h,01eh,01eh,01eh,00ch,000h	; 45f2  '''.....
	defb 035h,035h,035h,035h,035h,03fh,01ah,000h	; 45fa  55555?..
	defb 027h,027h,027h,01eh,027h,027h,027h,000h	; 4602  '''.'''.
	defb 027h,027h,027h,03eh,01ch,01ch,01ch,000h	; 460a  '''>....
	defb 03fh,038h,018h,00ch,006h,007h,03fh,000h	; 4612  ?8....?.
	defb 03ch,00eh,00eh,00eh,00eh,00eh,00eh,03ch	; 461a  <......<
	defb 001h,002h,004h,008h,010h,020h,040h,000h	; 4622  ..... @.
	defb 01eh,038h,038h,038h,038h,038h,035h,01eh	; 462a  .888885.
	defb 000h,000h,004h,00eh,013h,000h,000h,000h	; 4632  ........
	defb 000h,000h,000h,000h,000h,000h,07fh,000h	; 463a  ........
	defb 00ch,00ch,004h,008h,000h,000h,000h,000h	; 4642  ........
	defb 000h,000h,01eh,039h,039h,039h,036h,000h	; 464a  ...9996.
	defb 007h,007h,01fh,027h,027h,027h,01eh,000h	; 4652  ...'''..
	defb 000h,000h,01eh,027h,007h,027h,01eh,000h	; 465a  ...'.'..
	defb 038h,038h,03eh,039h,039h,039h,01eh,000h	; 4662  88>999..
	defb 000h,000h,01eh,027h,01fh,007h,03eh,000h	; 466a  ...'..>.
	defb 01ch,02eh,00eh,03eh,00eh,00eh,00eh,000h	; 4672  ...>....
	defb 000h,000h,01eh,039h,039h,03eh,038h,01fh	; 467a  ...99>8.
	defb 007h,007h,007h,01fh,027h,027h,027h,000h	; 4682  ....'''.
	defb 01ch,000h,01ch,01ch,01ch,01ch,01ch,000h	; 468a  ........
	defb 038h,000h,038h,038h,038h,038h,03ah,01ch	; 4692  8.8888:.
	defb 007h,027h,027h,01fh,027h,027h,027h,000h	; 469a  .''.'''.
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,000h	; 46a2  ........
	defb 000h,000h,016h,03fh,02bh,02bh,02bh,000h	; 46aa  ...?+++.
	defb 000h,000h,01eh,027h,027h,027h,027h,000h	; 46b2  ...''''.
	defb 000h,000h,01eh,027h,027h,027h,01eh,000h	; 46ba  ...'''..
	defb 000h,000h,01fh,027h,027h,027h,01fh,007h	; 46c2  ...'''..
	defb 000h,000h,03eh,039h,039h,039h,03eh,038h	; 46ca  ..>999>8
	defb 000h,000h,01ch,02eh,00eh,00eh,00eh,000h	; 46d2  ........
	defb 000h,000h,01eh,023h,00ch,031h,01eh,000h	; 46da  ...#.1..
	defb 00eh,00eh,03eh,00eh,00eh,02eh,01ch,000h	; 46e2  ..>.....
	defb 000h,000h,027h,027h,027h,027h,01eh,000h	; 46ea  ..''''..
	defb 000h,000h,027h,027h,016h,016h,00ch,000h	; 46f2  ..''....
	defb 000h,000h,035h,035h,035h,03fh,01ah,000h	; 46fa  ..555?..
	defb 000h,000h,027h,027h,01eh,027h,027h,000h	; 4702  ..''.''.
	defb 000h,000h,039h,039h,039h,03eh,038h,01fh	; 470a  ..999>8.
	defb 018h,018h,07eh,018h,018h,018h,018h,000h	; 4712  ..~.....
	defb 038h,03ch,00ch,00eh,00ch,00ch,03ch,038h	; 471a  8<....<8
	defb 008h,008h,008h,008h,008h,008h,008h,008h	; 4722  ........
	defb 00eh,01eh,018h,038h,018h,018h,01eh,00eh	; 472a  ...8....
	defb 000h,000h,000h,026h,019h,000h,000h,000h	; 4732  ...&....
	defb 018h,00ch,006h,03fh,006h,00ch,018h,000h	; 473a  ...?....

; ======================================================================
; CODIGO 0x4742..0x4b12  (976 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ORDENES DEL VDP =====
; ----------------------------------------------------------------------
nadie_rellena:		; HMMV: un rectangulo de (H, L) a (D, E) con el color B, en puntos de SCREEN 5. Ningun salto llega aqui
	di			;4742
	push bc			;4743
	ld c,011h		;4744   ; R#17 = 0x24: los registros, seguidos desde R#36
	ld b,024h		;4746   ; vale 0x24
	call registro		;4748   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	pop bc			;474b
	ld a,(00007h)		;474c
	add a,003h		;474f   ; el puerto de los registros indirectos
	ld c,a			;4751
	xor a			;4752
	out (c),h		;4753   ; DX
	out (c),a		;4755
	out (c),l		;4757   ; DY
	out (c),a		;4759
	ld a,h			;475b
	sub d			;475c
	ld d,004h		;475d   ; DIX = 1: hacia la izquierda
	jp nc,L_4766		;475f
	ld d,000h		;4762
	neg		;4764
L_4766:
	ld h,a			;4766
	ld a,l			;4767
	sub e			;4768
	ld e,008h		;4769   ; DIY = 1: hacia arriba
	jp nc,L_4772		;476b
	ld e,000h		;476e
	neg		;4770
L_4772:
	out (c),h		;4772   ; NX
	ld h,a			;4774
	xor a			;4775
	out (c),a		;4776
	out (c),h		;4778   ; NY
	out (c),a		;477a
	out (c),b		;477c   ; el color
	or d			;477e   ; los sentidos
	or e			;477f
	out (c),a		;4780
	ld a,0c0h		;4782   ; 0xC0: HMMV
	out (c),a		;4784
	jp L_4832		;4786   ; y a esperar, donde las demas
nadie_franja:		; YMMM: mueve en vertical una franja, de L a E, de alto y sentido segun quien sea mayor. Ningun salto llega aqui
	di			;4789
	push bc			;478a
	ld c,011h		;478b   ; R#17 = 0x22: desde R#34
	ld b,022h		;478d   ; vale 0x22
	call registro		;478f   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	ld a,(00007h)		;4792
	add a,003h		;4795   ; el puerto de los registros indirectos
	ld c,a			;4797
	xor a			;4798
	out (c),l		;4799   ; SY
	out (c),a		;479b
	ld a,l			;479d   ; alto con signo
	sub e			;479e
	ld e,008h		;479f   ; DIY = 1: hacia arriba
	jp nc,L_47A8		;47a1
	ld e,000h		;47a4
	neg		;47a6
L_47A8:
	ld l,a			;47a8
	ld a,d			;47a9
	or e			;47aa
	pop de			;47ab   ; D = X, E = Y de destino, del BC de entrada
	push af			;47ac
	xor a			;47ad
	out (c),d		;47ae   ; DX
	out (c),a		;47b0
	out (c),e		;47b2   ; DY
	out (c),a		;47b4
	out (c),a		;47b6   ; el ancho no cuenta: hasta el borde
	out (c),a		;47b8
	out (c),l		;47ba   ; NY
	out (c),a		;47bc
	out (c),a		;47be   ; ni el color
	pop af			;47c0
	out (c),a		;47c1   ; los sentidos
	ld a,0e0h		;47c3   ; 0xE0: YMMM
	out (c),a		;47c5
	jr L_4832		;47c7   ; y a esperar, donde las demas
copia_lineal:		; HMMM de (H, L) - (D, E) a (B, C), todo en unidades de dos puntos
	di			;47c9
	push bc			;47ca
	jr copia_lineal_1		;47cb   ; se salta la otra entrada
nadie_copia_lineal_c:		; Otra entrada, con L = C. Ningun salto llega aqui
	di			;47cd
	push bc			;47ce
	ld l,c			;47cf
copia_lineal_1:		; Monta la orden registro a registro: vale para cualquier sentido
	ld c,011h		;47d0   ; R#17 = 0x20: los registros, seguidos desde R#32
	ld b,020h		;47d2   ; vale 0x20
	call registro		;47d4   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	ld a,(00007h)		;47d7
	add a,003h		;47da   ; el cuarto puerto: escribe registros indirectos
	ld c,a			;47dc
	ld b,000h		;47dd
	ld a,h			;47df   ; SX = 2 x H
	add a,a			;47e0
	out (c),a		;47e1
	ld a,b			;47e3
	adc a,b			;47e4
	out (c),a		;47e5
	ld a,l			;47e7   ; SY = 2 x L
	add a,a			;47e8
	out (c),a		;47e9
	ld a,b			;47eb
	adc a,b			;47ec
	out (c),a		;47ed
	ld a,h			;47ef   ; ancho con signo
	sub d			;47f0
	ld d,004h		;47f1   ; DIX = 1: hacia la izquierda
	jr nc,L_47F9		;47f3
	ld d,000h		;47f5
	neg		;47f7
L_47F9:
	ld h,a			;47f9
	ld a,l			;47fa   ; alto con signo
	sub e			;47fb
	ld e,008h		;47fc   ; DIY = 1: hacia arriba
	jr nc,L_4804		;47fe
	ld e,000h		;4800
	neg		;4802
L_4804:
	ld l,a			;4804
	ld a,d			;4805
	or e			;4806
	pop de			;4807   ; los BC de entrada
	push af			;4808
	ld a,d			;4809   ; DX = 2 x B
	add a,a			;480a
	out (c),a		;480b
	ld a,b			;480d
	adc a,b			;480e
	out (c),a		;480f
	ld a,e			;4811   ; DY = 2 x C
	add a,a			;4812
	out (c),a		;4813
	ld a,b			;4815
	adc a,b			;4816
	out (c),a		;4817
	ld a,h			;4819   ; NX
	add a,a			;481a
	out (c),a		;481b
	ld a,b			;481d
	adc a,b			;481e
	out (c),a		;481f
	ld a,l			;4821   ; NY
	add a,a			;4822
	out (c),a		;4823
	ld a,b			;4825
	adc a,b			;4826
	out (c),a		;4827
	out (c),a		;4829   ; el color no cuenta
	pop af			;482b
	out (c),a		;482c   ; los sentidos
	ld a,0d0h		;482e   ; 0xD0: HMMM
	out (c),a		;4830
L_4832:
	push bc			;4832
copia_lineal_fin:		; Espera a que el VDP acabe
	ld c,00fh		;4833   ; R#0x0f
	ld b,002h		;4835   ; S#2
	call registro		;4837   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	call 0f0ach		;483a
	and 001h		;483d   ; bit 0: orden en marcha
	jp nz,copia_lineal_fin		;483f   ; copia_lineal_fin: Espera a que el VDP acabe
	ld c,00fh		;4842   ; R#0x0f
	ld b,000h		;4844   ; vale 0x00
	call registro		;4846   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	call 0f0ach		;4849
	pop bc			;484c
	ei			;484d
	ret			;484e
calca_figura:		; LMMM transparente de 24 x 12 puntos: de (2D, HL) a (2E, BC). Es quien pinta vias, agujas, bolas y luces
	push ix		;484f
	push bc			;4851
	ld ix,0c00eh		;4852   ; los 15 registros, preparados en RAM
	ld b,000h		;4856
	ld a,d			;4858
	add a,a			;4859   ; en SCREEN 7 las X van de dos en dos
	ld (ix+000h),a		;485a   ; +0x00 X de origen (bajo)
	ld a,b			;485d
	adc a,b			;485e
	ld (ix+001h),a		;485f   ; +0x01 X de origen (alto)
	ld (ix+002h),l		;4862   ; +0x02 Y de origen (bajo)
	ld (ix+003h),h		;4865   ; +0x03 pagina de origen
	ld a,e			;4868
	add a,a			;4869
	ld (ix+004h),a		;486a   ; +0x04 X de destino (bajo)
	ld a,b			;486d
	adc a,b			;486e
	ld (ix+005h),a		;486f   ; +0x05 X de destino (alto)
	pop bc			;4872
	ld (ix+006h),c		;4873   ; +0x06 Y de destino (bajo)
	ld (ix+007h),b		;4876   ; +0x07 pagina de destino
	ld a,018h		;4879   ; 24 puntos, que son 12 de los de SCREEN 5
	ld (ix+008h),a		;487b   ; +0x08 ancho (bajo)
	xor a			;487e
	ld (ix+009h),a		;487f   ; +0x09 ancho (alto)
	ld a,00ch		;4882   ; 12 lineas
	ld (ix+00ah),a		;4884   ; +0x0A alto (bajo)
	xor a			;4887
	ld (ix+00bh),a		;4888   ; +0x0B alto (alto)
	ld (ix+00ch),a		;488b   ; +0x0C color
	xor a			;488e
	ld (ix+00dh),a		;488f   ; +0x0D sentido
	ld a,098h		;4892   ; 0x98: LMMM con TIMP, el color 0 no pinta
	ld (ix+00eh),a		;4894   ; +0x0E la orden
	pop ix		;4897
	di			;4899
	call espera_vdp		;489a   ; espera_vdp: Espera al VDP. Como leer S#0 borra el aviso de cuadro, si lo habia hac
	ld c,011h		;489d   ; R#0x11
	ld b,020h		;489f   ; vale 0x20
	call registro		;48a1   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	ld a,(00007h)		;48a4
	add a,003h		;48a7
	ld c,a			;48a9
	ld hl,0c00eh		;48aa   ; 0xC00E orden del VDP: 15 registros desde R#32
	ld b,00fh		;48ad   ; R#32 a R#46
	otir		;48af
	ei			;48b1
	ret			;48b2
estado:		; A = registro de estado A del VDP; lo deja elegido en R#15
	out (c),a		;48b3
	ld a,08fh		;48b5   ; R#15
	out (c),a		;48b7
	in a,(c)		;48b9   ; y lo lee: leer S#0 borra el aviso de cuadro
	ret			;48bb
espera_vdp:		; Espera al VDP. Como leer S#0 borra el aviso de cuadro, si lo habia hace el trabajo de la interrupcion
	ld bc,(00006h)		;48bc
	inc c			;48c0
L_48C1:
	ld a,002h		;48c1   ; S#2
	call estado		;48c3   ; estado: A = registro de estado A del VDP
	and 001h		;48c6   ; bit 0: orden en marcha
	jp nz,L_48C1		;48c8
	xor a			;48cb   ; S#0
	call estado		;48cc   ; estado: A = registro de estado A del VDP
	ret p			;48cf   ; bit 7: el cuadro se ha acabado mientras tanto?
	push ix		;48d0
	push de			;48d2
	push hl			;48d3
	call interrupcion		;48d4   ; si: la interrupcion ya no saltara; se hace aqui
	pop hl			;48d7
	pop de			;48d8
	pop ix		;48d9
	ret			;48db
espera_vdp_sin:		; Lo mismo, pero si habia cuadro lo pierde... salvo que la primera mirada encuentre al VDP ocupado
	ld bc,(00006h)		;48dc
	inc c			;48e0
	ld a,002h		;48e1   ; S#2
	call estado		;48e3   ; estado: A = registro de estado A del VDP
	and 001h		;48e6
	jp nz,L_48C1		;48e8   ; ocupado: sigue por la otra, que si lo mira
	xor a			;48eb
	call estado		;48ec   ; S#0: aqui el aviso se borra y se pierde
	ret			;48ef
manda_recupera:		; Manda la orden preparada en 0xC01E: el trozo de fondo donde estaba una bola
	di			;48f0
	call espera_vdp_sin		;48f1   ; espera_vdp_sin: Lo mismo, pero si habia cuadro lo pierde... salvo que la primera mirad
	ld c,011h		;48f4   ; R#0x11
	ld b,020h		;48f6   ; vale 0x20
	call registro		;48f8   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	ld a,(00007h)		;48fb
	add a,003h		;48fe
	ld c,a			;4900
	ld hl,0c01eh		;4901   ; 0xC01E orden que recupera el fondo
	ld b,00fh		;4904   ; los 15 registros
	otir		;4906
	ei			;4908
	ret			;4909
manda_pinta:		; Manda la orden preparada en 0xC00E: la bola en su sitio nuevo
	di			;490a
	call espera_vdp		;490b   ; espera_vdp: Espera al VDP. Como leer S#0 borra el aviso de cuadro, si lo habia hac
	ld c,011h		;490e   ; R#0x11
	ld b,020h		;4910   ; vale 0x20
	call registro		;4912   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	ld a,(00007h)		;4915
	add a,003h		;4918
	ld c,a			;491a
	ld hl,0c00eh		;491b   ; 0xC00E orden del VDP: 15 registros desde R#32
	ld b,00fh		;491e   ; los 15 registros
	otir		;4920
	ei			;4922
	ret			;4923
copia_figura:		; HMMM de 24 x 12 puntos, con los mismos parametros que `calca_figura`: devuelve un trozo de fondo
	push ix		;4924
	push bc			;4926
	ld ix,0c00eh		;4927   ; los 15 registros
	ld b,000h		;492b
	ld a,d			;492d
	add a,a			;492e
	ld (ix+000h),a		;492f   ; +0x00 X de origen (bajo)
	ld a,b			;4932
	adc a,b			;4933
	ld (ix+001h),a		;4934   ; +0x01 X de origen (alto)
	ld (ix+002h),l		;4937   ; +0x02 Y de origen (bajo)
	ld (ix+003h),h		;493a   ; +0x03 pagina de origen
	ld a,e			;493d
	add a,a			;493e
	ld (ix+004h),a		;493f   ; +0x04 X de destino (bajo)
	ld a,b			;4942
	adc a,b			;4943
	ld (ix+005h),a		;4944   ; +0x05 X de destino (alto)
	pop bc			;4947
	ld (ix+006h),c		;4948   ; +0x06 Y de destino (bajo)
	ld (ix+007h),b		;494b   ; +0x07 pagina de destino
	ld a,018h		;494e   ; 24 puntos
	ld (ix+008h),a		;4950   ; +0x08 ancho (bajo)
	xor a			;4953
	ld (ix+009h),a		;4954   ; +0x09 ancho (alto)
	ld a,00ch		;4957   ; 12 lineas
	ld (ix+00ah),a		;4959   ; +0x0A alto (bajo)
	xor a			;495c
	ld (ix+00bh),a		;495d   ; +0x0B alto (alto)
	ld (ix+00ch),a		;4960   ; +0x0C color
	xor a			;4963
	ld (ix+00dh),a		;4964   ; +0x0D sentido
	ld a,0d0h		;4967   ; 0xD0: HMMM
	ld (ix+00eh),a		;4969   ; +0x0E la orden
	pop ix		;496c
	di			;496e
	call espera_vdp_sin		;496f   ; espera_vdp_sin: Lo mismo, pero si habia cuadro lo pierde... salvo que la primera mirad
	ld c,011h		;4972   ; R#0x11
	ld b,020h		;4974   ; vale 0x20
	call registro		;4976   ; registro: R#C = B, a mano, y apunta la copia de la BIOS
	ld a,(00007h)		;4979
	add a,003h		;497c
	ld c,a			;497e
	ld hl,0c00eh		;497f   ; 0xC00E orden del VDP: 15 registros desde R#32
	ld b,00fh		;4982   ; R#32 a R#46
	otir		;4984
	ei			;4986
	ret			;4987
registro:		; R#C = B, a mano, y apunta la copia de la BIOS
	ld a,b			;4988
	call 0f0a6h		;4989
	ld a,c			;498c
	or 080h		;498d   ; bit 7: es un registro
	call 0f0a6h		;498f
	push hl			;4992
	ld hl,0f3dfh		;4993   ; 0xF3DF para R#0 a R#7
	ld a,c			;4996
	cp 008h		;4997
	jr c,L_499E		;4999
	ld hl,0ffe7h		;499b   ; 0xFFE7 desde R#8
L_499E:
	add a,l			;499e   ; HL + A
	ld l,a			;499f
	jr nc,L_49A3		;49a0   ; sin pasar de pagina
	inc h			;49a2
L_49A3:
	ld (hl),b			;49a3
	pop hl			;49a4
	ret			;49a5

; ----------------------------------------------------------------------
; ===== SPRITES: NADIE LOS USA =====
; ----------------------------------------------------------------------
nadie_sprite:		; Pone el sprite A (Y, X, dibujo) y su color C. Ningun salto del cartucho llega aqui
	push bc			;49a6
	push de			;49a7
	and 01fh		;49a8   ; 32 sprites
	push af			;49aa
	add a,a			;49ab   ; cuatro bytes de atributos cada uno
	add a,a			;49ac
	ld hl,0fa00h		;49ad
	add a,l			;49b0   ; HL + A
	ld l,a			;49b1
	jr nc,L_49B5		;49b2   ; sin pasar de pagina
	inc h			;49b4
L_49B5:
	call 00171h		;49b5   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld a,d			;49b8
	call 0f0a0h		;49b9
	ld a,e			;49bc
	call 0f0a0h		;49bd
	ld a,b			;49c0
	call 0f0a0h		;49c1
	pop af			;49c4
	push af			;49c5
	ld hl,0c02eh		;49c6   ; 0xC02E color de cada sprite (codigo sin uso)
	add a,l			;49c9   ; HL + A
	ld l,a			;49ca
	jr nc,L_49CE		;49cb   ; sin pasar de pagina
	inc h			;49cd
L_49CE:
	ld a,(hl)			;49ce
	cp c			;49cf   ; el color ya es ese?
	jr z,L_49E9		;49d0
	ld (hl),c			;49d2
	pop af			;49d3
	ld l,a			;49d4
	ld h,000h		;49d5
	add hl,hl			;49d7   ; 16 bytes de color por sprite
	add hl,hl			;49d8   ; x4
	add hl,hl			;49d9   ; x8
	add hl,hl			;49da   ; x16
	ld de,0f800h		;49db   ; la tabla de colores
	add hl,de			;49de
	ld a,c			;49df
	ld bc,00010h		;49e0
	call 0016bh		;49e3   ; BIOS BIGFIL - Same function as FILVRM (with 16-bit VRAM-address) | BIGFIL
	pop de			;49e6
	pop bc			;49e7
	ret			;49e8
L_49E9:
	pop af			;49e9
	pop de			;49ea
	pop bc			;49eb
	ret			;49ec
nadie_sprite_or:		; El mismo, con un dibujo de colores en HL al que se le suma C. Ningun salto llega aqui
	push bc			;49ed
	push de			;49ee
	push hl			;49ef
	and 01fh		;49f0
	push af			;49f2
	add a,a			;49f3
	add a,a			;49f4
	ld hl,0fa00h		;49f5
	add a,l			;49f8   ; HL + A
	ld l,a			;49f9
	jr nc,L_49FD		;49fa   ; sin pasar de pagina
	inc h			;49fc
L_49FD:
	call 00171h		;49fd   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld a,d			;4a00
	call 0f0a0h		;4a01
	ld a,e			;4a04
	call 0f0a0h		;4a05
	ld a,b			;4a08
	call 0f0a0h		;4a09
	pop af			;4a0c
	ld l,a			;4a0d
	ld h,000h		;4a0e
	add hl,hl			;4a10   ; x2
	add hl,hl			;4a11   ; x4
	add hl,hl			;4a12   ; x8
	add hl,hl			;4a13   ; x16
	ld de,0f800h		;4a14   ; la tabla de colores
	add hl,de			;4a17
	call 00171h		;4a18   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld b,010h		;4a1b   ; 16 lineas
	pop hl			;4a1d
L_4A1E:
	ld a,(hl)			;4a1e   ; el color de esta linea
	inc hl			;4a1f
	or c			;4a20   ; mas lo de C
	call 0f0a0h		;4a21
	djnz L_4A1E		;4a24   ; 16 lineas
	pop de			;4a26
	pop bc			;4a27
	ret			;4a28
quita_sprites:		; Los 32 sprites fuera de la pantalla y sus colores sin poner
	ld hl,0fa00h		;4a29
	call 00171h		;4a2c   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld b,020h		;4a2f
L_4A31:
	ld a,0d9h		;4a31   ; Y = 217
	call 0f0a0h		;4a33
	xor a			;4a36
	call 0f0a0h		;4a37
	call 0f0a0h		;4a3a
	call 0f0a0h		;4a3d
	djnz L_4A31		;4a40
	ld hl,0c02eh		;4a42   ; color desconocido en los 32
	ld a,0ffh		;4a45
	ld b,020h		;4a47
L_4A49:
	ld (hl),a			;4a49
	inc hl			;4a4a
	djnz L_4A49		;4a4b
	ret			;4a4d

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
pon_interrupcion:		; Guarda H.TIMI y pone la suya
	di			;4a4e
	ld hl,0fd9fh		;4a4f   ; 0xFD9F H.TIMI
	ld de,0c04eh		;4a52   ; 0xC04E copia del H.TIMI de antes
	ld bc,00005h		;4a55
	ldir		;4a58   ; cinco bytes
	ld a,0c3h		;4a5a   ; un `jp`
	ld hl,interrupcion		;4a5c
	ld (0fd9fh),a		;4a5f   ; 0xFD9F H.TIMI
	ld (0fda0h),hl		;4a62   ; 0xFDA0 H.TIMI: la direccion
	ld a,0ffh		;4a65   ; nada apretado
	ld (0c054h),a		;4a67   ; 0xC054 teclas: fila 7
	ld (0c055h),a		;4a6a   ; 0xC055 teclas: fila 8 y mandos
	ei			;4a6d
	ret			;4a6e
nadie_quita_interrupcion:		; Devuelve H.TIMI. Ningun salto del cartucho llega aqui
	di			;4a6f
	ld hl,0c04eh		;4a70   ; 0xC04E copia del H.TIMI de antes
	ld de,0fd9fh		;4a73   ; 0xFD9F H.TIMI
	ld bc,00005h		;4a76
	ldir		;4a79   ; cinco bytes
	ei			;4a7b
	ret			;4a7c
nadie_espera_cuadro:		; Espera un cuadro. Ningun salto del cartucho llega aqui
	push bc			;4a7d
	ld a,(0c053h)		;4a7e   ; 0xC053 contador de cuadros
	inc a			;4a81
	ld c,a			;4a82
L_4A83:
	ld a,(0c053h)		;4a83   ; 0xC053 contador de cuadros
	cp c			;4a86   ; ha cambiado?
	jr nz,L_4A83		;4a87
	pop bc			;4a89
	ret			;4a8a
interrupcion:		; Cada cuadro: teclado, mandos, musica y efectos
	push af			;4a8b
	ld a,002h		;4a8c   ; el teclado de la BIOS, siempre a punto de contar: no llega a leer teclas
	ld (0f3f6h),a		;4a8e   ; 0xF3F6 SCNCNT
	ld hl,0c053h		;4a91   ; 0xC053 contador de cuadros
	inc (hl)			;4a94   ; un cuadro mas
	ld a,007h		;4a95   ; fila 7: ESC es el bit 2 y RETURN el 7
	call 00141h		;4a97   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	ld (0c054h),a		;4a9a   ; 0xC054 teclas: fila 7
	ld a,008h		;4a9d   ; fila 8: espacio y flechas
	call 00141h		;4a9f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	ld (0c055h),a		;4aa2   ; 0xC055 teclas: fila 8 y mandos
	call mandos		;4aa5   ; mandos: Si no hay flechas ni espacio, los dos mandos valen por la fila 8
	call cuadro_musica		;4aa8   ; cuadro_musica: La musica, un cuadro
	call cuadro_fx		;4aab   ; cuadro_fx: Los efectos, un cuadro
	pop af			;4aae
	jp 0c04eh		;4aaf   ; y lo que hubiera colgado antes
mandos:		; Si no hay flechas ni espacio, los dos mandos valen por la fila 8
	ld a,(0c055h)		;4ab2   ; 0xC055 teclas: fila 8 y mandos
	cpl			;4ab5
	and 0f1h		;4ab6   ; flechas y espacio
	ret nz			;4ab8
	ld e,083h		;4ab9   ; mando 1
	ld a,00fh		;4abb
	call 00093h		;4abd   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;4ac0
	call 00096h		;4ac2   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	ld d,a			;4ac5
	ld e,0cch		;4ac6   ; mando 2
	ld a,00fh		;4ac8
	call 00093h		;4aca   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;4acd
	call 00096h		;4acf   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	and d			;4ad2   ; lo de los dos a la vez
	ld d,a			;4ad3
	and 00fh		;4ad4
	bit 0,a		;4ad6   ; arriba
	jr nz,L_4ADC		;4ad8
	set 5,a		;4ada   ; como la flecha arriba
L_4ADC:
	bit 1,a		;4adc   ; abajo
	jr nz,L_4AE2		;4ade
	set 6,a		;4ae0
L_4AE2:
	bit 2,a		;4ae2   ; izquierda
	jr nz,L_4AE8		;4ae4
	set 4,a		;4ae6
L_4AE8:
	bit 3,a		;4ae8   ; derecha
	jr nz,L_4AEE		;4aea
	set 7,a		;4aec
L_4AEE:
	and 0f0h		;4aee
	bit 4,d		;4af0   ; el disparo A
	jr nz,L_4AF6		;4af2
	set 0,a		;4af4   ; como el espacio
L_4AF6:
	or a			;4af6
	ret z			;4af7
	cpl			;4af8
	ld hl,0c055h		;4af9   ; y se mezcla con lo del teclado
	and (hl)			;4afc
	ld (hl),a			;4afd
	ret			;4afe

; ----------------------------------------------------------------------
; ===== EFECTOS DE SONIDO =====
; ----------------------------------------------------------------------
fx_flecha:		; El toque de una flecha al pasar una bola
	push ix		;4aff
	push hl			;4b01
	push de			;4b02
	push bc			;4b03
	push af			;4b04
	ld de,04b12h		;4b05   ; FX_FLECHA
	call pide_fx		;4b08   ; pide_fx: El efecto de DE, por el canal B
	pop af			;4b0b
	pop bc			;4b0c
	pop de			;4b0d
	pop hl			;4b0e
	pop ix		;4b0f
	ret			;4b11

; ----------------------------------------------------------------------
; DATOS FX_FLECHA: Efecto 3: palabra con sus pasos (0x4B22), registros del PSG
;   hasta 0xFF (2: 0x97, 3: 1, 9: 0x10, 11: 0, 12: 0x17, 13: 3) y los pasos:
;   registro, valor, cuadros. El primer paso dura siempre 1: su 8 no se lee
;   0x4b12..0x4b26  (20 bytes)
DATA_FX_FLECHA:
	defb 003h	; 4b12
	defw 04b22h	; 4b13
	defb 002h,097h,003h,001h,009h,010h,00bh,000h,00ch,017h,00dh,003h	; 4b15  ............
	defb 0ffh	; 4b21
	defb 009h,010h,008h	; 4b22
	defb 0ffh	; 4b25

; ======================================================================
; CODIGO 0x4b26..0x4b39  (19 bytes)
; ======================================================================


fx_hoyo:		; El toque de un hoyo que se enciende o se vacia, y el de un choque
	push ix		;4b26
	push hl			;4b28
	push de			;4b29
	push bc			;4b2a
	push af			;4b2b
	ld de,04b39h		;4b2c   ; FX_HOYO
	call pide_fx		;4b2f   ; pide_fx: El efecto de DE, por el canal B
	pop af			;4b32
	pop bc			;4b33
	pop de			;4b34
	pop hl			;4b35
	pop ix		;4b36
	ret			;4b38

; ----------------------------------------------------------------------
; DATOS FX_HOYO: Efecto 3, con los mismos campos: tono 0x0014, envolvente
;   0x041E
;   0x4b39..0x4b4d  (20 bytes)
DATA_FX_HOYO:
	defb 003h	; 4b39
	defw 04b49h	; 4b3a
	defb 002h,014h,003h,000h,009h,010h,00bh,01eh,00ch,004h,00dh,003h	; 4b3c  ............
	defb 0ffh	; 4b48
	defb 009h,010h,001h	; 4b49
	defb 0ffh	; 4b4c

; ======================================================================
; CODIGO 0x4b4d..0x4bc6  (121 bytes)
; ======================================================================


prepara_fx:		; Vacia las 20 fichas de efecto y suelta el PSG
	di			;4b4d
	push ix		;4b4e
	push hl			;4b50
	push de			;4b51
	push bc			;4b52
	push af			;4b53
	ld hl,0c05ah		;4b54   ; 0xC05A 20 fichas de efecto de sonido
	ld bc,000cch		;4b57   ; 204 bytes
L_4B5A:
	ld (hl),000h		;4b5a
	inc hl			;4b5c
	dec bc			;4b5d
	ld a,b			;4b5e
	or c			;4b5f   ; quedan?
	jr nz,L_4B5A		;4b60
	ld a,0ffh		;4b62   ; ningun efecto
	ld (0c122h),a		;4b64   ; 0xC122 efecto que manda (0xFF: ninguno)
	pop af			;4b67
	pop bc			;4b68
	pop de			;4b69
	pop hl			;4b6a
	pop ix		;4b6b
	ei			;4b6d
	ret			;4b6e
pide_fx:		; El efecto de DE, por el canal B
	ld b,0fdh		;4b6f   ; mezclador: abre el tono B
	jr pide_fx_1		;4b71   ; pide_fx_1: Rellena la ficha de 10 bytes que dice su primer byte
nadie_fx_ruido:		; Otra mascara: tono B y ruido B. El `jr` de 4B71 se la salta y nadie entra aqui
	ld b,0edh		;4b73   ; mezclador: tono B y ruido B
pide_fx_1:		; Rellena la ficha de 10 bytes que dice su primer byte
	ld hl,0c05ah		;4b75   ; 0xC05A 20 fichas de efecto de sonido
	di			;4b78
	ld a,(de)			;4b79
	inc de			;4b7a
	ld c,a			;4b7b
	add a,a			;4b7c   ; x5
	add a,a			;4b7d
	add a,c			;4b7e
	add a,a			;4b7f   ; x10
	add a,l			;4b80   ; HL + A
	ld l,a			;4b81
	jr nc,L_4B85		;4b82   ; sin pasar de pagina
	inc h			;4b84
L_4B85:
	ld (hl),002h		;4b85   ; nuevo
	inc hl			;4b87
	ld (hl),b			;4b88   ; la mascara del mezclador
	inc hl			;4b89
	ld a,(de)			;4b8a   ; los pasos
	ld c,a			;4b8b
	inc de			;4b8c
	ld a,(de)			;4b8d
	ld b,a			;4b8e
	inc de			;4b8f
	ld (hl),c			;4b90   ; por donde va
	inc hl			;4b91
	ld (hl),b			;4b92
	inc hl			;4b93
	ld (hl),c			;4b94   ; y donde empieza
	inc hl			;4b95
	ld (hl),b			;4b96
	inc hl			;4b97
	ld (hl),001h		;4b98   ; el primer paso dura un cuadro
	inc hl			;4b9a
	ld (hl),e			;4b9b   ; detras de los pasos, los registros del principio
	inc hl			;4b9c
	ld (hl),d			;4b9d
	ei			;4b9e
	ret			;4b9f
cuadro_fx:		; Los efectos, un cuadro
	ld a,(0c125h)		;4ba0   ; 0xC125 el PSG ya esta preparado
	or a			;4ba3
	jr z,L_4BB2		;4ba4
	call fx_elige		;4ba6   ; fx_elige: Manda el efecto en marcha de numero mas bajo
	call fx_mezclador		;4ba9   ; fx_mezclador: Abre en R#7 lo que pide el efecto
	call fx_registro		;4bac   ; fx_registro: Escribe el registro y el valor del paso
	jp fx_pasos		;4baf   ; fx_pasos: Avanza todas las fichas en marcha
L_4BB2:
	ld a,001h		;4bb2   ; la primera vez, el PSG en silencio
	ld (0c125h),a		;4bb4   ; 0xC125 el PSG ya esta preparado
	ld hl,04bc6h		;4bb7
psg_lista:		; Parejas registro, valor hasta un 0xFF
	ld a,(hl)			;4bba
	cp 0ffh		;4bbb
	ret z			;4bbd
	inc hl			;4bbe
	ld e,(hl)			;4bbf
	inc hl			;4bc0
	call 00093h		;4bc1   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	jr psg_lista		;4bc4   ; psg_lista: Parejas registro, valor hasta un 0xFF

; ----------------------------------------------------------------------
; DATOS PSG_CALLA: R#7 = 0xBF, R#9 = 0 y 0xFF
;   0x4bc6..0x4bcb  (5 bytes)
DATA_PSG_CALLA:
	defb 007h,0bfh,009h,000h,0ffh	; 4bc6

; ======================================================================
; CODIGO 0x4bcb..0x4cc9  (254 bytes)
; ======================================================================


fx_elige:		; Manda el efecto en marcha de numero mas bajo
	ld hl,0c122h		;4bcb   ; 0xC122 efecto que manda (0xFF: ninguno)
	ld ix,0c05ah		;4bce   ; 0xC05A 20 fichas de efecto de sonido
	ld b,014h		;4bd2   ; 20 fichas
L_4BD4:
	ld a,(ix+000h)		;4bd4   ; +0x00 2 nuevo, 1 suena, 0 libre
	or a			;4bd7
	jr nz,L_4BE4		;4bd8
	ld de,0000ah		;4bda   ; diez bytes por ficha
	add ix,de		;4bdd
	djnz L_4BD4		;4bdf   ; la siguiente
	ld (hl),0ffh		;4be1   ; ninguno
	ret			;4be3
L_4BE4:
	ld a,014h		;4be4   ; su numero
	sub b			;4be6
	ld c,a			;4be7
	ld a,(ix+000h)		;4be8   ; +0x00 2 nuevo, 1 suena, 0 libre
	cp 002h		;4beb   ; recien pedido: entra
	jr z,L_4BF2		;4bed
	ld a,c			;4bef
	cp (hl)			;4bf0   ; el de siempre: nada que hacer
	ret z			;4bf1
L_4BF2:
	ld (hl),c			;4bf2
	ld (ix+000h),001h		;4bf3   ; ya no es nuevo
	push ix		;4bf7   ; su ficha
	pop de			;4bf9
	push de			;4bfa
	inc hl			;4bfb
	ld (hl),e			;4bfc   ; apuntada en 0xC123
	inc hl			;4bfd
	ld (hl),d			;4bfe
	dec b			;4bff   ; los que tiene detras
	jp m,L_4C16		;4c00
	jr z,L_4C16		;4c03
L_4C05:
	ld a,(ix+00ah)		;4c05   ; +0x0A la ficha siguiente
	or a			;4c08
	jr z,L_4C0F		;4c09   ; los que suenan...
	ld (ix+00ah),001h		;4c0b   ; los demas esperan callados
L_4C0F:
	ld de,0000ah		;4c0f
	add ix,de		;4c12
	djnz L_4C05		;4c14   ; hasta el ultimo
L_4C16:
	pop ix		;4c16
	ld l,(ix+007h)		;4c18   ; sus registros del principio
	ld h,(ix+008h)		;4c1b   ; +0x08 su preparacion del PSG (alto)
L_4C1E:
	ld a,(hl)			;4c1e
	cp 0ffh		;4c1f
	ret z			;4c21
	inc hl			;4c22
	ld e,(hl)			;4c23
	inc hl			;4c24
	call 00093h		;4c25   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	jr L_4C1E		;4c28
fx_mezclador:		; Abre en R#7 lo que pide el efecto
	ld a,(0c122h)		;4c2a   ; 0xC122 efecto que manda (0xFF: ninguno)
	cp 0ffh		;4c2d
	jr z,L_4C3D		;4c2f
	ld hl,(0c123h)		;4c31   ; la mascara
	inc hl			;4c34
	ld a,007h		;4c35
	call 00096h		;4c37   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	and (hl)			;4c3a   ; los bits a 0 abren
	jr L_4C48		;4c3b
L_4C3D:
	ld a,007h		;4c3d   ; sin efecto, HL queda en 0xC122, que vale 0xFF: no cambia nada
	call 00096h		;4c3f   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	ld c,a			;4c42
	ld a,(hl)			;4c43
	cpl			;4c44
	and 03fh		;4c45   ; y el mezclador se queda como lo dejo el ultimo efecto
	or c			;4c47
L_4C48:
	ld e,a			;4c48
	ld a,007h		;4c49
	jp 00093h		;4c4b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
fx_registro:		; Escribe el registro y el valor del paso
	ld a,(0c122h)		;4c4e   ; 0xC122 efecto que manda (0xFF: ninguno)
	cp 0ffh		;4c51
	ld ix,(0c123h)		;4c53   ; 0xC123 su ficha
	ret z			;4c57
	ld l,(ix+002h)		;4c58   ; +0x02 por donde va (bajo)
	ld h,(ix+003h)		;4c5b   ; +0x03 por donde va (alto)
	ld a,(hl)			;4c5e
	inc hl			;4c5f
	ld e,(hl)			;4c60
	jp 00093h		;4c61   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
fx_pasos:		; Avanza todas las fichas en marcha
	ld ix,0c05ah		;4c64   ; 0xC05A 20 fichas de efecto de sonido
	ld c,002h		;4c68
	ld b,014h		;4c6a   ; 20 fichas
L_4C6C:
	ld a,(ix+000h)		;4c6c   ; +0x00 2 nuevo, 1 suena, 0 libre
	or a			;4c6f
	call nz,fx_paso		;4c70   ; fx_paso: Un cuadro de una ficha
	ld de,0000ah		;4c73
	add ix,de		;4c76
	djnz L_4C6C		;4c78
	ret			;4c7a
fx_paso:		; Un cuadro de una ficha: al acabar el paso, el siguiente
	ld a,(ix+006h)		;4c7b   ; +0x06 cuadros que faltan
	or a			;4c7e
	jr z,L_4C85		;4c7f
	dec (ix+006h)		;4c81   ; +0x06 cuadros que faltan
	ret			;4c84
L_4C85:
	ld e,(ix+002h)		;4c85   ; +0x02 por donde va (bajo)
	ld d,(ix+003h)		;4c88   ; +0x03 por donde va (alto)
	inc de			;4c8b   ; tres bytes por paso
	inc de			;4c8c
	inc de			;4c8d
	ld a,(de)			;4c8e
	inc a			;4c8f   ; 0xFF: se acabo
	jr z,fx_acaba		;4c90   ; fx_acaba: Tono y volumen del canal B a cero, y ficha libre
	inc a			;4c92   ; 0xFE: vuelta a empezar (ninguno de los dos lo lleva)
	jr z,fx_repite		;4c93   ; fx_repite: Al primer paso otra vez
	ld (ix+002h),e		;4c95   ; +0x02 por donde va (bajo)
	ld (ix+003h),d		;4c98   ; +0x03 por donde va (alto)
	inc de			;4c9b   ; los cuadros de este paso
	inc de			;4c9c
	ld a,(de)			;4c9d
	ld (ix+006h),a		;4c9e   ; +0x06 cuadros que faltan
	ret			;4ca1
fx_acaba:		; Tono y volumen del canal B a cero, y ficha libre
	ld a,c			;4ca2   ; C = 2: el tono B
	ld e,000h		;4ca3
	call 00093h		;4ca5   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc a			;4ca8   ; su parte alta
	call 00093h		;4ca9   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	srl a		;4cac   ; de 3 sale el 1: canal B
	add a,008h		;4cae   ; su volumen
	call 00093h		;4cb0   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld (ix+000h),000h		;4cb3   ; +0x00 2 nuevo, 1 suena, 0 libre
	ret			;4cb7
fx_repite:		; Al primer paso otra vez
	ld e,(ix+004h)		;4cb8   ; +0x04 principio (bajo)
	ld d,(ix+005h)		;4cbb   ; +0x05 principio (alto)
	ld (ix+002h),e		;4cbe   ; +0x02 por donde va (bajo)
	ld (ix+003h),d		;4cc1   ; +0x03 por donde va (alto)
	ld (ix+006h),001h		;4cc4   ; +0x06 cuadros que faltan
	ret			;4cc8

; ----------------------------------------------------------------------
; DATOS CAPAS: 32 punteros a las listas de capas, y las listas: direcciones de
;   la segunda mitad de la ROM (0x10000 + n) hasta un 0xFFFF; de una a tres
;   capas
;   0x4cc9..0x4db3  (234 bytes)
DATA_CAPAS:
	defw 04d09h,04d0dh,04d11h,04d17h,04d1fh,04d23h,04d27h,04d2bh	; 4cc9
	defw 04d33h,04d37h,04d3fh,04d47h,04d4fh,04d53h,04d5bh,04d61h	; 4cd9
	defw 04d65h,04d69h,04d71h,04d79h,04d7dh,04d81h,04d85h,04d89h	; 4ce9
	defw 04d8dh,04d91h,04d97h,04d9bh,04d9fh,04da3h,04da7h,04dabh	; 4cf9
	defw 00000h,0ffffh,00130h,0ffffh,00285h,003d5h,0ffffh,00502h	; 4d09
	defw 00625h,006f9h,0ffffh,00843h,0ffffh,009cfh,0ffffh,00a4fh	; 4d19
	defw 0ffffh,00bebh,00c5eh,00daah,0ffffh,00e96h,0ffffh,00fd4h	; 4d29
	defw 0107fh,011b8h,0ffffh,01235h,012e5h,01433h,0ffffh,014c1h	; 4d39
	defw 01516h,015fbh,0ffffh,0171dh,0ffffh,018e7h,019ddh,01a62h	; 4d49
	defw 0ffffh,01b01h,01ca4h,0ffffh,01d79h,0ffffh,01ebeh,0ffffh	; 4d59
	defw 02104h,0218fh,0226eh,0ffffh,02291h,022e0h,02359h,0ffffh	; 4d69
	defw 023a8h,0ffffh,02570h,0ffffh,0278dh,0ffffh,028d8h,0ffffh	; 4d79
	defw 029cbh,0ffffh,02b6dh,0ffffh,02ceah,02d8eh,0ffffh,02dech	; 4d89
	defw 0ffffh,02f4ah,0ffffh,030ffh,0ffffh,03290h,0ffffh,0339ah	; 4d99
	defw 0ffffh,03535h,0359dh,035c5h,0ffffh	; 4da9

; ======================================================================
; CODIGO 0x4db3..0x50ed  (826 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS VIAS =====
; ----------------------------------------------------------------------
pinta_vias:		; Pinta las capas y busca las agujas
	call pinta_capas		;4db3   ; pinta_capas: La hoja en la pagina 1 y cada capa con su color
	call 08590h		;4db6   ; b01 busca_agujas: Recorre la rejilla y hace dos listas
	ret			;4db9
descomprime_capa:		; La capa HL (segunda mitad de la ROM) a 0xC4A6, 32 x 30 casillas
	ld a,001h		;4dba   ; mitad 1 de la ROM
	call a_banco		;4dbc   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ld a,(hl)			;4dbf   ; el primer byte: el orden
	ld (0c866h),a		;4dc0   ; 0xC866 orden de la capa (bit 7: por columnas)
	inc hl			;4dc3
	ex de,hl			;4dc4
	ld a,(0c866h)		;4dc5   ; 0xC866 orden de la capa (bit 7: por columnas)
	and 080h		;4dc8   ; bit 7
	jr z,L_4DD3		;4dca
	call capa_columnas		;4dcc   ; capa_columnas: Por columnas
	call a_banco_1		;4dcf   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;4dd2
L_4DD3:
	call capa_filas		;4dd3   ; capa_filas: Por filas
	call a_banco_1		;4dd6   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;4dd9
capa_columnas:		; Por columnas
	ld hl,0c4a6h		;4dda   ; 0xC4A6 capa recien descomprimida
	ld (0c867h),hl		;4ddd   ; 0xC867 principio de la fila o columna en curso
	exx			;4de0
	ld a,(0c86ah)		;4de1   ; 0xC86A alto de la capa: 30
	ld b,a			;4de4
	exx			;4de5
capa_columnas_tira:		; Una tira: 0 acaba, 1-127 repite, 128-255 copia
	call siguiente_byte		;4de6   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	or a			;4de9
	ld b,a			;4dea
	ret z			;4deb
	jp m,L_4DFC		;4dec
	call siguiente_byte		;4def   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	inc b			;4df2   ; una mas de lo que dice
L_4DF3:
	push af			;4df3
	call pon_abajo		;4df4   ; pon_abajo: La casilla y a la de debajo
	pop af			;4df7
	djnz L_4DF3		;4df8
	jr capa_columnas_tira		;4dfa   ; capa_columnas_tira: Una tira
L_4DFC:
	res 7,b		;4dfc   ; fuera el bit de copia
	inc b			;4dfe   ; y una mas
L_4DFF:
	call siguiente_byte		;4dff   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	call pon_abajo		;4e02   ; pon_abajo: La casilla y a la de debajo
	djnz L_4DFF		;4e05
	jr capa_columnas_tira		;4e07   ; capa_columnas_tira: Una tira
pon_abajo:		; La casilla y a la de debajo; al acabar la columna, a la siguiente
	ld (hl),a			;4e09
	ld a,(0c869h)		;4e0a   ; 32 bytes hasta la fila siguiente
	add a,l			;4e0d   ; HL + A
	ld l,a			;4e0e
	jr nc,L_4E12		;4e0f   ; sin pasar de pagina
	inc h			;4e11
L_4E12:
	exx			;4e12
	djnz L_4E22		;4e13
	exx			;4e15
	ld hl,(0c867h)		;4e16   ; 0xC867 principio de la fila o columna en curso
	inc hl			;4e19   ; columna siguiente
	ld (0c867h),hl		;4e1a   ; 0xC867 principio de la fila o columna en curso
	exx			;4e1d
	ld a,(0c86ah)		;4e1e   ; 0xC86A alto de la capa: 30
	ld b,a			;4e21
L_4E22:
	exx			;4e22
	ret			;4e23
capa_filas:		; Por filas
	ld hl,0c4a6h		;4e24   ; 0xC4A6 capa recien descomprimida
	ld (0c867h),hl		;4e27   ; 0xC867 principio de la fila o columna en curso
	exx			;4e2a
	ld a,(0c869h)		;4e2b   ; 0xC869 ancho de la capa: 32
	ld b,a			;4e2e
	exx			;4e2f
capa_filas_tira:		; Una tira, igual que por columnas
	call siguiente_byte		;4e30   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	or a			;4e33
	ld b,a			;4e34
	ret z			;4e35
	jp m,L_4E46		;4e36
	call siguiente_byte		;4e39   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	inc b			;4e3c   ; una mas de lo que dice
L_4E3D:
	push af			;4e3d
	call pon_derecha		;4e3e   ; pon_derecha: La casilla y a la de al lado
	pop af			;4e41
	djnz L_4E3D		;4e42
	jr capa_filas_tira		;4e44   ; capa_filas_tira: Una tira, igual que por columnas
L_4E46:
	res 7,b		;4e46   ; fuera el bit de copia
	inc b			;4e48   ; y una mas
L_4E49:
	call siguiente_byte		;4e49   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	call pon_derecha		;4e4c   ; pon_derecha: La casilla y a la de al lado
	djnz L_4E49		;4e4f
	jr capa_filas_tira		;4e51   ; capa_filas_tira: Una tira, igual que por columnas
pon_derecha:		; La casilla y a la de al lado; al acabar la fila, a la siguiente
	ld (hl),a			;4e53
	inc hl			;4e54
	exx			;4e55
	djnz L_4E6C		;4e56
	exx			;4e58
	ld hl,(0c867h)		;4e59   ; 0xC867 principio de la fila o columna en curso
	ld a,(0c869h)		;4e5c   ; la fila siguiente
	add a,l			;4e5f   ; HL + A
	ld l,a			;4e60
	jr nc,L_4E64		;4e61   ; sin pasar de pagina
	inc h			;4e63
L_4E64:
	ld (0c867h),hl		;4e64   ; 0xC867 principio de la fila o columna en curso
	exx			;4e67
	ld a,(0c869h)		;4e68   ; 0xC869 ancho de la capa: 32
	ld b,a			;4e6b
L_4E6C:
	exx			;4e6c
	ret			;4e6d
pinta_capas:		; La hoja en la pagina 1 y cada capa con su color
	ld a,001h		;4e6e   ; pagina 1
	ld (0faf6h),a		;4e70   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;4e73   ; SETPAG
	call 0015fh		;4e77   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call hoja_a_vram		;4e7a   ; la hoja de casillas
	ld a,000h		;4e7d   ; pagina 0
	ld (0faf6h),a		;4e7f   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;4e82   ; SETPAG
	call 0015fh		;4e86   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld a,(0c86bh)		;4e89   ; 0xC86B escenario que se dibuja
	ld h,000h		;4e8c
	ld l,a			;4e8e
	add hl,hl			;4e8f   ; palabras
	ld de,04cc9h		;4e90   ; 0x4CC9 tabla CAPAS
	add hl,de			;4e93
	ld e,(hl)			;4e94
	inc hl			;4e95
	ld d,(hl)			;4e96
	ld ix,00000h		;4e97
	add ix,de		;4e9b
	ld l,(ix+000h)		;4e9d   ; +0x00 la direccion de la capa
	inc ix		;4ea0   ; la parte alta
	ld h,(ix+000h)		;4ea2   ; +0x00 la direccion de la capa
	inc ix		;4ea5
	call descomprime_capa		;4ea7   ; la primera capa
	call pinta_capa		;4eaa   ; y a la pantalla
	ld l,(ix+000h)		;4ead   ; +0x00 la direccion de la capa
	inc ix		;4eb0
	ld h,(ix+000h)		;4eb2   ; +0x00 la direccion de la capa
	inc ix		;4eb5
	ld a,h			;4eb7
	cp 0ffh		;4eb8   ; 0xFF: no hay mas
	ret z			;4eba
	push ix		;4ebb
	call descomprime_capa		;4ebd   ; la segunda
	ld a,001h		;4ec0   ; pagina 1
	ld (0faf6h),a		;4ec2   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;4ec5   ; SETPAG
	call 0015fh		;4ec9   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call 088f8h		;4ecc   ; la hoja, tenida de azul
	ld a,000h		;4ecf   ; pagina 0
	ld (0faf6h),a		;4ed1   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;4ed4   ; SETPAG
	call 0015fh		;4ed8   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call pinta_capa		;4edb   ; pinta_capa: Las 26 filas de la capa, cada 8 puntos
	pop ix		;4ede
	ld l,(ix+000h)		;4ee0   ; +0x00 la direccion de la capa
	inc ix		;4ee3
	ld h,(ix+000h)		;4ee5   ; +0x00 la direccion de la capa
	inc ix		;4ee8
	ld a,h			;4eea
	cp 0ffh		;4eeb
	ret z			;4eed   ; no hay tercera
	call descomprime_capa		;4eee   ; la tercera
	ld a,001h		;4ef1   ; pagina 1
	ld (0faf6h),a		;4ef3   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;4ef6   ; SETPAG
	call 0015fh		;4efa   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call hoja_a_vram		;4efd   ; la hoja otra vez como era
	call 089cch		;4f00   ; y tenida de rojo
	ld a,000h		;4f03   ; pagina 0
	ld (0faf6h),a		;4f05   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;4f08   ; SETPAG
	call 0015fh		;4f0c   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call pinta_capa		;4f0f   ; pinta_capa: Las 26 filas de la capa, cada 8 puntos
	ret			;4f12
pinta_capa:		; Las 26 filas de la capa, cada 8 puntos
	ld de,0c4e6h		;4f13   ; 0xC4E6 capa, desde su tercera fila
	ld hl,00000h		;4f16   ; desde la esquina
	ld c,01ah		;4f19   ; 26 filas
L_4F1B:
	push hl			;4f1b
	ld b,020h		;4f1c   ; 32 casillas
L_4F1E:
	push bc			;4f1e
	ld a,(de)			;4f1f
	call pinta_casilla		;4f20   ; pinta_casilla: La casilla A en
	ld a,008h		;4f23   ; 8 puntos a la derecha, en puntos de SCREEN 5
	add a,h			;4f25
	ld h,a			;4f26
	inc de			;4f27
	pop bc			;4f28
	djnz L_4F1E		;4f29
	pop hl			;4f2b
	ld a,008h		;4f2c   ; 8 lineas abajo
	add a,l			;4f2e
	ld l,a			;4f2f
	dec c			;4f30
	jr nz,L_4F1B		;4f31
	ret			;4f33
pinta_azules:		; Las agujas azules, en la postura que tengan
	ld ix,0cb34h		;4f34   ; 0xCB34 agujas azules: X, Y y sus dos figuras
L_4F38:
	ld a,(ix+000h)		;4f38   ; +0x00 X (0: se acabo)
	or a			;4f3b   ; X = 0: se acabo la lista
	ret z			;4f3c
	add a,a			;4f3d   ; x2
	add a,a			;4f3e   ; x4
	add a,a			;4f3f   ; x8
	ld e,a			;4f40   ; E = X en puntos
	inc ix		;4f41
	ld a,(ix+000h)		;4f43   ; Y
	inc ix		;4f46
	add a,a			;4f48   ; x2
	add a,a			;4f49   ; x4
	add a,a			;4f4a   ; x8
	ld c,a			;4f4b   ; C = linea
	ld b,000h		;4f4c
	ld a,(0cc3dh)		;4f4e   ; la figura de la otra postura esta en el byte siguiente
	or a			;4f51
	jr z,L_4F56		;4f52
	inc ix		;4f54
L_4F56:
	ld a,(ix+000h)		;4f56   ; +0x00 X (0: se acabo)
	inc ix		;4f59
	call pinta_aguja		;4f5b   ; pinta_aguja: La figura A de la fila de debajo de la pantalla, en las dos paginas
	ld a,(0cc3dh)		;4f5e   ; 0xCC3D postura de las agujas azules
	or a			;4f61
	jr nz,L_4F38		;4f62
	inc ix		;4f64   ; se salta la que no toca
	jr L_4F38		;4f66
pinta_rojas:		; Las agujas rojas, en la postura que tengan
	ld ix,0cbb8h		;4f68   ; 0xCBB8 agujas rojas: X, Y y sus dos figuras
L_4F6C:
	ld a,(ix+000h)		;4f6c   ; +0x00 X (0: se acabo)
	or a			;4f6f
	ret z			;4f70
	add a,a			;4f71   ; x2
	add a,a			;4f72   ; x4
	add a,a			;4f73   ; x8
	ld e,a			;4f74   ; E = X en puntos
	inc ix		;4f75
	ld a,(ix+000h)		;4f77   ; +0x00 X (0: se acabo)
	inc ix		;4f7a
	add a,a			;4f7c   ; x2
	add a,a			;4f7d   ; x4
	add a,a			;4f7e   ; x8
	ld c,a			;4f7f   ; C = linea
	ld b,000h		;4f80
	ld a,(0cc3ch)		;4f82   ; cual de sus dos figuras
	or a			;4f85
	jr z,L_4F8A		;4f86
	inc ix		;4f88
L_4F8A:
	ld a,(ix+000h)		;4f8a   ; +0x00 X (0: se acabo)
	inc ix		;4f8d
	call pinta_aguja		;4f8f   ; pinta_aguja: La figura A de la fila de debajo de la pantalla, en las dos paginas
	ld a,(0cc3ch)		;4f92   ; 0xCC3C postura de las agujas rojas
	or a			;4f95
	jr nz,L_4F6C		;4f96
	inc ix		;4f98   ; se salta la que no toca
	jr L_4F6C		;4f9a
pinta_aguja:		; La figura A de la fila de debajo de la pantalla, en las dos paginas: la que se ve y la limpia
	add a,a			;4f9c   ; x2
	ld l,a			;4f9d
	add a,a			;4f9e
	add a,l			;4f9f   ; x6
	add a,a			;4fa0   ; x12: el byte de la hoja
	ld d,a			;4fa1
	ld h,000h		;4fa2
	ld l,0d4h		;4fa4   ; linea 212 de la pagina 0
	push hl			;4fa6
	push de			;4fa7
	push bc			;4fa8
	call calca_figura		;4fa9   ; en la que se ve
	pop bc			;4fac
	pop de			;4fad
	pop hl			;4fae
	ld b,001h		;4faf   ; y en la 1, de donde se recupera el fondo
	call calca_figura		;4fb1   ; calca_figura: LMMM transparente de 24 x 12 puntos
	ret			;4fb4
nadie_dibujo_a:		; `dibujo` de 12 x 12 desde la primera mitad. Ningun salto llega aqui
	ld a,000h		;4fb5   ; mitad 0 de la ROM
	call a_banco		;4fb7   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;4fba
	call dibujo_12		;4fbb   ; dibujo_12: Un dibujo de 12 x 12
	call a_banco_1		;4fbe   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;4fc1
nadie_dibujo_b:		; Y desde la segunda. Ningun salto llega aqui
	ld a,001h		;4fc2   ; mitad 1 de la ROM
	call a_banco		;4fc4   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;4fc7
	call dibujo_12		;4fc8   ; dibujo_12: Un dibujo de 12 x 12
	call a_banco_1		;4fcb   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;4fce
dibujo_alto:		; `dibujo` desde la primera mitad de la ROM
	ld a,000h		;4fcf   ; mitad 0 de la ROM
	call a_banco		;4fd1   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;4fd4
	call dibujo		;4fd5   ; dibujo: Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM
	call a_banco_1		;4fd8   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;4fdb
nadie_dibujo_c:		; Y desde la segunda. Ningun salto llega aqui
	ld a,001h		;4fdc   ; mitad 1 de la ROM
	call a_banco		;4fde   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;4fe1
	call dibujo		;4fe2   ; dibujo: Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM
	call a_banco_1		;4fe5   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;4fe8
pinta_sombras:		; Vacia la rejilla y pinta las sombras de las vias; de paso, une las capas en la rejilla
	ld hl,0c126h		;4fe9   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	ld (hl),000h		;4fec
	ld d,h			;4fee
	ld e,l			;4fef
	inc de			;4ff0
	ld bc,00380h		;4ff1   ; 897 bytes
	ldir		;4ff4
	ld a,0c0h		;4ff6   ; 0xC0: la marca de cruce de la primera capa
	ld (0c86ch),a		;4ff8   ; 0xC86C marca de los cruces de esta capa
	ld a,001h		;4ffb   ; pagina 1
	ld (0faf6h),a		;4ffd   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;5000   ; SETPAG
	call 0015fh		;5004   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	call hoja_sombras		;5007   ; la hoja, toda de color 3
	ld a,000h		;500a   ; pagina 0
	ld (0faf6h),a		;500c   ; 0xFAF6 ACPAGE: pagina donde se escribe
	ld ix,0013dh		;500f   ; SETPAG
	call 0015fh		;5013   ; BIOS EXTROM - Calls a routine in SUB-ROM. Most common way | EXTROM: la rutina de la SUBROM que lleva IX
	ld a,020h		;5016
	ld (0c869h),a		;5018   ; 0xC869 ancho de la capa: 32
	ld a,01eh		;501b
	ld (0c86ah),a		;501d   ; 0xC86A alto de la capa: 30
	ld a,(0c86bh)		;5020   ; 0xC86B escenario que se dibuja
	ld h,000h		;5023
	ld l,a			;5025
	add hl,hl			;5026
	ld de,04cc9h		;5027   ; las listas de capas
	add hl,de			;502a
	ld e,(hl)			;502b
	inc hl			;502c
	ld d,(hl)			;502d
	ld ix,00000h		;502e
	add ix,de		;5032
L_5034:
	ld l,(ix+000h)		;5034   ; +0x00 la direccion de la capa
	inc ix		;5037
	ld h,(ix+000h)		;5039   ; +0x00 la direccion de la capa
	inc ix		;503c
	ld a,h			;503e
	cp 0ffh		;503f   ; 0xFF: no hay mas
	jr z,L_5056		;5041
	call descomprime_capa		;5043   ; descomprime_capa: La capa HL
	call sombra_capa		;5046   ; su sombra
	call une_capa		;5049   ; y a la rejilla
	ld a,(0c86ch)		;504c   ; 0xC86C marca de los cruces de esta capa
	add a,010h		;504f   ; 0x10 mas por capa
	ld (0c86ch),a		;5051   ; 0xC86C marca de los cruces de esta capa
	jr L_5034		;5054
L_5056:
	ret			;5056
sombra_capa:		; Como `pinta_capa`, seis puntos mas abajo y a la derecha, y 25 filas
	ld de,0c4e6h		;5057   ; 0xC4E6 capa, desde su tercera fila
	ld h,006h		;505a   ; X = 6
	ld l,006h		;505c   ; Y = 6
	ld c,019h		;505e   ; 25 filas
L_5060:
	push hl			;5060
	ld b,020h		;5061
L_5063:
	push bc			;5063
	ld a,(de)			;5064
	call pinta_casilla		;5065   ; pinta_casilla: La casilla A en
	ld a,008h		;5068   ; ocho puntos a la derecha
	add a,h			;506a
	ld h,a			;506b
	inc de			;506c
	pop bc			;506d   ; queda la fila?
	djnz L_5063		;506e
	pop hl			;5070
	ld a,008h		;5071   ; ocho lineas abajo
	add a,l			;5073
	ld l,a			;5074
	dec c			;5075   ; 25 filas
	jr nz,L_5060		;5076
	ret			;5078
une_capa:		; Pasa la capa a la rejilla; donde ya habia via, apunta un cruce
	ld hl,0c4e6h		;5079   ; 0xC4E6 capa, desde su tercera fila
	ld de,0c126h		;507c   ; 0xC126 rejilla de la partida: 32 x 28 casillas
	ld bc,00380h		;507f   ; 896 casillas
L_5082:
	ld a,(hl)			;5082
	or a			;5083   ; nada en esta capa
	jr z,L_5098		;5084
	ld a,(de)			;5086
	or a			;5087   ; sitio libre
	jr z,L_5096		;5088
	ld a,(hl)			;508a
	and 00fh		;508b   ; la figura de la via de arriba
	push bc			;508d
	ld b,a			;508e
	ld a,(0c86ch)		;508f   ; 0xC86C marca de los cruces de esta capa
	add a,b			;5092   ; mas la marca de la capa: 0xD0 o 0xE0
	pop bc			;5093
	jr L_5097		;5094
L_5096:
	ld a,(hl)			;5096
L_5097:
	ld (de),a			;5097
L_5098:
	inc hl			;5098
	inc de			;5099
	dec bc			;509a
	ld a,b			;509b
	or c			;509c   ; quedan?
	jr nz,L_5082		;509d
	ret			;509f
pinta_casilla:		; La casilla A en (H, L). Busca su figura en la hoja: fila = nible alto, columna = bajo
	or a			;50a0
	ret z			;50a1
	push de			;50a2
	push hl			;50a3
	cp 080h		;50a4   ; desde 0x80, por tabla
	jr nc,figura_rara		;50a6   ; figura_rara: Las casillas de 0x80 en adelante
	cp 020h		;50a8   ; de 0x20 a 0x5F: las 16 de la fila 2
	jr c,L_50B8		;50aa
	cp 060h		;50ac
	jr nc,L_50B6		;50ae   ; de 0x60 a 0x7F: las filas 3 y 4
	and 00fh		;50b0
	add a,020h		;50b2
	jr L_50B8		;50b4
L_50B6:
	sub 030h		;50b6
L_50B8:
	ld e,h			;50b8
	ld b,000h		;50b9
	ld c,l			;50bb
	ld d,a			;50bc
	srl a		;50bd
	srl a		;50bf
	srl a		;50c1
	srl a		;50c3
	and 00fh		;50c5
	add a,a			;50c7   ; x2
	ld h,a			;50c8
	add a,a			;50c9   ; x4
	add a,h			;50ca   ; x6
	add a,a			;50cb   ; x12: la linea
	ld l,a			;50cc
	ld a,d			;50cd
	and 00fh		;50ce
	add a,a			;50d0   ; x2
	ld h,a			;50d1
	add a,a			;50d2   ; x4
	add a,h			;50d3   ; x6
	add a,a			;50d4   ; x12: el byte
	ld d,a			;50d5
	ld h,001h		;50d6   ; en la pagina 1
	call calca_figura		;50d8   ; calca_figura: LMMM transparente de 24 x 12 puntos
	pop hl			;50db
	pop de			;50dc
	ret			;50dd
figura_rara:		; Las casillas de 0x80 en adelante
	push hl			;50de
	ld hl,050edh		;50df
	sub 080h		;50e2
	add a,l			;50e4   ; HL + A
	ld l,a			;50e5
	jr nc,L_50E9		;50e6   ; sin pasar de pagina
	inc h			;50e8
L_50E9:
	ld a,(hl)			;50e9
	pop hl			;50ea
	jr L_50B8		;50eb

; ----------------------------------------------------------------------
; DATOS FIGURAS_80: Figura de la hoja para las casillas 0x80 a 0x9C
;   0x50ed..0x510a  (29 bytes)
DATA_FIGURAS_80:
	defb 013h,004h,004h,002h,002h,05dh,05eh,06fh,06ch,06dh,06eh,06fh,060h,062h,062h,060h	; 50ed  .....]^olmno`bb`
	defb 074h,075h,063h,063h,061h,061h,000h,000h,07ah,07bh,078h,079h,000h	; 50fd  tuccaa..z{xy.

; ======================================================================
; CODIGO 0x510a..0x567f  (1397 bytes)
; ======================================================================


hoja_a_vram:		; Descomprime la hoja (ROM 0x08000) en la pagina 1
	ld hl,08000h		;510a
	ld a,000h		;510d   ; mitad 0 de la ROM
	call a_banco		;510f   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;5112
	ld hl,00000h		;5113
	call 00171h		;5116   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
L_5119:
	call siguiente_byte		;5119   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	or a			;511c   ; control
	ld b,a			;511d
	jr z,L_512D		;511e   ; 0: se acabo
	jp m,L_5131		;5120   ; bit 7: copia
	call siguiente_byte		;5123   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
L_5126:
	call 0f0a0h		;5126   ; repite
	djnz L_5126		;5129
	jr L_5119		;512b
L_512D:
	call a_banco_1		;512d   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;5130
L_5131:
	res 7,b		;5131
L_5133:
	call siguiente_byte		;5133   ; copia
	call 0f0a0h		;5136
	djnz L_5133		;5139
	jr L_5119		;513b
hoja_sombras:		; La misma hoja, con todo lo que no sea fondo del color 3
	ld hl,08000h		;513d
	ld a,000h		;5140   ; mitad 0 de la ROM
	call a_banco		;5142   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;5145
	ld hl,00000h		;5146
	call 00171h		;5149   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
L_514C:
	call siguiente_byte		;514c   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	or a			;514f   ; control
	ld b,a			;5150
	jr z,L_5163		;5151
	jp m,L_5167		;5153
	call siguiente_byte		;5156   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	call a_sombra		;5159   ; el byte, en negro sombra
L_515C:
	call 0f0a0h		;515c   ; repite
	djnz L_515C		;515f
	jr L_514C		;5161
L_5163:
	call a_banco_1		;5163   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;5166
L_5167:
	res 7,b		;5167
L_5169:
	call siguiente_byte		;5169   ; copia
	call a_sombra		;516c   ; a_sombra: Cada nible que no sea 0 pasa a 3
	call 0f0a0h		;516f
	djnz L_5169		;5172
	jr L_514C		;5174
a_sombra:		; Cada nible que no sea 0 pasa a 3
	or a			;5176
	ret z			;5177
	push af			;5178
	and 00fh		;5179
	jr z,L_5185		;517b
	pop af			;517d
	and 0f0h		;517e
	jr z,L_5189		;5180
	ld a,033h		;5182   ; los dos
	ret			;5184
L_5185:
	pop af			;5185
	ld a,030h		;5186   ; solo el de la izquierda
	ret			;5188
L_5189:
	ld a,003h		;5189   ; solo el de la derecha
	ret			;518b
nadie_dibujo_12:		; Un dibujo de 12 x 12 que pinta de 0 lo que no es transparente. Ningun salto llega aqui
	ld c,00ch		;518c
L_518E:
	push hl			;518e
	push de			;518f
	ld de,0c871h		;5190   ; 0xC871 una linea leida de la VRAM
	ld b,00ch		;5193
	call 0016eh		;5195   ; BIOS NSETRD - Same function as SETRD (with 16-bit VRAM-address) | NSETRD
L_5198:
	call 0f0a3h		;5198
	ld (de),a			;519b
	inc de			;519c
	djnz L_5198		;519d
	pop de			;519f
	push bc			;51a0
	call 00171h		;51a1   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld hl,0c871h		;51a4   ; 0xC871 una linea leida de la VRAM
	ld b,00ch		;51a7
L_51A9:
	ld a,(de)			;51a9   ; el byte del dibujo
	and 0f0h		;51aa
	cp 0f0h		;51ac
	jr z,L_51BC		;51ae
	ld a,(de)			;51b0
	and 00fh		;51b1
	cp 00fh		;51b3   ; 0xF: transparente
	jr nz,L_51CB		;51b5
	ld a,(hl)			;51b7   ; el derecho de debajo
	and 00fh		;51b8
	jr L_51CC		;51ba
L_51BC:
	ld a,(de)			;51bc   ; el izquierdo es transparente
	and 00fh		;51bd
	cp 00fh		;51bf
	jr z,L_51C8		;51c1
	ld a,(hl)			;51c3
	and 0f0h		;51c4   ; el izquierdo de debajo
	jr L_51CC		;51c6
L_51C8:
	ld a,(hl)			;51c8
	jr L_51CC		;51c9
L_51CB:
	xor a			;51cb   ; nada transparente: negro
L_51CC:
	call 0f0a0h		;51cc   ; vuelve a la VRAM
	inc de			;51cf
	inc hl			;51d0
	djnz L_51A9		;51d1   ; doce bytes
	pop bc			;51d3
	pop hl			;51d4
	inc h			;51d5   ; linea siguiente
	dec c			;51d6   ; doce lineas
	jr nz,L_518E		;51d7
	ret			;51d9
dibujo_12:		; Un dibujo de 12 x 12; solo lo llaman dos rutinas a las que no llega nadie
	ld a,00ch		;51da
	ld (0c86dh),a		;51dc   ; 0xC86D alto del dibujo
	ld (0c86eh),a		;51df   ; 0xC86E ancho del dibujo, en bytes
	ld a,(0c86dh)		;51e2   ; 0xC86D alto del dibujo
	ld c,a			;51e5
L_51E6:
	push hl			;51e6
	push de			;51e7
	ld de,0c871h		;51e8   ; 0xC871 una linea leida de la VRAM
	ld b,00ch		;51eb
	call 0016eh		;51ed   ; BIOS NSETRD - Same function as SETRD (with 16-bit VRAM-address) | NSETRD
L_51F0:
	call 0f0a3h		;51f0
	ld (de),a			;51f3
	inc de			;51f4
	djnz L_51F0		;51f5
	pop de			;51f7
	push bc			;51f8
	call 00171h		;51f9   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld hl,0c871h		;51fc   ; 0xC871 una linea leida de la VRAM
	ld b,00ch		;51ff
L_5201:
	ld a,(de)			;5201   ; el byte del dibujo
	and 0f0h		;5202
	cp 0f0h		;5204
	jr z,L_5219		;5206
	ld a,(de)			;5208   ; 0xF: transparente
	and 00fh		;5209   ; el derecho es transparente?
	cp 00fh		;520b
	jr nz,L_522D		;520d
	ld a,(de)			;520f
	and 0f0h		;5210
	ld c,a			;5212   ; el izquierdo del dibujo
	ld a,(hl)			;5213
	and 00fh		;5214   ; y el derecho de debajo
	or c			;5216
	jr L_522E		;5217
L_5219:
	ld a,(de)			;5219   ; el izquierdo es transparente
	and 00fh		;521a
	ld c,a			;521c
	ld a,(de)			;521d
	and 00fh		;521e   ; y el derecho?
	cp 00fh		;5220
	jr z,L_522A		;5222
	ld a,(hl)			;5224
	and 0f0h		;5225   ; el izquierdo de debajo
	or c			;5227
	jr L_522E		;5228
L_522A:
	ld a,(hl)			;522a   ; los dos transparentes
	jr L_522E		;522b
L_522D:
	ld a,(de)			;522d
L_522E:
	call 0f0a0h		;522e   ; vuelve a la VRAM
	inc de			;5231   ; punto siguiente del dibujo
	inc hl			;5232
	djnz L_5201		;5233   ; doce bytes
	pop bc			;5235
	pop hl			;5236
	inc h			;5237   ; linea siguiente
	dec c			;5238
	jr nz,L_51E6		;5239
	ret			;523b
dibujo:		; Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM (DE) a la VRAM (HL); el color 15 es transparente
	ld a,(0c86dh)		;523c   ; 0xC86D alto del dibujo
	ld c,a			;523f
L_5240:
	push hl			;5240
	push de			;5241
	ld de,0c871h		;5242   ; 0xC871 una linea leida de la VRAM
	ld a,(0c86eh)		;5245   ; 0xC86E ancho del dibujo, en bytes
	ld b,a			;5248
	call 0016eh		;5249   ; BIOS NSETRD - Same function as SETRD (with 16-bit VRAM-address) | lee la linea que hay debajo
L_524C:
	call 0f0a3h		;524c
	ld (de),a			;524f
	inc de			;5250
	djnz L_524C		;5251
	pop de			;5253
	push bc			;5254
	call 00171h		;5255   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | y la escribe otra vez
	ld hl,0c871h		;5258   ; 0xC871 una linea leida de la VRAM
	ld a,(0c86eh)		;525b   ; 0xC86E ancho del dibujo, en bytes
	ld b,a			;525e
L_525F:
	ld a,(de)			;525f
	and 0f0h		;5260
	cp 0f0h		;5262   ; el nible de la izquierda es transparente
	jr z,L_5277		;5264
	ld a,(de)			;5266
	and 00fh		;5267
	cp 00fh		;5269   ; el de la derecha es transparente
	jr nz,L_528B		;526b
	ld a,(de)			;526d
	and 0f0h		;526e
	ld c,a			;5270   ; el del dibujo
	ld a,(hl)			;5271
	and 00fh		;5272   ; el de debajo
	or c			;5274
	jr L_528C		;5275
L_5277:
	ld a,(de)			;5277   ; el derecho del dibujo
	and 00fh		;5278
	ld c,a			;527a
	ld a,(de)			;527b   ; tambien es transparente?
	and 00fh		;527c
	cp 00fh		;527e   ; los dos transparentes
	jr z,L_5288		;5280
	ld a,(hl)			;5282
	and 0f0h		;5283
	or c			;5285
	jr L_528C		;5286
L_5288:
	ld a,(hl)			;5288
	jr L_528C		;5289
L_528B:
	ld a,(de)			;528b
L_528C:
	call 0f0a0h		;528c
	inc de			;528f
	inc hl			;5290
	djnz L_525F		;5291
	pop bc			;5293
	pop hl			;5294
	inc h			;5295   ; linea siguiente
	dec c			;5296
	jr nz,L_5240		;5297
	ret			;5299

; ----------------------------------------------------------------------
; ===== EL TABLERO =====
; ----------------------------------------------------------------------
tablero:		; Fondo, recuadros y rotulo del escenario; ficha de 33 bytes en FICHAS
	ld a,(0c86bh)		;529a   ; 0xC86B escenario que se dibuja
	ld l,a			;529d
	ld h,000h		;529e
	add hl,hl			;52a0
	ld de,08b4ch		;52a1   ; 0x8B4C tabla FICHAS
	add hl,de			;52a4
	ld a,(hl)			;52a5
	inc hl			;52a6
	ld h,(hl)			;52a7
	ld l,a			;52a8
	ld a,(hl)			;52a9
	ld b,001h		;52aa
	ld d,a			;52ac
	and 002h		;52ad   ; bit 1: que fondo
	jr nz,L_52B3		;52af
	ld b,000h		;52b1
L_52B3:
	ld c,000h		;52b3
	ld a,d			;52b5
	and 001h		;52b6   ; bit 0: que paleta
	jr z,L_52BC		;52b8
	ld c,001h		;52ba
L_52BC:
	ld a,c			;52bc
	ld (0c8deh),a		;52bd   ; 0xC8DE cual de las dos paletas
	ld a,b			;52c0
	add a,a			;52c1   ; 0 o 1, por cuatro
	add a,a			;52c2
	add a,004h		;52c3   ; las imagenes 4 a 7 o las 8 a 11
	ld (0c8ddh),a		;52c5   ; 0xC8DD primera de las cuatro imagenes del fondo
	push hl			;52c8
	ld a,(0c8ddh)		;52c9   ; 0xC8DD primera de las cuatro imagenes del fondo
	call imagen_a_ram		;52cc   ; arriba a la izquierda
	ld de,08000h		;52cf   ; desde la RAM 0x8000
	ld hl,00000h		;52d2   ; a la linea 0x00, byte 0x00
	call vuelca_cuarto		;52d5   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,(0c8ddh)		;52d8   ; 0xC8DD primera de las cuatro imagenes del fondo
	inc a			;52db
	call imagen_a_ram		;52dc   ; arriba a la derecha
	ld de,08000h		;52df   ; desde la RAM 0x8000
	ld hl,00080h		;52e2   ; a la linea 0x00, byte 0x80
	call vuelca_cuarto		;52e5   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,(0c8ddh)		;52e8   ; 0xC8DD primera de las cuatro imagenes del fondo
	add a,002h		;52eb
	call imagen_a_ram		;52ed   ; imagen_a_ram: Descomprime la imagen A de IMAGENES en la RAM de 0x8000
	ld de,08000h		;52f0   ; desde la RAM 0x8000
	ld hl,06a00h		;52f3   ; linea 106
	call vuelca_cuarto		;52f6   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,(0c8ddh)		;52f9   ; 0xC8DD primera de las cuatro imagenes del fondo
	add a,003h		;52fc
	call imagen_a_ram		;52fe   ; imagen_a_ram: Descomprime la imagen A de IMAGENES en la RAM de 0x8000
	ld de,08000h		;5301   ; desde la RAM 0x8000
	ld hl,06a80h		;5304   ; abajo a la derecha
	call vuelca_cuarto		;5307   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	call a_banco_1		;530a   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	pop hl			;530d
	ex de,hl			;530e
	ld ix,00001h		;530f   ; los recuadros
	add ix,de		;5313
	call recuadros		;5315   ; recuadros: Cuatro filas de 45 lineas y una de 32
	call rotulo		;5318   ; y el rotulo
	call a_banco_1		;531b   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;531e
recuadros:		; Cuatro filas de 45 lineas y una de 32
	ld hl,00000h		;531f
	ld b,004h		;5322
L_5324:
	push bc			;5324
	call recuadros_fila		;5325   ; recuadros_fila: Medio recuadro, cinco enteros y otro medio, de 45 lineas
	ld de,02d00h		;5328   ; 45 lineas mas abajo
	add hl,de			;532b
	pop bc			;532c
	djnz L_5324		;532d
	call recuadros_abajo		;532f   ; la fila de abajo
	ret			;5332
recuadros_fila:		; Medio recuadro, cinco enteros y otro medio, de 45 lineas
	push hl			;5333
	ld a,(ix+000h)		;5334   ; +0x00 el recuadro que toca
	inc ix		;5337
	ld (0c86fh),a		;5339   ; el primero vale tambien para el ultimo: el tablero sigue por los lados
	or a			;533c
	jr z,L_5354		;533d
	ld a,00fh		;533f   ; 30 puntos
	ld (0c8dfh),a		;5341   ; 0xC8DF ancho del recuadro, en bytes
	ld a,02dh		;5344   ; 45 lineas
	ld (0c8e0h),a		;5346   ; 0xC8E0 alto del recuadro
	push hl			;5349
	call recuadro_borde		;534a   ; recuadro_borde: Una linea entera de color 3
	call recuadro_medio		;534d   ; recuadro_medio: Lineas de relleno
	call recuadro_borde		;5350   ; recuadro_borde: Una linea entera de color 3
	pop hl			;5353
L_5354:
	ld de,0000fh		;5354
	add hl,de			;5357
	ld a,02dh		;5358
	ld (0c8dfh),a		;535a   ; 0xC8DF ancho del recuadro, en bytes
	ld a,02dh		;535d
	ld (0c8e0h),a		;535f   ; 0xC8E0 alto del recuadro
	ld b,005h		;5362   ; cinco
L_5364:
	ld a,(ix+000h)		;5364   ; +0x00 el recuadro que toca
	inc ix		;5367
	or a			;5369
	jr z,L_5379		;536a
	push bc			;536c
	push hl			;536d
	call recuadro_borde		;536e   ; recuadro_borde: Una linea entera de color 3
	call recuadro_medio		;5371   ; recuadro_medio: Lineas de relleno
	call recuadro_borde		;5374   ; recuadro_borde: Una linea entera de color 3
	pop hl			;5377
	pop bc			;5378
L_5379:
	ld de,0002dh		;5379
	add hl,de			;537c   ; 90 puntos
	djnz L_5364		;537d
	ld a,(0c86fh)		;537f   ; 0xC86F el recuadro del borde se pinta
	or a			;5382
	jr z,L_5398		;5383
	ld a,010h		;5385   ; 32 puntos
	ld (0c8dfh),a		;5387   ; 0xC8DF ancho del recuadro, en bytes
	ld a,02dh		;538a
	ld (0c8e0h),a		;538c   ; 0xC8E0 alto del recuadro
	call recuadro_borde		;538f   ; recuadro_borde: Una linea entera de color 3
	call recuadro_medio		;5392   ; recuadro_medio: Lineas de relleno
	call recuadro_borde		;5395   ; recuadro_borde: Una linea entera de color 3
L_5398:
	pop hl			;5398
	ret			;5399
recuadros_abajo:		; Lo mismo, de 32 lineas
	push hl			;539a
	ld a,(ix+000h)		;539b   ; +0x00 el recuadro que toca
	inc ix		;539e
	ld (0c86fh),a		;53a0   ; 0xC86F el recuadro del borde se pinta
	or a			;53a3
	jr z,L_53BB		;53a4
	ld a,00fh		;53a6   ; 30 puntos
	ld (0c8dfh),a		;53a8   ; 0xC8DF ancho del recuadro, en bytes
	ld a,020h		;53ab   ; 32 lineas
	ld (0c8e0h),a		;53ad   ; 0xC8E0 alto del recuadro
	push hl			;53b0
	call recuadro_borde		;53b1   ; recuadro_borde: Una linea entera de color 3
	call recuadro_medio		;53b4   ; recuadro_medio: Lineas de relleno
	call recuadro_borde		;53b7   ; recuadro_borde: Una linea entera de color 3
	pop hl			;53ba
L_53BB:
	ld de,0000fh		;53bb
	add hl,de			;53be
	ld a,02dh		;53bf
	ld (0c8dfh),a		;53c1   ; 0xC8DF ancho del recuadro, en bytes
	ld a,020h		;53c4
	ld (0c8e0h),a		;53c6   ; 0xC8E0 alto del recuadro
	ld b,005h		;53c9   ; cinco
L_53CB:
	ld a,(ix+000h)		;53cb   ; +0x00 el recuadro que toca
	inc ix		;53ce
	or a			;53d0
	jr z,L_53E0		;53d1
	push bc			;53d3
	push hl			;53d4
	call recuadro_borde		;53d5   ; recuadro_borde: Una linea entera de color 3
	call recuadro_medio		;53d8   ; recuadro_medio: Lineas de relleno
	call recuadro_borde		;53db   ; recuadro_borde: Una linea entera de color 3
	pop hl			;53de
	pop bc			;53df
L_53E0:
	ld de,0002dh		;53e0
	add hl,de			;53e3
	djnz L_53CB		;53e4
	ld a,(0c86fh)		;53e6   ; 0xC86F el recuadro del borde se pinta
	or a			;53e9
	jr z,L_53FF		;53ea
	ld a,010h		;53ec   ; 32 puntos
	ld (0c8dfh),a		;53ee   ; 0xC8DF ancho del recuadro, en bytes
	ld a,020h		;53f1
	ld (0c8e0h),a		;53f3   ; 0xC8E0 alto del recuadro
	call recuadro_borde		;53f6   ; recuadro_borde: Una linea entera de color 3
	call recuadro_medio		;53f9   ; recuadro_medio: Lineas de relleno
	call recuadro_borde		;53fc   ; recuadro_borde: Una linea entera de color 3
L_53FF:
	pop hl			;53ff
	ret			;5400
recuadro_medio:		; Lineas de relleno: bordes de color 3 y dentro color 1
	ld a,(0c8e0h)		;5401   ; 0xC8E0 alto del recuadro
	dec a			;5404
	dec a			;5405
	ld c,a			;5406
L_5407:
	call 00171h		;5407   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
	ld a,033h		;540a   ; el borde
	call 0f0a0h		;540c
	ld a,(0c8dfh)		;540f   ; 0xC8DF ancho del recuadro, en bytes
	dec a			;5412
	dec a			;5413
	ld b,a			;5414
L_5415:
	ld a,011h		;5415   ; el relleno
	call 0f0a0h		;5417
	djnz L_5415		;541a
	ld a,033h		;541c   ; el borde
	call 0f0a0h		;541e
	inc h			;5421
	dec c			;5422
	jr nz,L_5407		;5423
	ret			;5425
recuadro_borde:		; Una linea entera de color 3
	ld a,(0c8dfh)		;5426   ; 0xC8DF ancho del recuadro, en bytes
	ld b,a			;5429
	call 00171h		;542a   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
L_542D:
	ld a,033h		;542d
	call 0f0a0h		;542f
	djnz L_542D		;5432
	inc h			;5434
	ret			;5435
rotulo:		; El rotulo ARCTIC, donde diga la ficha; con X = 0 no hay
	ld a,(ix+000h)		;5436   ; +0x00 el sitio del rotulo
	or a			;5439
	ret z			;543a
	ld a,06ch		;543b   ; 216 puntos
	ld (0c86eh),a		;543d   ; 0xC86E ancho del dibujo, en bytes
	ld a,01fh		;5440   ; 31 lineas
	ld (0c86dh),a		;5442   ; 0xC86D alto del dibujo
	ld b,(ix+000h)		;5445   ; +0x00 el sitio del rotulo
	inc ix		;5448
	ld a,(ix+000h)		;544a   ; +0x00 el sitio del rotulo
	ld l,b			;544d
	ld h,a			;544e
	add hl,hl			;544f   ; por 8: de casillas a bytes y lineas
	add hl,hl			;5450   ; x4
	add hl,hl			;5451   ; x8
	ld de,0f1fah		;5452   ; ROM 0x0F1FA
	ex de,hl			;5455
	call dibujo_alto		;5456   ; dibujo_alto: `dibujo` desde la primera mitad de la ROM
	ret			;5459
cartel_derrota:		; El cartel TRY AGAIN! / HIT SPACE KEY, en el centro
	ld a,057h		;545a   ; 174 puntos
	ld (0c86eh),a		;545c   ; 0xC86E ancho del dibujo, en bytes
	ld a,022h		;545f   ; 34 lineas
	ld (0c86dh),a		;5461   ; 0xC86D alto del dibujo
	ld a,001h		;5464   ; en la segunda mitad de la ROM
	ld hl,04000h		;5466
	ld de,05f54h		;5469   ; linea 95, byte 0x54
	call a_banco		;546c   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;546f
	call dibujo		;5470   ; dibujo: Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM
	call a_banco_1		;5473   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;5476
rotulo_tiempo:		; El rotulo donde va el tiempo
	ld a,040h		;5477   ; 128 puntos
	ld (0c86eh),a		;5479   ; 0xC86E ancho del dibujo, en bytes
	ld a,00ch		;547c   ; 12 lineas
	ld (0c86dh),a		;547e   ; 0xC86D alto del dibujo
	ld a,001h		;5481   ; mitad 1 de la ROM
	ld hl,04b8eh		;5483
	ld de,07854h		;5486   ; linea 120, byte 0x54
	call a_banco		;5489   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;548c
	call dibujo		;548d   ; dibujo: Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM
	call a_banco_1		;5490   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;5493
titulo:		; La pantalla de presentacion, en SCREEN 8. A = 0 para jugar, 1 para la lista de melodias
	call apaga		;5494   ; apaga: Sin sprites y con la pantalla apagada
	ld a,(0f3dfh)		;5497   ; 0xF3DF copia de R#0
	and 0f1h		;549a
	or 00eh		;549c   ; M3, M4 y M5: SCREEN 8
	ld c,000h		;549e   ; R#0x00
	ld b,a			;54a0   ; el valor
	call 00047h		;54a1   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	xor a			;54a4
	call imagen_a_ram		;54a5   ; cuarto 0
	ld de,08000h		;54a8   ; desde la RAM 0x8000
	ld hl,00000h		;54ab   ; a la linea 0x00, byte 0x00
	call vuelca_cuarto		;54ae   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,001h		;54b1
	call imagen_a_ram		;54b3   ; cuarto 1
	ld de,08000h		;54b6   ; desde la RAM 0x8000
	ld hl,00080h		;54b9   ; a la linea 0x00, byte 0x80
	call vuelca_cuarto		;54bc   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,002h		;54bf
	call imagen_a_ram		;54c1   ; cuarto 2
	ld de,08000h		;54c4   ; desde la RAM 0x8000
	ld hl,06a00h		;54c7   ; a la linea 0x6A, byte 0x00
	call vuelca_cuarto		;54ca   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,003h		;54cd
	call imagen_a_ram		;54cf   ; cuarto 3
	ld de,08000h		;54d2   ; desde la RAM 0x8000
	ld hl,06a80h		;54d5   ; a la linea 0x6A, byte 0x80
	call vuelca_cuarto		;54d8   ; vuelca_cuarto: 128 x 106 bytes de la RAM
	ld a,(0f3e0h)		;54db   ; 0xF3E0 copia de R#1
	set 6,a		;54de   ; se enciende con todo pintado
	ld c,001h		;54e0   ; R#0x01
	ld b,a			;54e2   ; el valor
	call 00047h		;54e3   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	call a_banco_1		;54e6   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
titulo_espera:		; Espacio: a jugar. Flecha izquierda: a la lista de melodias
	ld a,(0c055h)		;54e9   ; 0xC055 teclas: fila 8 y mandos
	bit 4,a		;54ec   ; bit 4: izquierda
	jr z,titulo_melodias		;54ee   ; titulo_melodias: Se ha pulsado la izquierda
	ld a,(0c055h)		;54f0   ; 0xC055 teclas: fila 8 y mandos
	bit 0,a		;54f3   ; bit 0: espacio
	jr nz,titulo_espera		;54f5   ; titulo_espera: Espacio
	xor a			;54f7
	ret			;54f8
titulo_melodias:		; Se ha pulsado la izquierda
	ld a,001h		;54f9
	ret			;54fb
vuelca_cuarto:		; 128 x 106 bytes de la RAM (0x8000) a la VRAM
	ld c,06ah		;54fc
L_54FE:
	ld b,080h		;54fe   ; 128 bytes por linea
	call 00171h		;5500   ; BIOS NSTWRT - Same function as SETWRT (with 16-bit VRAM-address) | NSTWRT
L_5503:
	ld a,(de)			;5503
	call 0f0a0h		;5504
	inc de			;5507
	djnz L_5503		;5508
	inc h			;550a   ; linea siguiente
	dec c			;550b
	jr nz,L_54FE		;550c
	ret			;550e
tiempo:		; El tiempo que se ha tardado: HH MM SS
	call rotulo_tiempo		;550f   ; rotulo_tiempo: El rotulo donde va el tiempo
	ld hl,07977h		;5512   ; linea 121, byte 0x77
	ld ix,0ca2ah		;5515   ; 0xCA2A la hora leida: HH MM SS, una cifra por byte
	ld b,003h		;5519   ; tres parejas
L_551B:
	push bc			;551b
	ld a,(ix+000h)		;551c   ; +0x00 la cifra
	push hl			;551f
	call cifra		;5520   ; cifra: La cifra A
	pop hl			;5523
	ld de,00005h		;5524   ; 10 puntos hasta la segunda cifra
	add hl,de			;5527
	inc ix		;5528
	ld a,(ix+000h)		;552a   ; +0x00 la cifra
	push hl			;552d
	call cifra		;552e   ; cifra: La cifra A
	pop hl			;5531
	ld de,00008h		;5532   ; 16 hasta la pareja siguiente
	add hl,de			;5535
	inc ix		;5536
	pop bc			;5538
	djnz L_551B		;5539
	ret			;553b

; ----------------------------------------------------------------------
; ===== IMAGENES DE UN CUARTO DE PANTALLA =====
; ----------------------------------------------------------------------
imagen_a_ram:		; Descomprime la imagen A de IMAGENES en la RAM de 0x8000
	add a,a			;553c
	ld c,a			;553d   ; x2
	add a,a			;553e
	add a,c			;553f   ; x6
	ld hl,0567fh		;5540   ; 0x567F tabla IMAGENES
	add a,l			;5543   ; HL + A
	ld l,a			;5544
	jr nc,L_5548		;5545   ; sin pasar de pagina
	inc h			;5547
L_5548:
	ld a,(hl)			;5548   ; orden
	inc hl			;5549
	ld (0c8e1h),a		;554a   ; 0xC8E1 la imagen va por filas
	ld a,(hl)			;554d   ; bytes por fila
	inc hl			;554e
	ld (0c8e2h),a		;554f   ; 0xC8E2 bytes por fila
	ld a,(hl)			;5552   ; filas
	inc hl			;5553
	ld (0c8e3h),a		;5554   ; 0xC8E3 filas
	ld e,(hl)			;5557   ; direccion
	inc hl			;5558
	ld d,(hl)			;5559
	inc hl			;555a
	ld a,(hl)			;555b   ; mitad de la ROM
	ex de,hl			;555c
	call a_banco		;555d   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;5560
	ld a,(0c8e1h)		;5561   ; 0xC8E1 la imagen va por filas
	or a			;5564   ; el orden de la imagen
	jr nz,L_556C		;5565   ; 0: por columnas
	call imagen_columnas		;5567   ; por columnas
	jr L_556F		;556a
L_556C:
	call imagen_filas		;556c   ; por filas
L_556F:
	ld a,(0c001h)		;556f   ; y deja la RAM en la ventana, para leerla de ahi
	ld h,080h		;5572   ; en la ventana 0x8000
	call 00024h		;5574   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;5577
	ret			;5578
imagen_columnas:		; Por columnas; va cambiando la ventana entre la ROM y la RAM
	ld hl,08000h		;5579
	ld (0c867h),hl		;557c   ; 0xC867 principio de la fila o columna en curso
	exx			;557f
	ld a,(0c8e3h)		;5580   ; 0xC8E3 filas
	ld b,a			;5583
	exx			;5584
L_5585:
	push de			;5585
	push hl			;5586
	ld a,(0c000h)		;5587   ; para leer: el cartucho
	ld h,080h		;558a   ; en la ventana 0x8000
	call 00024h		;558c   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;558f
	pop hl			;5590
	pop de			;5591
	call siguiente_byte		;5592   ; control
	or a			;5595
	ld b,a			;5596
	ret z			;5597   ; 0: se acabo
	jp m,L_55B8		;5598   ; bit 7: copia
	call siguiente_byte		;559b   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	push de			;559e
	push af			;559f
	push bc			;55a0
	push hl			;55a1
	ld a,(0c001h)		;55a2   ; para escribir: la RAM
	ld h,080h		;55a5   ; en la ventana 0x8000
	call 00024h		;55a7   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;55aa
	pop hl			;55ab
	pop bc			;55ac
	pop af			;55ad
L_55AE:
	push af			;55ae   ; repite
	call imagen_abajo		;55af   ; imagen_abajo: Un byte y a la fila de debajo
	pop af			;55b2
	djnz L_55AE		;55b3
	pop de			;55b5
	jr L_5585		;55b6
L_55B8:
	res 7,b		;55b8
	push bc			;55ba
	push hl			;55bb
	ld hl,0c8e4h		;55bc   ; los bytes pasan por 0xC8E4: la ROM y la RAM no se ven a la vez
L_55BF:
	call siguiente_byte		;55bf   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	ld (hl),a			;55c2
	inc hl			;55c3
	djnz L_55BF		;55c4
	push de			;55c6
	ld a,(0c001h)		;55c7   ; 0xC001 ranura de la RAM en 0x8000
	ld h,080h		;55ca   ; y la RAM
	call 00024h		;55cc   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;55cf
	pop de			;55d0
	pop hl			;55d1
	pop bc			;55d2
	push de			;55d3
	ld de,0c8e4h		;55d4   ; desde el paso intermedio
L_55D7:
	ld a,(de)			;55d7
	inc de			;55d8
	call imagen_abajo		;55d9   ; imagen_abajo: Un byte y a la fila de debajo
	djnz L_55D7		;55dc
	pop de			;55de
	jr L_5585		;55df
imagen_abajo:		; Un byte y a la fila de debajo
	ld (hl),a			;55e1
	ld a,(0c8e2h)		;55e2   ; 0xC8E2 bytes por fila
	add a,l			;55e5   ; HL + A
	ld l,a			;55e6
	jr nc,L_55EA		;55e7   ; sin pasar de pagina
	inc h			;55e9
L_55EA:
	exx			;55ea
	djnz L_55FA		;55eb
	exx			;55ed
	ld hl,(0c867h)		;55ee   ; columna siguiente
	inc hl			;55f1
	ld (0c867h),hl		;55f2   ; 0xC867 principio de la fila o columna en curso
	exx			;55f5
	ld a,(0c8e3h)		;55f6   ; 0xC8E3 filas
	ld b,a			;55f9
L_55FA:
	exx			;55fa
	ret			;55fb
imagen_filas:		; Lo mismo, por filas
	ld hl,08000h		;55fc
	ld (0c867h),hl		;55ff   ; 0xC867 principio de la fila o columna en curso
	exx			;5602
	ld a,(0c8e2h)		;5603   ; 0xC8E2 bytes por fila
	ld b,a			;5606
	exx			;5607
L_5608:
	push de			;5608
	push hl			;5609
	ld a,(0c000h)		;560a   ; para leer: el cartucho
	ld h,080h		;560d   ; en la ventana 0x8000
	call 00024h		;560f   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;5612
	pop hl			;5613
	pop de			;5614
	call siguiente_byte		;5615   ; control
	or a			;5618
	ld b,a			;5619
	ret z			;561a   ; 0: se acabo
	jp m,L_563B		;561b
	call siguiente_byte		;561e   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	push de			;5621
	push af			;5622
	push bc			;5623
	push hl			;5624
	ld a,(0c001h)		;5625   ; 0xC001 ranura de la RAM en 0x8000
	ld h,080h		;5628   ; para escribir: la RAM
	call 00024h		;562a   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;562d
	pop hl			;562e
	pop bc			;562f
	pop af			;5630
L_5631:
	push af			;5631
	call imagen_derecha		;5632   ; imagen_derecha: Un byte y al de al lado
	pop af			;5635
	djnz L_5631		;5636
	pop de			;5638
	jr L_5608		;5639
L_563B:
	res 7,b		;563b
	push bc			;563d
	push hl			;563e
	ld hl,0c8e4h		;563f   ; el paso intermedio
L_5642:
	call siguiente_byte		;5642   ; siguiente_byte: Lee en A el byte al que apunta DE y avanza
	ld (hl),a			;5645
	inc hl			;5646
	djnz L_5642		;5647
	push de			;5649
	ld a,(0c001h)		;564a   ; 0xC001 ranura de la RAM en 0x8000
	ld h,080h		;564d   ; en la ventana 0x8000
	call 00024h		;564f   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	ei			;5652
	pop de			;5653
	pop hl			;5654
	pop bc			;5655
	push de			;5656
	ld de,0c8e4h		;5657   ; 0xC8E4 tanda de bytes leida de la ROM
L_565A:
	ld a,(de)			;565a   ; copia
	inc de			;565b
	call imagen_derecha		;565c   ; imagen_derecha: Un byte y al de al lado
	djnz L_565A		;565f
	pop de			;5661
	jr L_5608		;5662
imagen_derecha:		; Un byte y al de al lado
	ld (hl),a			;5664
	inc hl			;5665
	exx			;5666
	djnz L_567D		;5667
	exx			;5669
	ld hl,(0c867h)		;566a   ; fila siguiente
	ld a,(0c8e2h)		;566d   ; 0xC8E2 bytes por fila
	add a,l			;5670   ; HL + A
	ld l,a			;5671
	jr nc,L_5675		;5672   ; sin pasar de pagina
	inc h			;5674
L_5675:
	ld (0c867h),hl		;5675   ; 0xC867 principio de la fila o columna en curso
	exx			;5678
	ld a,(0c8e2h)		;5679   ; 0xC8E2 bytes por fila
	ld b,a			;567c
L_567D:
	exx			;567d
	ret			;567e

; ----------------------------------------------------------------------
; DATOS IMAGENES: 12 fichas: orden (0 columnas, 1 filas), bytes por fila,
;   filas, direccion lineal (3 bytes). 0 a 3, el titulo; 4 a 7, el fondo de
;   las galaxias; 8 a 11, el de los asteroides
;   0x567f..0x56c7  (72 bytes)
DATA_IMAGENES:
	defb 000h	; 567f
	defb 080h	; 5680
	defb 06ah	; 5681
	defb 08bh,0a6h,000h	; 5682
	defb 000h	; 5685
	defb 080h	; 5686
	defb 06ah	; 5687
	defb 085h,0b3h,000h	; 5688
	defb 001h	; 568b
	defb 080h	; 568c
	defb 06ah	; 568d
	defb 040h,0c5h,000h	; 568e
	defb 001h	; 5691
	defb 080h	; 5692
	defb 06ah	; 5693
	defb 00fh,0cdh,000h	; 5694
	defb 001h	; 5697
	defb 080h	; 5698
	defb 06ah	; 5699
	defb 000h,080h,001h	; 569a
	defb 001h	; 569d
	defb 080h	; 569e
	defb 06ah	; 569f
	defb 0ebh,094h,001h	; 56a0
	defb 001h	; 56a3
	defb 080h	; 56a4
	defb 06ah	; 56a5
	defb 04ah,0a4h,001h	; 56a6
	defb 001h	; 56a9
	defb 080h	; 56aa
	defb 06ah	; 56ab
	defb 03eh,0b3h,001h	; 56ac
	defb 001h	; 56af
	defb 080h	; 56b0
	defb 06ah	; 56b1
	defb 065h,0c4h,001h	; 56b2
	defb 001h	; 56b5
	defb 080h	; 56b6
	defb 06ah	; 56b7
	defb 001h,0d5h,001h	; 56b8
	defb 001h	; 56bb
	defb 080h	; 56bc
	defb 06ah	; 56bd
	defb 000h,050h,001h	; 56be
	defb 001h	; 56c1
	defb 080h	; 56c2
	defb 06ah	; 56c3
	defb 065h,05ch,001h	; 56c4

; ======================================================================
; CODIGO 0x56c7..0x5829  (354 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MENU CONFIG (ESC) =====
; ----------------------------------------------------------------------
config:		; Quita las bolas, abre el cuadro y espera las flechas
	ld a,(0ca27h)		;56c7   ; para saber si al cerrar ha cambiado
	ld (0c964h),a		;56ca   ; 0xC964 escenario al abrir CONFIG
	call 0a1b2h		;56cd   ; el fondo donde estaban las bolas
	ld a,00dh		;56d0   ; la musiquilla de abrir
	call toca_musica		;56d2   ; toca_musica: Empieza la melodia A
	ld a,058h		;56d5   ; 176 puntos
	ld (0c86eh),a		;56d7   ; 0xC86E ancho del dibujo, en bytes
	ld a,050h		;56da   ; 80 lineas
	ld (0c86dh),a		;56dc   ; 0xC86D alto del dibujo
	ld a,000h		;56df   ; mitad 0 de la ROM
	ld hl,0d35ah		;56e1   ; ROM 0x0D35A
	ld de,00000h		;56e4
	call a_banco		;56e7   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;56ea
	call dibujo		;56eb   ; dibujo: Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM
	call a_banco_1		;56ee   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	call config_escenario		;56f1   ; el escenario
	call config_velocidad		;56f4   ; y la velocidad
config_bucle:		; Una vuelta: arriba y abajo, el escenario; derecha e izquierda, la velocidad; ESC, cerrar
	call pausa_corta		;56f7   ; pausa_corta: Unas 0x2000 vueltas de bucle
	ld a,(0c055h)		;56fa   ; 0xC055 teclas: fila 8 y mandos
	bit 7,a		;56fd   ; derecha
	jr z,config_rapido		;56ff   ; config_rapido: Derecha
	ld a,(0c055h)		;5701   ; 0xC055 teclas: fila 8 y mandos
	bit 6,a		;5704   ; abajo
	jr z,config_menos		;5706   ; config_menos: Abajo
	ld a,(0c055h)		;5708   ; 0xC055 teclas: fila 8 y mandos
	bit 5,a		;570b   ; arriba
	jr z,config_mas		;570d   ; config_mas: Arriba
	ld a,(0c055h)		;570f   ; 0xC055 teclas: fila 8 y mandos
	bit 4,a		;5712   ; izquierda
	jr z,config_lento		;5714   ; config_lento: Izquierda
	ld a,(0c054h)		;5716   ; 0xC054 teclas: fila 7
	bit 2,a		;5719   ; ESC
	jr z,config_cierra		;571b   ; config_cierra: Musiquilla, borra el cuadro con el fondo limpio de la pagina 1 y vuelv
	jr config_bucle		;571d   ; config_bucle: Una vuelta
pausa_corta:		; Unas 0x2000 vueltas de bucle
	ld bc,02000h		;571f
L_5722:
	dec bc			;5722
	ld a,b			;5723
	or c			;5724   ; quedan?
	jr nz,L_5722		;5725
	ret			;5727
L_5728:
	call config_escenario		;5728   ; config_escenario: El numero de escenario, en decimal
	jr config_bucle		;572b   ; config_bucle: Una vuelta
L_572D:
	call config_velocidad		;572d   ; config_velocidad: La velocidad, en decimal
	jr config_bucle		;5730   ; config_bucle: Una vuelta
config_lento:		; Izquierda: velocidad menos 1, hasta 1
	ld a,(0ca52h)		;5732   ; 0xCA52 velocidad (1 a 3)
	cp 001h		;5735
	jr z,L_572D		;5737
	dec a			;5739
	ld (0ca52h),a		;573a   ; 0xCA52 velocidad (1 a 3)
	jr L_572D		;573d
nadie_config_3:		; Velocidad 3: dar la vuelta por abajo. Ningun salto llega aqui
	ld a,003h		;573f
	ld (0ca52h),a		;5741   ; 0xCA52 velocidad (1 a 3)
	jr L_572D		;5744
config_rapido:		; Derecha: velocidad mas 1, hasta 3
	ld a,(0ca52h)		;5746   ; 0xCA52 velocidad (1 a 3)
	cp 003h		;5749
	jr z,L_572D		;574b
	inc a			;574d
	ld (0ca52h),a		;574e   ; 0xCA52 velocidad (1 a 3)
	jr L_572D		;5751
nadie_config_0:		; Velocidad 0: dar la vuelta por arriba. Ningun salto llega aqui
	xor a			;5753
	ld (0ca52h),a		;5754   ; 0xCA52 velocidad (1 a 3)
	jr L_572D		;5757
config_menos:		; Abajo: escenario menos 1, hasta 0
	ld a,(0ca27h)		;5759   ; 0xCA27 numero de escenario (0 a 30)
	or a			;575c
	jr z,L_5728		;575d
	dec a			;575f
	ld (0ca27h),a		;5760   ; 0xCA27 numero de escenario (0 a 30)
	jr L_5728		;5763
nadie_config_12:		; Escenario 12: dar la vuelta por abajo, de cuando habia 13. Ningun salto llega aqui
	ld a,00ch		;5765   ; doce
	ld (0ca27h),a		;5767   ; 0xCA27 numero de escenario (0 a 30)
	jr L_5728		;576a
config_mas:		; Arriba: escenario mas 1, hasta 30
	ld a,(0ca27h)		;576c   ; 0xCA27 numero de escenario (0 a 30)
	cp 01eh		;576f
	jr z,L_5728		;5771
	inc a			;5773
	ld (0ca27h),a		;5774   ; 0xCA27 numero de escenario (0 a 30)
	jr L_5728		;5777
nadie_config_e0:		; Escenario 0: dar la vuelta por arriba. Ningun salto llega aqui
	xor a			;5779
	ld (0ca27h),a		;577a   ; 0xCA27 numero de escenario (0 a 30)
	jr L_5728		;577d
config_cierra:		; Musiquilla, borra el cuadro con el fondo limpio de la pagina 1 y vuelve
	ld a,00eh		;577f   ; melodia 14
	call toca_musica		;5781   ; toca_musica: Empieza la melodia A
	ld bc,03000h		;5784
L_5787:
	dec bc			;5787
	ld a,b			;5788
	or c			;5789   ; quedan?
	jr nz,L_5787		;578a
	ld h,000h		;578c   ; de la pagina 1, linea 256
	ld l,080h		;578e
	ld d,058h		;5790
	ld e,0a8h		;5792
	ld b,000h		;5794
	ld c,000h		;5796
	call copia_lineal		;5798   ; 176 x 80 puntos a la esquina
	ld a,(0c964h)		;579b   ; 0xC964 escenario al abrir CONFIG
	ld b,a			;579e
	ld a,(0ca27h)		;579f   ; 0xCA27 numero de escenario (0 a 30)
	sub b			;57a2   ; si es el mismo escenario
	jp z,08089h		;57a3   ; empieza otra vez sin volver a pintar
	jp 0803ch		;57a6   ; si no, lo carga
config_escenario:		; El numero de escenario, en decimal
	ld h,01ah		;57a9
	ld l,08ah		;57ab
	ld d,02ah		;57ad
	ld e,08fh		;57af
	ld b,01ah		;57b1
	ld c,00ah		;57b3
	call copia_lineal		;57b5   ; borra las cifras de antes
	ld a,(0ca27h)		;57b8   ; 0xCA27 numero de escenario (0 a 30)
	call a_bcd		;57bb   ; a_bcd: A en decimal, dos cifras
	ld hl,0141ah		;57be   ; linea 20, byte 0x1A
	call dos_cifras		;57c1   ; dos_cifras: Las dos cifras BCD de A en HL
	ret			;57c4
config_velocidad:		; La velocidad, en decimal
	ld h,01ah		;57c5
	ld l,097h		;57c7
	ld d,02ah		;57c9
	ld e,09ch		;57cb
	ld b,01ah		;57cd
	ld c,017h		;57cf
	call copia_lineal		;57d1   ; borra las cifras de antes
	ld a,(0ca52h)		;57d4   ; 0xCA52 velocidad (1 a 3)
	call a_bcd		;57d7   ; a_bcd: A en decimal, dos cifras
	ld hl,02e1ah		;57da   ; linea 46, byte 0x1A
	call dos_cifras		;57dd   ; dos_cifras: Las dos cifras BCD de A en HL
	ret			;57e0
dos_cifras:		; Las dos cifras BCD de A en HL
	ld d,a			;57e1
	srl a		;57e2   ; la de las decenas
	srl a		;57e4
	srl a		;57e6
	srl a		;57e8
	push hl			;57ea
	push de			;57eb
	call cifra		;57ec   ; cifra: La cifra A
	pop de			;57ef
	pop hl			;57f0
	ld a,005h		;57f1   ; 10 puntos a la derecha
	add a,l			;57f3   ; HL + A
	ld l,a			;57f4
	jr nc,L_57F8		;57f5   ; sin pasar de pagina
	inc h			;57f7
L_57F8:
	ld a,d			;57f8
	and 00fh		;57f9   ; la de las unidades
	call cifra		;57fb   ; cifra: La cifra A
	ret			;57fe
cifra:		; La cifra A (0 a 9), de 16 x 10 puntos, en HL
	push hl			;57ff
	add a,a			;5800
	ld hl,05829h		;5801   ; 0x5829 tabla CIFRAS
	add a,l			;5804   ; HL + A
	ld l,a			;5805
	jr nc,L_5809		;5806   ; sin pasar de pagina
	inc h			;5808
L_5809:
	ld a,(hl)			;5809
	inc hl			;580a
	ld h,(hl)			;580b
	ld l,a			;580c
	ld de,0eedah		;580d   ; las cifras, en ROM 0x0EEDA
	add hl,de			;5810
	ld a,008h		;5811   ; 16 puntos
	ld (0c86eh),a		;5813   ; 0xC86E ancho del dibujo, en bytes
	ld a,00ah		;5816   ; 10 lineas
	ld (0c86dh),a		;5818   ; 0xC86D alto del dibujo
	ld a,000h		;581b   ; mitad 0 de la ROM
	pop de			;581d
	call a_banco		;581e   ; a_banco: De direccion lineal a banco puesto y HL en la ventana
	ex de,hl			;5821
	call dibujo		;5822   ; dibujo: Un dibujo sin comprimir de C86E bytes por C86D lineas, de la ROM
	call a_banco_1		;5825   ; a_banco_1: Vuelve a poner el cartucho y el banco 1, el del codigo
	ret			;5828

; ----------------------------------------------------------------------
; DATOS CIFRAS: Donde empieza cada cifra: de 80 en 80 bytes
;   0x5829..0x583d  (20 bytes)
DATA_CIFRAS:
	defw 00000h,00050h,000a0h,000f0h,00140h,00190h,001e0h,00230h,00280h,002d0h	; 5829

; ======================================================================
; CODIGO 0x583d..0x5856  (25 bytes)
; ======================================================================


a_bcd:		; A en decimal, dos cifras
	ld b,000h		;583d
L_583F:
	sub 00ah		;583f
	jr c,L_584B		;5841   ; no queda ninguna decena
	push af			;5843
	ld a,b			;5844
	add a,010h		;5845   ; una decena mas
	ld b,a			;5847
	pop af			;5848
	jr L_583F		;5849
L_584B:
	add a,00ah		;584b   ; lo que se ha quitado de mas
	or a			;584d
	jr z,L_5854		;584e
L_5850:
	inc b			;5850
	dec a			;5851
	jr nz,L_5850		;5852
L_5854:
	ld a,b			;5854
	ret			;5855

; ----------------------------------------------------------------------
; DATOS PARTITURAS: 14 punteros: 12 melodias y las dos musiquillas de CONFIG
;   0x5856..0x5872  (28 bytes)
DATA_PARTITURAS:
	defw 058b0h,0610ah,0669dh,0673fh,068abh,06a1bh,06b71h	; 5856
	defw 06d84h,06f67h,0715ah,07337h,074e9h,076f0h,0771ch	; 5864

; ----------------------------------------------------------------------
; DATOS INSTRUMENTOS: 14 punteros a los instrumentos de cada partitura
;   0x5872..0x588e  (28 bytes)
DATA_INSTRUMENTOS:
	defw 0588eh,060f3h,06687h,0671eh,0687fh,069fah,06b45h	; 5872
	defw 06d58h,06f3bh,0712eh,0730bh,074bdh,076dah,076dah	; 5880

; ----------------------------------------------------------------------
; DATOS INST_01: Instrumentos de ARCTIC MAIN BGM: 3 de 11 bytes y 1 bytes
;   sueltos
;   0x588e..0x58b0  (34 bytes)
DATA_INST_01:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,008h,004h,002h	; 588e  ......7....
	defb 00eh,00fh,000h,001h,00dh,005h,01eh,000h,008h,003h,002h	; 5899  ...........
	defb 00dh,00eh,000h,001h,00ch,007h,02dh,000h,000h,008h,003h	; 58a4  ......-....
	defb 002h	; 58af

; ----------------------------------------------------------------------
; DATOS MEL_01: ARCTIC MAIN BGM: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x58b0..0x60f3  (2115 bytes)
DATA_MEL_01:
	defb 054h,031h,02ah,030h,052h,034h,030h,052h,032h,030h,052h,031h,030h,04fh,034h,024h,042h,05bh,04fh,035h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h	; 58b0  T1*0R40R20R10O4$B[O5D10R$ERE20F1
	defb 030h,044h,044h,033h,043h,037h,04fh,034h,024h,042h,031h,030h,04fh,035h,043h,044h,046h,032h,030h,024h,045h,031h,030h,04fh,034h,041h,024h,042h,035h,052h,024h,042h	; 58d0  0DD3C7O4$B10O5CDF20$E10O4A$B5R$B
	defb 032h,030h,042h,031h,030h,04fh,035h,043h,035h,052h,043h,032h,030h,023h,043h,031h,030h,044h,035h,052h,043h,052h,044h,052h,024h,045h,052h,044h,032h,030h,043h,031h	; 58f0  20B10O5C5RC20#C10D5RCRDR$ERD20C1
	defb 030h,04fh,034h,024h,042h,035h,04fh,035h,043h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h,030h,044h,044h,033h,043h,037h,04fh,034h,042h,035h,052h	; 5910  0O4$B5O5CD10R$ERE20F10DD3C7O4B5R
	defb 04fh,035h,043h,052h,044h,052h,046h,032h,030h,024h,045h,031h,030h,04fh,034h,041h,035h,052h,024h,042h,031h,030h,04fh,035h,024h,042h,035h,052h,024h,042h,052h,024h	; 5930  O5CRDRF20$E10O4A5R$B10O5$B5R$BR$
	defb 042h,052h,043h,031h,030h,047h,035h,052h,047h,052h,047h,052h,04fh,034h,024h,042h,052h,024h,042h,052h,04fh,035h,044h,032h,043h,033h,04fh,034h,024h,042h,035h,04fh	; 5950  BRC10G5RGRGRO4$BR$BRO5D2C3O4$B5O
	defb 035h,043h,044h,04fh,034h,024h,042h,032h,030h,052h,031h,030h,024h,042h,035h,04fh,035h,044h,046h,031h,030h,052h,045h,04fh,036h,043h,035h,052h,04fh,035h,024h,024h	; 5970  5CDO4$B20R10$B5O5DF10REO6C5RO5$$
	defb 045h,032h,030h,044h,04fh,034h,042h,031h,030h,04fh,035h,043h,047h,04fh,034h,024h,024h,042h,031h,035h,04fh,035h,043h,032h,04fh,034h,042h,033h,041h,031h,030h,041h	; 5990  E20DO4B10O5CGO4$$B15O5C2O4B3A10A
	defb 04fh,035h,043h,046h,052h,045h,052h,04fh,036h,043h,035h,052h,04fh,035h,024h,024h,045h,032h,030h,044h,031h,030h,052h,024h,042h,047h,045h,046h,041h,04fh,036h,043h	; 59b0  O5CFRERO6C5RO5$$E20D10R$BGEFAO6C
	defb 035h,052h,043h,052h,052h,031h,030h,04fh,035h,043h,035h,04fh,034h,024h,042h,041h,047h,046h,045h,046h,043h,046h,041h,04fh,035h,043h,052h,043h,052h,052h,04fh,034h	; 59d0  5RCRR10O5C5O4$BAGFEFCFAO5CRCRRO4
	defb 041h,04fh,035h,043h,04fh,034h,024h,042h,041h,047h,046h,045h,046h,023h,046h,041h,047h,046h,024h,024h,045h,044h,023h,043h,044h,031h,030h,052h,024h,045h,052h,045h	; 59f0  AO5CO4$BAGFEF#FAGF$$ED#CD10R$ERE
	defb 032h,030h,046h,031h,030h,044h,035h,052h,044h,032h,043h,035h,052h,033h,04fh,033h,024h,042h,035h,052h,04fh,034h,043h,052h,044h,052h,046h,032h,030h,024h,045h,031h	; 5a10  20F10D5RD2C5R3O3$B5RO4CRDRF20$E1
	defb 030h,04fh,033h,041h,035h,052h,024h,042h,052h,024h,042h,032h,030h,042h,031h,030h,04fh,034h,043h,035h,052h,043h,032h,030h,023h,043h,031h,030h,044h,043h,044h,024h	; 5a30  0O3A5R$BR$B20B10O4C5RC20#C10DCD$
	defb 045h,044h,032h,030h,043h,031h,030h,04fh,033h,024h,042h,035h,04fh,034h,043h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h,030h,044h,035h,052h,044h	; 5a50  ED20C10O3$B5O4CD10R$ERE20F10D5RD
	defb 032h,043h,035h,052h,033h,04fh,033h,024h,042h,035h,052h,04fh,034h,043h,052h,044h,052h,046h,032h,030h,024h,045h,031h,030h,04fh,033h,041h,035h,052h,024h,042h,031h	; 5a70  2C5R3O3$B5RO4CRDRF20$E10O3A5R$B1
	defb 030h,04fh,034h,024h,042h,035h,052h,024h,042h,052h,024h,042h,052h,04fh,035h,043h,031h,030h,047h,035h,052h,047h,052h,047h,052h,04fh,034h,024h,042h,031h,030h,024h	; 5a90  0O4$B5R$BR$BRO5C10G5RGRGRO4$B10$
	defb 042h,04fh,035h,044h,032h,043h,033h,04fh,034h,024h,042h,035h,04fh,035h,043h,044h,04fh,034h,024h,042h,034h,030h,024h,045h,035h,052h,024h,045h,052h,024h,045h,052h	; 5ab0  BO5D2C3O4$B5O5CDO4$B40$E5R$ER$ER
	defb 024h,045h,052h,04fh,035h,043h,052h,043h,052h,043h,052h,043h,052h,04fh,034h,046h,052h,046h,052h,024h,042h,052h,024h,042h,052h,024h,041h,052h,047h,052h,046h,052h	; 5ad0  $ERO5CRCRCRCRO4FRFR$BR$BR$ARGRFR
	defb 024h,045h,052h,047h,052h,04fh,035h,047h,052h,023h,046h,052h,046h,052h,045h,052h,024h,024h,045h,052h,044h,052h,023h,043h,052h,043h,052h,043h,052h,046h,052h,046h	; 5af0  $ERGRO5GR#FRFRER$$ERDR#CRCRCRFRF
	defb 052h,04fh,034h,024h,042h,032h,030h,052h,052h,031h,030h,024h,042h,04fh,035h,024h,044h,045h,047h,024h,044h,043h,04fh,034h,024h,042h,041h,024h,041h,04fh,035h,044h	; 5b10  RO4$B20RR10$BO5$DEG$DCO4$BA$AO5D
	defb 024h,045h,046h,04fh,034h,042h,024h,024h,042h,024h,041h,047h,024h,047h,046h,042h,024h,045h,041h,044h,024h,047h,046h,024h,047h,046h,024h,047h,046h,047h,024h,041h	; 5b30  $EFO4B$$B$AG$GFB$EAD$GF$GF$GFG$A
	defb 046h,024h,045h,035h,052h,024h,045h,052h,024h,045h,052h,024h,045h,052h,04fh,035h,043h,052h,043h,052h,043h,052h,043h,052h,04fh,034h,046h,052h,046h,052h,024h,042h	; 5b50  F$E5R$ER$ER$ERO5CRCRCRCRO4FRFR$B
	defb 052h,024h,042h,052h,024h,041h,052h,047h,052h,046h,052h,024h,045h,052h,04fh,035h,043h,052h,04fh,036h,043h,052h,04fh,035h,042h,052h,024h,024h,042h,052h,041h,052h	; 5b70  R$BR$ARGRFR$ERO5CRO6CRO5BR$$BRAR
	defb 024h,041h,052h,047h,052h,024h,047h,052h,046h,052h,046h,052h,024h,042h,052h,024h,042h,052h,024h,045h,032h,030h,052h,052h,052h,031h,030h,04fh,034h,042h,04fh,035h	; 5b90  $ARGR$GRFRFR$BR$BR$E20RRR10O4BO5
	defb 043h,044h,024h,045h,045h,046h,035h,052h,04fh,036h,046h,031h,030h,045h,024h,024h,045h,044h,043h,04fh,035h,024h,042h,024h,041h,047h,035h,052h,04fh,036h,024h,045h	; 5bb0  CD$EEF5RO6F10E$$EDCO5$B$AG5RO6$E
	defb 052h,04fh,035h,046h,052h,04fh,036h,044h,052h,04fh,035h,024h,045h,052h,04fh,036h,043h,052h,04fh,035h,044h,052h,024h,042h,052h,052h,031h,030h,024h,042h,047h,045h	; 5bd0  RO5FRO6DRO5$ERO6CRO5DR$BRR10$BGE
	defb 046h,041h,04fh,036h,043h,035h,052h,043h,052h,052h,04fh,035h,041h,04fh,036h,043h,04fh,035h,024h,042h,041h,047h,046h,045h,046h,023h,046h,041h,047h,046h,024h,024h	; 5bf0  FAO6C5RCRRO5AO6CO5$BAGFEF#FAGF$$
	defb 045h,044h,023h,043h,05dh,03ah,02ah,031h,052h,038h,030h,05bh,040h,033h,04fh,035h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h,030h,044h,044h,033h	; 5c10  ED#C]:*1R80[@3O5D10R$ERE20F10DD3
	defb 043h,037h,04fh,034h,024h,042h,031h,030h,04fh,035h,043h,044h,046h,032h,030h,024h,045h,031h,030h,04fh,034h,041h,024h,042h,035h,052h,024h,042h,032h,030h,042h,031h	; 5c30  C7O4$B10O5CDF20$E10O4A$B5R$B20B1
	defb 030h,04fh,035h,043h,035h,052h,043h,032h,030h,023h,043h,031h,030h,040h,030h,052h,035h,052h,052h,052h,052h,052h,04fh,035h,043h,052h,04fh,034h,024h,042h,032h,030h	; 5c50  0O5C5RC20#C10@0R5RRRRRO5CRO4$B20
	defb 041h,031h,030h,052h,035h,052h,040h,033h,04fh,035h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h,030h,044h,044h,033h,043h,037h,04fh,034h,042h,035h	; 5c70  A10R5R@3O5D10R$ERE20F10DD3C7O4B5
	defb 052h,04fh,035h,043h,052h,044h,052h,046h,032h,030h,024h,045h,031h,030h,04fh,034h,041h,035h,052h,040h,030h,04fh,034h,052h,034h,030h,047h,032h,030h,052h,044h,024h	; 5c90  RO5CRDRF20$E10O4A5R@0O4R40G20RD$
	defb 045h,044h,052h,04fh,035h,040h,033h,046h,031h,030h,052h,045h,04fh,036h,043h,035h,052h,04fh,035h,024h,024h,045h,032h,030h,044h,04fh,034h,042h,031h,030h,04fh,035h	; 5cb0  EDRO5@3F10REO6C5RO5$$E20DO4B10O5
	defb 043h,047h,04fh,034h,024h,024h,042h,031h,035h,04fh,035h,043h,032h,04fh,034h,042h,033h,041h,031h,030h,041h,04fh,035h,043h,046h,052h,045h,052h,04fh,036h,043h,035h	; 5cd0  CGO4$$B15O5C2O4B3A10AO5CFRERO6C5
	defb 052h,04fh,035h,024h,024h,045h,032h,030h,044h,031h,030h,040h,030h,04fh,034h,024h,042h,034h,030h,041h,032h,030h,052h,024h,042h,034h,030h,041h,032h,030h,052h,024h	; 5cf0  RO5$$E20D10@0O4$B40A20R$B40A20R$
	defb 042h,034h,030h,041h,032h,030h,052h,04fh,034h,040h,033h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h,030h,044h,035h,052h,044h,032h,043h,035h,052h	; 5d10  B40A20RO4@3D10R$ERE20F10D5RD2C5R
	defb 033h,04fh,033h,024h,042h,035h,052h,04fh,034h,043h,052h,044h,052h,046h,032h,030h,024h,045h,031h,030h,04fh,033h,041h,035h,052h,024h,042h,052h,024h,042h,032h,030h	; 5d30  3O3$B5RO4CRDRF20$E10O3A5R$BR$B20
	defb 042h,031h,030h,04fh,034h,043h,035h,052h,043h,032h,030h,023h,043h,031h,030h,040h,030h,04fh,034h,052h,032h,030h,052h,024h,042h,041h,031h,030h,052h,04fh,034h,040h	; 5d50  B10O4C5RC20#C10@0O4R20R$BA10RO4@
	defb 033h,044h,031h,030h,052h,024h,045h,052h,045h,032h,030h,046h,031h,030h,044h,035h,052h,044h,032h,043h,035h,052h,033h,04fh,033h,024h,042h,035h,052h,04fh,034h,043h	; 5d70  3D10R$ERE20F10D5RD2C5R3O3$B5RO4C
	defb 052h,044h,052h,046h,032h,030h,024h,045h,031h,030h,04fh,033h,041h,035h,052h,040h,030h,04fh,034h,052h,032h,030h,052h,047h,052h,044h,024h,045h,044h,052h,052h,04fh	; 5d90  RDRF20$E10O3A5R@0O4R20RGRD$EDRRO
	defb 033h,024h,042h,052h,04fh,034h,024h,045h,052h,04fh,033h,046h,024h,042h,052h,052h,052h,052h,024h,042h,034h,030h,041h,032h,030h,024h,042h,035h,052h,046h,052h,044h	; 5db0  3$BRO4$ERO3F$BRRRR$B40A20$B5RFRD
	defb 052h,04fh,032h,024h,042h,052h,04fh,034h,040h,033h,052h,031h,030h,024h,042h,04fh,035h,024h,044h,045h,047h,024h,044h,043h,04fh,034h,024h,042h,041h,024h,041h,04fh	; 5dd0  RO2$BRO4@3R10$BO5$DEG$DCO4$BA$AO
	defb 035h,044h,024h,045h,046h,04fh,034h,042h,024h,024h,042h,024h,041h,040h,030h,052h,032h,030h,052h,052h,052h,031h,030h,04fh,034h,024h,045h,044h,024h,045h,044h,024h	; 5df0  5D$EFO4B$$B$A@0R20RRR10O4$ED$ED$
	defb 045h,044h,024h,045h,046h,044h,052h,032h,030h,04fh,033h,024h,042h,052h,04fh,034h,024h,045h,052h,04fh,033h,044h,024h,042h,052h,04fh,035h,040h,033h,04fh,035h,043h	; 5e10  ED$EFDR20O3$BRO4$ERO3D$BRO5@3O5C
	defb 035h,052h,04fh,036h,043h,052h,04fh,035h,042h,052h,024h,024h,042h,052h,041h,052h,024h,041h,052h,047h,052h,024h,047h,052h,040h,030h,04fh,033h,024h,042h,034h,030h	; 5e30  5RO6CRO5BR$$BRAR$ARGR$GR@0O3$B40
	defb 052h,040h,033h,052h,032h,030h,052h,031h,030h,04fh,034h,042h,04fh,035h,043h,044h,024h,045h,045h,046h,035h,052h,04fh,036h,046h,031h,030h,045h,024h,024h,045h,044h	; 5e50  R@3R20R10O4BO5CD$EEF5RO6F10E$$ED
	defb 043h,04fh,035h,024h,042h,024h,041h,047h,035h,052h,04fh,036h,024h,045h,052h,04fh,035h,046h,052h,04fh,036h,044h,052h,04fh,035h,024h,045h,052h,04fh,036h,043h,052h	; 5e70  CO5$B$AG5RO6$ERO5FRO6DRO5$ERO6CR
	defb 04fh,035h,044h,052h,024h,042h,052h,040h,030h,04fh,034h,024h,042h,034h,030h,041h,032h,030h,052h,024h,042h,034h,030h,041h,032h,030h,052h,05dh,03ah,02ah,032h,052h	; 5e90  O5DR$BR@0O4$B40A20R$B40A20R]:*2R
	defb 038h,030h,05bh,04fh,033h,024h,042h,031h,030h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,024h	; 5eb0  80[O3$B10O4FCFDFO3$BO4FO3AO4FO3$
	defb 042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,046h,044h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,024h,042h,035h,052h,041h	; 5ed0  BO4FCF$EFDFDFO3AO4FO3AO4FO3$B5RA
	defb 052h,024h,042h,052h,047h,052h,046h,033h,030h,052h,035h,052h,024h,042h,031h,030h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h	; 5ef0  R$BRGRF30R5R$B10O4FCFDFO3$BO4FO3
	defb 041h,04fh,034h,046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,032h,030h,052h,024h,045h,052h,04fh,033h,046h,034h,030h,024h,042h,032h,030h	; 5f10  AO4FO3$BO4FCF$EFD20R$ERO3F40$B20
	defb 052h,046h,031h,030h,041h,047h,024h,042h,041h,04fh,034h,043h,04fh,033h,024h,042h,04fh,034h,046h,024h,045h,033h,030h,045h,031h,030h,046h,032h,030h,052h,04fh,033h	; 5f30  RF10AG$BAO4CO3$BO4F$E30E10F20RO3
	defb 046h,031h,030h,041h,047h,024h,042h,041h,04fh,034h,043h,04fh,033h,024h,042h,04fh,034h,046h,047h,034h,030h,046h,032h,030h,052h,047h,034h,030h,046h,032h,030h,052h	; 5f50  F10AG$BAO4CO3$BO4FG40F20RG40F20R
	defb 047h,034h,030h,046h,032h,030h,052h,04fh,033h,024h,042h,031h,030h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h,041h,04fh,034h	; 5f70  G40F20RO3$B10O4FCFDFO3$BO4FO3AO4
	defb 046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,046h,044h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,024h	; 5f90  FO3$BO4FCF$EFDFDFO3AO4FO3AO4FO3$
	defb 042h,041h,024h,042h,047h,046h,032h,030h,052h,024h,042h,031h,030h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h,041h,04fh,034h	; 5fb0  BA$BGF20R$B10O4FCFDFO3$BO4FO3AO4
	defb 046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,032h,030h,052h,024h,045h,052h,04fh,033h,046h,034h,030h,024h,042h,031h,030h,024h,042h,024h	; 5fd0  FO3$BO4FCF$EFD20R$ERO3F40$B10$B$
	defb 041h,046h,052h,032h,030h,047h,052h,024h,041h,052h,044h,024h,045h,052h,052h,031h,030h,04fh,034h,024h,045h,035h,052h,044h,052h,04fh,033h,024h,042h,052h,04fh,034h	; 5ff0  AFR20GR$ARD$ERR10O4$E5RDRO3$BRO4
	defb 043h,052h,04fh,033h,041h,052h,024h,042h,052h,045h,052h,046h,034h,030h,052h,04fh,034h,024h,044h,035h,052h,024h,044h,052h,024h,044h,052h,024h,044h,052h,04fh,033h	; 6010  CRO3AR$BRERF40RO4$D5R$DR$DR$DRO3
	defb 045h,052h,045h,052h,045h,052h,045h,052h,042h,052h,042h,052h,042h,052h,042h,052h,044h,052h,044h,052h,044h,052h,044h,052h,024h,045h,052h,024h,045h,052h,044h,052h	; 6030  ERERERERBRBRBRBRDRDRDRDR$ER$ERDR
	defb 024h,044h,052h,043h,052h,04fh,032h,042h,052h,024h,024h,042h,052h,041h,052h,024h,042h,031h,030h,041h,024h,042h,041h,024h,042h,032h,030h,052h,052h,04fh,033h,047h	; 6050  $DRCRO2BR$$BRAR$B10A$BA$B20RRO3G
	defb 052h,024h,041h,052h,044h,024h,045h,052h,052h,031h,030h,04fh,034h,024h,041h,035h,052h,047h,052h,045h,052h,046h,052h,044h,052h,024h,024h,045h,052h,04fh,033h,041h	; 6070  R$ARD$ERR10O4$A5RGRERFRDR$$ERO3A
	defb 052h,04fh,034h,024h,045h,032h,030h,044h,024h,045h,035h,052h,04fh,033h,024h,042h,052h,047h,052h,024h,045h,052h,047h,052h,04fh,034h,047h,031h,030h,023h,046h,046h	; 6090  RO4$E20D$E5RO3$BRGR$ERGRO4G10#FF
	defb 024h,045h,044h,043h,04fh,033h,024h,042h,041h,032h,030h,052h,031h,030h,04fh,034h,041h,024h,042h,04fh,035h,043h,044h,043h,04fh,034h,042h,035h,052h,04fh,035h,043h	; 60b0  $EDCO3$BA20R10O4A$BO5CDCO4B5RO5C
	defb 052h,04fh,034h,041h,052h,024h,024h,042h,052h,047h,052h,041h,052h,023h,046h,052h,047h,052h,047h,034h,030h,046h,032h,030h,052h,047h,034h,030h,046h,032h,030h,052h	; 60d0  RO4AR$$BRGRAR#FRGRG40F20RG40F20R
	defb 05dh,03ah,000h	; 60f0

; ----------------------------------------------------------------------
; DATOS INST_02: Instrumentos de ARCTIC GAME BGM: 2 de 11 bytes y 1 bytes
;   sueltos
;   0x60f3..0x610a  (23 bytes)
DATA_INST_02:
	defb 00bh,00ch,000h,001h,00ah,008h,037h,000h,008h,004h,002h	; 60f3  ......7....
	defb 00ah,00bh,000h,001h,009h,007h,02dh,000h,000h,008h,003h	; 60fe  ......-....
	defb 002h	; 6109

; ----------------------------------------------------------------------
; DATOS MEL_02: ARCTIC GAME BGM: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x610a..0x6687  (1405 bytes)
DATA_MEL_02:
	defb 054h,031h,02ah,030h,052h,033h,032h,052h,031h,036h,052h,038h,04fh,034h,024h,042h,05bh,04fh,035h,044h,038h,052h,024h,045h,052h,045h,031h,036h,046h,038h,044h,044h	; 610a  T1*0R32R16R8O4$B[O5D8R$ERE16F8DD
	defb 032h,043h,036h,04fh,034h,024h,042h,038h,04fh,035h,043h,044h,046h,031h,036h,024h,045h,038h,04fh,034h,041h,024h,042h,034h,052h,024h,042h,031h,036h,042h,038h,04fh	; 612a  2C6O4$B8O5CDF16$E8O4A$B4R$B16B8O
	defb 035h,043h,034h,052h,043h,031h,036h,023h,043h,038h,044h,034h,052h,043h,052h,044h,052h,024h,045h,052h,044h,031h,036h,043h,038h,04fh,034h,024h,042h,034h,04fh,035h	; 614a  5C4RC16#C8D4RCRDR$ERD16C8O4$B4O5
	defb 043h,044h,038h,052h,024h,045h,052h,045h,031h,036h,046h,038h,044h,044h,032h,043h,036h,04fh,034h,042h,034h,052h,04fh,035h,043h,052h,044h,052h,046h,031h,036h,024h	; 616a  CD8R$ERE16F8DD2C6O4B4RO5CRDRF16$
	defb 045h,038h,04fh,034h,041h,034h,052h,024h,042h,038h,04fh,035h,024h,042h,034h,052h,024h,042h,052h,024h,042h,052h,043h,038h,047h,034h,052h,047h,052h,047h,052h,04fh	; 618a  E8O4A4R$B8O5$B4R$BR$BRC8G4RGRGRO
	defb 034h,024h,042h,052h,024h,042h,052h,04fh,035h,044h,032h,043h,032h,04fh,034h,024h,042h,034h,04fh,035h,043h,044h,04fh,034h,024h,042h,031h,036h,052h,038h,024h,042h	; 61aa  4$BR$BRO5D2C2O4$B4O5CDO4$B16R8$B
	defb 034h,04fh,035h,044h,046h,038h,052h,045h,04fh,036h,043h,034h,052h,04fh,035h,024h,024h,045h,031h,036h,044h,04fh,034h,042h,038h,04fh,035h,043h,047h,04fh,034h,024h	; 61ca  4O5DF8REO6C4RO5$$E16DO4B8O5CGO4$
	defb 024h,042h,031h,032h,04fh,035h,043h,032h,04fh,034h,042h,032h,041h,038h,041h,04fh,035h,043h,046h,052h,045h,052h,04fh,036h,043h,034h,052h,04fh,035h,024h,024h,045h	; 61ea  $B12O5C2O4B2A8AO5CFRERO6C4RO5$$E
	defb 031h,036h,044h,038h,052h,024h,042h,047h,045h,046h,041h,04fh,036h,043h,034h,052h,043h,052h,052h,038h,04fh,035h,043h,034h,04fh,034h,024h,042h,041h,047h,046h,045h	; 620a  16D8R$BGEFAO6C4RCRR8O5C4O4$BAGFE
	defb 046h,043h,046h,041h,04fh,035h,043h,052h,043h,052h,052h,04fh,034h,041h,04fh,035h,043h,04fh,034h,024h,042h,041h,047h,046h,045h,046h,023h,046h,041h,047h,046h,024h	; 622a  FCFAO5CRCRRO4AO5CO4$BAGFEF#FAGF$
	defb 024h,045h,044h,023h,043h,044h,038h,052h,024h,045h,052h,045h,031h,036h,046h,038h,044h,034h,052h,044h,032h,043h,034h,052h,032h,04fh,033h,024h,042h,034h,052h,04fh	; 624a  $ED#CD8R$ERE16F8D4RD2C4R2O3$B4RO
	defb 034h,043h,052h,044h,052h,046h,031h,036h,024h,045h,038h,04fh,033h,041h,034h,052h,024h,042h,052h,024h,042h,031h,036h,042h,038h,04fh,034h,043h,034h,052h,043h,031h	; 626a  4CRDRF16$E8O3A4R$BR$B16B8O4C4RC1
	defb 036h,023h,043h,038h,044h,043h,044h,024h,045h,044h,031h,036h,043h,038h,04fh,033h,024h,042h,034h,04fh,034h,043h,044h,038h,052h,024h,045h,052h,045h,031h,036h,046h	; 628a  6#C8DCD$ED16C8O3$B4O4CD8R$ERE16F
	defb 038h,044h,034h,052h,044h,032h,043h,034h,052h,032h,04fh,033h,024h,042h,034h,052h,04fh,034h,043h,052h,044h,052h,046h,031h,036h,024h,045h,038h,04fh,033h,041h,034h	; 62aa  8D4RD2C4R2O3$B4RO4CRDRF16$E8O3A4
	defb 052h,024h,042h,038h,04fh,034h,024h,042h,034h,052h,024h,042h,052h,024h,042h,052h,04fh,035h,043h,038h,047h,034h,052h,047h,052h,047h,052h,04fh,034h,024h,042h,038h	; 62ca  R$B8O4$B4R$BR$BRO5C8G4RGRGRO4$B8
	defb 024h,042h,04fh,035h,044h,032h,043h,032h,04fh,034h,024h,042h,034h,04fh,035h,043h,044h,04fh,034h,024h,042h,033h,032h,024h,045h,034h,052h,024h,045h,052h,024h,045h	; 62ea  $BO5D2C2O4$B4O5CDO4$B32$E4R$ER$E
	defb 052h,024h,045h,052h,04fh,035h,043h,052h,043h,052h,043h,052h,043h,052h,04fh,034h,046h,052h,046h,052h,024h,042h,052h,024h,042h,052h,024h,041h,052h,047h,052h,046h	; 630a  R$ERO5CRCRCRCRO4FRFR$BR$BR$ARGRF
	defb 052h,024h,045h,052h,047h,052h,04fh,035h,047h,052h,023h,046h,052h,046h,052h,045h,052h,024h,024h,045h,052h,044h,052h,023h,043h,052h,043h,052h,043h,052h,046h,052h	; 632a  R$ERGRO5GR#FRFRER$$ERDR#CRCRCRFR
	defb 046h,052h,04fh,034h,024h,042h,031h,036h,052h,052h,038h,024h,042h,04fh,035h,024h,044h,045h,047h,024h,044h,043h,04fh,034h,024h,042h,041h,024h,041h,04fh,035h,044h	; 634a  FRO4$B16RR8$BO5$DEG$DCO4$BA$AO5D
	defb 024h,045h,046h,04fh,034h,042h,024h,024h,042h,024h,041h,047h,024h,047h,046h,042h,024h,045h,041h,044h,024h,047h,046h,024h,047h,046h,024h,047h,046h,047h,024h,041h	; 636a  $EFO4B$$B$AG$GFB$EAD$GF$GF$GFG$A
	defb 046h,024h,045h,034h,052h,024h,045h,052h,024h,045h,052h,024h,045h,052h,04fh,035h,043h,052h,043h,052h,043h,052h,043h,052h,04fh,034h,046h,052h,046h,052h,024h,042h	; 638a  F$E4R$ER$ER$ERO5CRCRCRCRO4FRFR$B
	defb 052h,024h,042h,052h,024h,041h,052h,047h,052h,046h,052h,024h,045h,052h,04fh,035h,043h,052h,04fh,036h,043h,052h,04fh,035h,042h,052h,024h,024h,042h,052h,041h,052h	; 63aa  R$BR$ARGRFR$ERO5CRO6CRO5BR$$BRAR
	defb 024h,041h,052h,047h,052h,024h,047h,052h,046h,052h,046h,052h,024h,042h,052h,024h,042h,052h,024h,045h,031h,036h,052h,052h,052h,038h,04fh,034h,042h,04fh,035h,043h	; 63ca  $ARGR$GRFRFR$BR$BR$E16RRR8O4BO5C
	defb 044h,024h,045h,045h,046h,034h,052h,04fh,036h,046h,038h,045h,024h,024h,045h,044h,043h,04fh,035h,024h,042h,024h,041h,047h,034h,052h,04fh,036h,024h,045h,052h,04fh	; 63ea  D$EEF4RO6F8E$$EDCO5$B$AG4RO6$ERO
	defb 035h,046h,052h,04fh,036h,044h,052h,04fh,035h,024h,045h,052h,04fh,036h,043h,052h,04fh,035h,044h,052h,024h,042h,052h,052h,038h,024h,042h,047h,045h,046h,041h,04fh	; 640a  5FRO6DRO5$ERO6CRO5DR$BRR8$BGEFAO
	defb 036h,043h,034h,052h,043h,052h,052h,04fh,035h,041h,04fh,036h,043h,04fh,035h,024h,042h,041h,047h,046h,045h,046h,023h,046h,041h,047h,046h,024h,024h,045h,044h,023h	; 642a  6C4RCRRO5AO6CO5$BAGFEF#FAGF$$ED#
	defb 043h,05dh,03ah,03ah,02ah,031h,052h,036h,034h,05bh,04fh,033h,024h,042h,038h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h,041h	; 644a  C]::*1R64[O3$B8O4FCFDFO3$BO4FO3A
	defb 04fh,034h,046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,046h,044h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,041h,04fh,034h,046h,04fh	; 646a  O4FO3$BO4FCF$EFDFDFO3AO4FO3AO4FO
	defb 033h,024h,042h,034h,052h,041h,052h,024h,042h,052h,047h,052h,046h,032h,034h,052h,034h,052h,024h,042h,038h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h	; 648a  3$B4RAR$BRGRF24R4R$B8O4FCFDFO3$B
	defb 04fh,034h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,031h,036h,052h,024h,045h,052h,04fh,033h,046h,033h	; 64aa  O4FO3AO4FO3$BO4FCF$EFD16R$ERO3F3
	defb 032h,024h,042h,031h,036h,052h,046h,038h,041h,047h,024h,042h,041h,04fh,034h,043h,04fh,033h,024h,042h,04fh,034h,046h,024h,045h,032h,034h,045h,038h,046h,031h,036h	; 64ca  2$B16RF8AG$BAO4CO3$BO4F$E24E8F16
	defb 052h,04fh,033h,046h,038h,041h,047h,024h,042h,041h,04fh,034h,043h,04fh,033h,024h,042h,04fh,034h,046h,047h,033h,032h,046h,031h,036h,052h,047h,033h,032h,046h,031h	; 64ea  RO3F8AG$BAO4CO3$BO4FG32F16RG32F1
	defb 036h,052h,047h,033h,032h,046h,031h,036h,052h,04fh,033h,024h,042h,038h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h,041h,04fh	; 650a  6RG32F16RO3$B8O4FCFDFO3$BO4FO3AO
	defb 034h,046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,046h,044h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h,041h,04fh,034h,046h,04fh,033h	; 652a  4FO3$BO4FCF$EFDFDFO3AO4FO3AO4FO3
	defb 024h,042h,041h,024h,042h,047h,046h,031h,036h,052h,024h,042h,038h,04fh,034h,046h,043h,046h,044h,046h,04fh,033h,024h,042h,04fh,034h,046h,04fh,033h,041h,04fh,034h	; 654a  $BA$BGF16R$B8O4FCFDFO3$BO4FO3AO4
	defb 046h,04fh,033h,024h,042h,04fh,034h,046h,043h,046h,024h,045h,046h,044h,031h,036h,052h,024h,045h,052h,04fh,033h,046h,033h,032h,024h,042h,038h,024h,042h,024h,041h	; 656a  FO3$BO4FCF$EFD16R$ERO3F32$B8$B$A
	defb 046h,052h,031h,036h,047h,052h,024h,041h,052h,044h,024h,045h,052h,052h,038h,04fh,034h,024h,045h,034h,052h,044h,052h,04fh,033h,024h,042h,052h,04fh,034h,043h,052h	; 658a  FR16GR$ARD$ERR8O4$E4RDRO3$BRO4CR
	defb 04fh,033h,041h,052h,024h,042h,052h,045h,052h,046h,033h,032h,052h,04fh,034h,024h,044h,034h,052h,024h,044h,052h,024h,044h,052h,024h,044h,052h,04fh,033h,045h,052h	; 65aa  O3AR$BRERF32RO4$D4R$DR$DR$DRO3ER
	defb 045h,052h,045h,052h,045h,052h,042h,052h,042h,052h,042h,052h,042h,052h,044h,052h,044h,052h,044h,052h,044h,052h,024h,045h,052h,024h,045h,052h,044h,052h,024h,044h	; 65ca  ERERERBRBRBRBRDRDRDRDR$ER$ERDR$D
	defb 052h,043h,052h,04fh,032h,042h,052h,024h,024h,042h,052h,041h,052h,024h,042h,038h,041h,024h,042h,041h,024h,042h,031h,036h,052h,052h,04fh,033h,047h,052h,024h,041h	; 65ea  RCRO2BR$$BRAR$B8A$BA$B16RRO3GR$A
	defb 052h,044h,024h,045h,052h,052h,038h,04fh,034h,024h,041h,034h,052h,047h,052h,045h,052h,046h,052h,044h,052h,024h,024h,045h,052h,04fh,033h,041h,052h,04fh,034h,024h	; 660a  RD$ERR8O4$A4RGRERFRDR$$ERO3ARO4$
	defb 045h,031h,036h,044h,024h,045h,034h,052h,04fh,033h,024h,042h,052h,047h,052h,024h,045h,052h,047h,052h,04fh,034h,047h,038h,023h,046h,046h,024h,045h,044h,043h,04fh	; 662a  E16D$E4RO3$BRGR$ERGRO4G8#FF$EDCO
	defb 033h,024h,042h,041h,031h,036h,052h,038h,04fh,034h,041h,024h,042h,04fh,035h,043h,044h,043h,04fh,034h,042h,034h,052h,04fh,035h,043h,052h,04fh,034h,041h,052h,024h	; 664a  3$BA16R8O4A$BO5CDCO4B4RO5CRO4AR$
	defb 024h,042h,052h,047h,052h,041h,052h,023h,046h,052h,047h,052h,047h,033h,032h,046h,031h,036h,052h,047h,033h,032h,046h,031h,036h,052h,05dh,03ah,000h	; 666a  $BRGRAR#FRGRG32F16RG32F16R]:.

; ----------------------------------------------------------------------
; DATOS INST_03: Instrumentos de GAME OVER BGM: 2 de 11 bytes
;   0x6687..0x669d  (22 bytes)
DATA_INST_03:
	defb 00eh,00fh,000h,001h,00eh,008h,055h,000h,008h,003h,002h	; 6687  ......U....
	defb 00fh,00fh,001h,000h,00fh,001h,032h,000h,008h,003h,002h	; 6692  ......2....

; ----------------------------------------------------------------------
; DATOS MEL_03: GAME OVER BGM: la partitura en texto, tres voces separadas por
;   `:` y un 0 al final
;   0x669d..0x671e  (129 bytes)
DATA_MEL_03:
	defb 054h,033h,02ah,030h,052h,031h,036h,052h,038h,052h,032h,04fh,034h,024h,042h,036h,04fh,035h,044h,038h,052h,024h,045h,052h,045h,031h,032h,046h,034h,052h,038h,044h	; 669d  T3*0R16R8R2O4$B6O5D8R$ERE12F4R8D
	defb 046h,045h,024h,045h,043h,052h,031h,036h,052h,052h,052h,03ah,02ah,031h,052h,033h,032h,04fh,031h,046h,038h,046h,046h,046h,046h,046h,046h,046h,052h,031h,036h,052h	; 66bd  FE$ECR16RRR:*1R32O1F8FFFFFFFR16R
	defb 02ah,030h,04fh,035h,041h,036h,024h,041h,032h,047h,036h,046h,031h,038h,03ah,02ah,030h,052h,033h,032h,04fh,033h,024h,042h,038h,04fh,034h,046h,043h,046h,023h,043h	; 66dd  *0O5A6$A2G6F18:*0R32O3$B8O4FCF#C
	defb 046h,044h,036h,046h,032h,04fh,033h,042h,036h,04fh,034h,046h,032h,04fh,033h,046h,031h,036h,052h,04fh,034h,041h,036h,024h,041h,032h,047h,036h,046h,031h,038h,03ah	; 66fd  FD6F2O3B6O4F2O3F16RO4A6$A2G6F18:
	defb 000h	; 671d

; ----------------------------------------------------------------------
; DATOS INST_04: Instrumentos de WINNER BGM: 3 de 11 bytes
;   0x671e..0x673f  (33 bytes)
DATA_INST_04:
	defb 00eh,00fh,000h,001h,00eh,003h,031h,000h,008h,003h,002h	; 671e  ......1....
	defb 00dh,00eh,000h,001h,00dh,003h,031h,000h,008h,003h,002h	; 6729  ......1....
	defb 00fh,00fh,001h,000h,00ah,005h,0ffh,000h,008h,003h,002h	; 6734  ...........

; ----------------------------------------------------------------------
; DATOS MEL_04: WINNER BGM: la partitura en texto, tres voces separadas por
;   `:` y un 0 al final
;   0x673f..0x687f  (320 bytes)
DATA_MEL_04:
	defb 02ah,030h,054h,031h,04fh,035h,044h,038h,04fh,034h,046h,04fh,035h,044h,024h,045h,04fh,034h,046h,04fh,035h,024h,045h,045h,032h,034h,046h,038h,052h,044h,043h,04fh	; 673f  *0T1O5D8O4FO5D$EO4FO5$EE24F8RDCO
	defb 034h,046h,04fh,035h,043h,023h,043h,04fh,034h,046h,04fh,035h,023h,043h,044h,032h,034h,024h,045h,038h,052h,043h,044h,024h,042h,024h,042h,024h,042h,024h,042h,024h	; 675f  4FO5C#CO4FO5#CD24$E8RCD$B$B$B$B$
	defb 042h,043h,047h,047h,047h,047h,047h,024h,047h,04fh,034h,024h,042h,04fh,035h,024h,047h,024h,041h,043h,024h,041h,024h,042h,032h,034h,04fh,036h,043h,038h,052h,043h	; 677f  BCGGGGG$GO4$BO5$G$AC$A$B24O6C8RC
	defb 044h,034h,038h,03ah,02ah,031h,04fh,033h,024h,042h,038h,052h,052h,046h,052h,052h,024h,042h,052h,052h,04fh,034h,044h,052h,052h,046h,052h,052h,043h,052h,052h,04fh	; 679f  D48:*1O3$B8RRFRR$BRRO4DRRFRRCRRO
	defb 033h,046h,052h,052h,04fh,034h,046h,052h,052h,04fh,033h,024h,042h,052h,052h,024h,042h,04fh,034h,043h,044h,024h,045h,052h,052h,024h,045h,047h,024h,042h,024h,045h	; 67bf  3FRRO4FRRO3$BRR$BO4CD$ERR$EG$B$E
	defb 052h,052h,04fh,033h,024h,042h,052h,052h,024h,045h,052h,052h,04fh,034h,024h,045h,052h,052h,04fh,033h,024h,042h,031h,036h,052h,038h,046h,052h,031h,036h,04fh,032h	; 67df  RRO3$BRR$ERRO4$ERRO3$B16R8FR16O2
	defb 024h,042h,038h,052h,034h,03ah,02ah,030h,04fh,034h,024h,042h,038h,052h,024h,042h,04fh,035h,043h,052h,043h,023h,043h,032h,034h,044h,038h,052h,04fh,034h,024h,042h	; 67ff  $B8R4:*0O4$B8R$BO5CRC#C24D8RO4$B
	defb 041h,046h,041h,023h,041h,046h,023h,041h,042h,032h,034h,04fh,035h,043h,038h,052h,04fh,034h,041h,04fh,033h,024h,042h,04fh,034h,044h,046h,024h,042h,04fh,035h,044h	; 681f  AFA#AF#AB24O5C8RO4AO3$BO4DF$BO5D
	defb 046h,04fh,034h,024h,045h,047h,04fh,035h,043h,024h,045h,047h,04fh,036h,043h,04fh,035h,024h,045h,052h,024h,045h,046h,052h,046h,024h,047h,032h,034h,024h,041h,038h	; 683f  FO4$EGO5C$EGO6CO5$ER$EFRF$G24$A8
	defb 052h,024h,041h,024h,042h,032h,034h,02ah,032h,04eh,031h,030h,04fh,034h,023h,043h,038h,023h,043h,023h,043h,023h,043h,04eh,033h,032h,052h,052h,033h,032h,03ah,000h	; 685f  R$A$B24*2N10O4#C8#C#C#CN32RR32:.

; ----------------------------------------------------------------------
; DATOS INST_05: Instrumentos de RAN RAN RAN: 4 de 11 bytes
;   0x687f..0x68ab  (44 bytes)
DATA_INST_05:
	defb 00fh,00fh,000h,001h,00dh,008h,037h,000h,012h,003h,002h	; 687f  ......7....
	defb 00eh,00fh,000h,001h,00eh,002h,01eh,000h,012h,003h,002h	; 688a  ...........
	defb 00dh,00dh,000h,001h,00dh,008h,037h,000h,012h,003h,002h	; 6895  ......7....
	defb 00eh,00eh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 68a0  ...........

; ----------------------------------------------------------------------
; DATOS MEL_05: RAN RAN RAN: la partitura en texto, tres voces separadas por
;   `:` y un 0 al final
;   0x68ab..0x69fa  (335 bytes)
DATA_MEL_05:
	defb 054h,031h,05bh,02ah,030h,04fh,036h,043h,031h,032h,043h,04fh,035h,042h,042h,041h,041h,047h,047h,041h,047h,041h,042h,04fh,036h,043h,034h,038h,043h,031h,032h,043h	; 68ab  T1[*0O6C12CO5BBAAGGAGABO6C48C12C
	defb 04fh,035h,042h,042h,041h,041h,047h,047h,041h,047h,041h,042h,04fh,036h,043h,033h,036h,04fh,035h,043h,036h,044h,045h,031h,032h,045h,045h,052h,036h,047h,046h,031h	; 68cb  O5BBAAGGAGABO6C36O5C6DE12EER6GF1
	defb 032h,045h,044h,043h,044h,045h,046h,044h,043h,04fh,034h,042h,04fh,035h,043h,045h,047h,032h,034h,04fh,036h,043h,04fh,035h,042h,036h,041h,047h,046h,041h,047h,046h	; 68eb  2EDCDEFDCO4BO5CEG24O6CO5B6AGFAGF
	defb 023h,044h,045h,031h,032h,046h,047h,044h,043h,047h,04fh,036h,043h,032h,034h,05dh,03ah,02ah,031h,05bh,04fh,033h,043h,031h,032h,04fh,034h,043h,04fh,033h,043h,042h	; 690b  #DE12FGDCGO6C24]:*1[O3C12O4CO3CB
	defb 043h,041h,043h,047h,041h,047h,041h,042h,04fh,034h,043h,043h,04fh,033h,047h,043h,043h,04fh,034h,043h,04fh,033h,043h,042h,043h,041h,043h,047h,041h,047h,041h,042h	; 692b  CACGAGABO4CCO3GCCO4CO3CBCACGAGAB
	defb 04fh,034h,043h,043h,04fh,033h,047h,043h,043h,04fh,034h,043h,04fh,033h,043h,04fh,034h,043h,04fh,033h,043h,04fh,034h,043h,04fh,033h,043h,04fh,034h,043h,047h,04fh	; 694b  O4CCO3GCCO4CO3CO4CO3CO4CO3CO4CGO
	defb 033h,047h,047h,047h,047h,047h,047h,047h,047h,047h,045h,045h,046h,046h,023h,046h,023h,046h,047h,047h,047h,052h,036h,045h,043h,031h,032h,043h,043h,032h,034h,05dh	; 696b  3GGGGGGGGGEEFF#F#FGGGR6EC12CC24]
	defb 03ah,05bh,040h,032h,02ah,032h,04fh,036h,043h,031h,032h,043h,04fh,035h,042h,042h,041h,041h,047h,047h,041h,047h,041h,042h,04fh,036h,043h,034h,038h,043h,031h,032h	; 698b  :[@2*2O6C12CO5BBAAGGAGABO6C48C12
	defb 043h,04fh,035h,042h,042h,041h,041h,047h,047h,041h,047h,041h,042h,04fh,036h,043h,034h,038h,040h,030h,02ah,033h,04fh,033h,04eh,031h,030h,052h,031h,032h,043h,052h	; 69ab  CO5BBAAGGAGABO6C48@0*3O3N10R12CR
	defb 043h,052h,043h,052h,043h,052h,043h,036h,043h,052h,031h,032h,043h,052h,043h,052h,043h,052h,043h,052h,043h,052h,043h,036h,043h,052h,031h,032h,043h,052h,043h,036h	; 69cb  CRCRCRC6CR12CRCRCRCRCRC6CR12CRC6
	defb 043h,052h,031h,032h,043h,052h,043h,043h,052h,04eh,033h,032h,05dh,03ah,000h	; 69eb  CR12CRCCRN32]:.

; ----------------------------------------------------------------------
; DATOS INST_06: Instrumentos de ONE NIGHT KING: 3 de 11 bytes
;   0x69fa..0x6a1b  (33 bytes)
DATA_INST_06:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,014h,005h,002h	; 69fa  ......7....
	defb 00dh,00eh,000h,001h,00eh,003h,01eh,000h,008h,003h,002h	; 6a05  ...........
	defb 00eh,00eh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 6a10  ...........

; ----------------------------------------------------------------------
; DATOS MEL_06: ONE NIGHT KING: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x6a1b..0x6b45  (298 bytes)
DATA_MEL_06:
	defb 054h,032h,02ah,030h,052h,034h,038h,04fh,035h,047h,035h,047h,047h,036h,05bh,04fh,036h,043h,031h,036h,04fh,035h,042h,041h,047h,041h,045h,045h,032h,034h,052h,034h	; 6a1b  T2*0R48O5G5GG6[O6C16O5BAGAEE24R4
	defb 045h,046h,038h,045h,044h,043h,044h,031h,036h,047h,045h,034h,038h,047h,035h,047h,047h,036h,04fh,036h,043h,031h,036h,04fh,035h,042h,041h,047h,041h,045h,045h,033h	; 6a3b  EF8EDCD16GE48G5GG6O6C16O5BAGAEE3
	defb 032h,046h,038h,045h,046h,047h,041h,047h,041h,042h,04fh,036h,043h,031h,036h,04fh,035h,047h,043h,047h,035h,047h,047h,036h,05dh,03ah,02ah,031h,052h,036h,034h,05bh	; 6a5b  2F8EFGAGABO6C16O5GCG5GG6]:*1R64[
	defb 04fh,034h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,04fh,033h,041h,031h,036h,041h,041h,041h,035h,041h,041h,036h,046h,031h,036h,046h,046h,046h,035h,046h	; 6a7b  O4C16CCC5CC6O3A16AAA5AA6F16FFF5F
	defb 046h,036h,047h,031h,036h,047h,047h,047h,035h,047h,047h,036h,04fh,034h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,04fh,033h,041h,031h,036h,041h,041h,041h	; 6a9b  F6G16GGG5GG6O4C16CCC5CC6O3A16AAA
	defb 035h,041h,041h,036h,046h,031h,036h,046h,035h,046h,046h,036h,047h,031h,036h,047h,035h,047h,047h,036h,04fh,034h,043h,031h,036h,043h,035h,043h,043h,036h,043h,033h	; 6abb  5AA6F16F5FF6G16G5GG6O4C16C5CC6C3
	defb 032h,05dh,03ah,02ah,032h,052h,036h,034h,05bh,04eh,031h,030h,04fh,033h,043h,031h,036h,043h,035h,043h,043h,036h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h	; 6adb  2]:*2R64[N10O3C16C5CC6C16CCC5CC6
	defb 043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,043h,031h	; 6afb  C16CCC5CC6C16CCC5CC6C16CCC5CC6C1
	defb 036h,043h,043h,043h,035h,043h,043h,036h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,043h,031h,036h,043h,043h,043h,035h,043h,043h,036h,043h,031h,036h,043h	; 6b1b  6CCC5CC6C16CCC5CC6C16CCC5CC6C16C
	defb 035h,043h,043h,036h,04eh,033h,032h,05dh,03ah,000h	; 6b3b  5CC6N32]:.

; ----------------------------------------------------------------------
; DATOS INST_07: Instrumentos de FIGHTING BALL!: 4 de 11 bytes
;   0x6b45..0x6b71  (44 bytes)
DATA_INST_07:
	defb 00fh,00fh,000h,001h,00dh,008h,037h,000h,011h,002h,003h	; 6b45  ......7....
	defb 00eh,00fh,000h,001h,00dh,003h,01eh,000h,008h,003h,002h	; 6b50  ...........
	defb 00eh,00eh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 6b5b  ...........
	defb 00fh,00fh,000h,002h,000h,000h,014h,000h,000h,000h,000h	; 6b66  ...........

; ----------------------------------------------------------------------
; DATOS MEL_07: FIGHTING BALL!: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x6b71..0x6d58  (487 bytes)
DATA_MEL_07:
	defb 054h,031h,05bh,02ah,030h,04fh,035h,041h,034h,030h,052h,031h,030h,041h,04fh,036h,045h,044h,052h,043h,052h,04fh,035h,042h,052h,04fh,036h,043h,032h,030h,04fh,035h	; 6b71  T1[*0O5A40R10AO6EDRCRO5BRO6C20O5
	defb 046h,035h,030h,052h,031h,030h,046h,04fh,036h,045h,044h,052h,043h,052h,04fh,035h,042h,052h,04fh,036h,043h,033h,030h,04fh,035h,041h,034h,030h,052h,031h,030h,041h	; 6b91  F50R10FO6EDRCRO5BRO6C30O5A40R10A
	defb 04fh,036h,045h,044h,052h,043h,052h,04fh,035h,042h,052h,04fh,036h,043h,032h,030h,04fh,035h,046h,035h,030h,052h,031h,030h,046h,04fh,036h,045h,044h,052h,043h,052h	; 6bb1  O6EDRCRO5BRO6C20O5F50R10FO6EDRCR
	defb 04fh,035h,042h,052h,04fh,036h,043h,033h,030h,05dh,03ah,05bh,02ah,031h,04fh,033h,041h,031h,030h,041h,04fh,034h,043h,04fh,033h,041h,041h,04fh,034h,044h,04fh,033h	; 6bd1  O5BRO6C30]:[*1O3A10AO4CO3AAO4DO3
	defb 041h,041h,04fh,034h,045h,04fh,033h,041h,041h,04fh,034h,044h,043h,04fh,033h,042h,041h,046h,032h,030h,046h,031h,030h,041h,046h,046h,042h,046h,046h,04fh,034h,043h	; 6bf1  AAO4EO3AAO4DCO3BAF20F10AFFBFFO4C
	defb 04fh,033h,046h,046h,04fh,034h,044h,04fh,033h,046h,046h,04fh,034h,045h,045h,04fh,033h,041h,041h,04fh,034h,043h,04fh,033h,041h,041h,04fh,034h,044h,04fh,033h,041h	; 6c11  O3FFO4DO3FFO4EEO3AAO4CO3AAO4DO3A
	defb 041h,04fh,034h,045h,04fh,033h,041h,041h,04fh,034h,044h,043h,04fh,033h,042h,041h,046h,032h,030h,046h,031h,030h,041h,046h,046h,042h,046h,046h,04fh,034h,043h,04fh	; 6c31  AO4EO3AAO4DCO3BAF20F10AFFBFFO4CO
	defb 033h,046h,046h,04fh,034h,044h,04fh,033h,046h,046h,04fh,034h,045h,045h,05dh,03ah,04eh,031h,030h,05bh,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h	; 6c51  3FFO4DO3FFO4EE]:N10[*2O1C10C*3O3
	defb 043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h	; 6c71  C20*2O1C10C*3O3C20*2O1C10C*3O3C2
	defb 030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah	; 6c91  0*2O1C10C*3O3C20*2O1C10C*3O3C20*
	defb 032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh	; 6cb1  2O1C10C*3O3C20*2O1C10C*3O3C20*2O
	defb 031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h	; 6cd1  1C10C*3O3C20*2O1C10C*3O3C20*2O1C
	defb 031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h	; 6cf1  10C*3O3C20*2O1C10C*3O3C20*2O1C10
	defb 043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah	; 6d11  C*3O3C20*2O1C10C*3O3C20*2O1C10C*
	defb 033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh	; 6d31  3O3C20*2O1C10C*3O3C20*2O1C10C*3O
	defb 033h,043h,032h,030h,05dh,03ah,000h	; 6d51

; ----------------------------------------------------------------------
; DATOS INST_08: Instrumentos de NORI! NORI!: 4 de 11 bytes
;   0x6d58..0x6d84  (44 bytes)
DATA_INST_08:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,008h,004h,002h	; 6d58  ......7....
	defb 00eh,00fh,000h,001h,00dh,002h,01eh,000h,008h,003h,002h	; 6d63  ...........
	defb 00dh,00dh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 6d6e  ...........
	defb 00eh,00eh,000h,002h,000h,000h,014h,000h,000h,000h,000h	; 6d79  ...........

; ----------------------------------------------------------------------
; DATOS MEL_08: NORI! NORI!: la partitura en texto, tres voces separadas por
;   `:` y un 0 al final
;   0x6d84..0x6f3b  (439 bytes)
DATA_MEL_08:
	defb 054h,031h,05bh,02ah,030h,04fh,035h,043h,033h,030h,045h,047h,032h,030h,043h,033h,030h,045h,047h,032h,030h,04fh,034h,041h,033h,030h,04fh,035h,043h,045h,032h,030h	; 6d84  T1[*0O5C30EG20C30EG20O4A30O5CE20
	defb 04fh,034h,041h,033h,030h,04fh,035h,043h,045h,031h,035h,047h,035h,043h,033h,030h,045h,047h,032h,030h,043h,033h,030h,045h,047h,032h,030h,04fh,034h,041h,033h,030h	; 6da4  O4A30O5CE15G5C30EG20C30EG20O4A30
	defb 04fh,035h,043h,045h,032h,030h,04fh,034h,041h,033h,030h,04fh,035h,043h,045h,031h,035h,047h,035h,05dh,03ah,05bh,02ah,031h,04fh,034h,043h,032h,030h,043h,043h,04fh	; 6dc4  O5CE20O4A30O5CE15G5]:[*1O4C20CCO
	defb 033h,047h,031h,030h,04fh,034h,043h,031h,030h,043h,037h,052h,043h,036h,04fh,033h,042h,037h,052h,042h,036h,041h,037h,052h,041h,036h,047h,037h,052h,047h,036h,04fh	; 6de4  3G10O4C10C7RC6O3B7RB6A7RA6G7RG6O
	defb 033h,041h,032h,030h,041h,041h,045h,031h,030h,041h,031h,030h,041h,037h,052h,041h,036h,047h,037h,052h,047h,036h,041h,037h,052h,041h,036h,042h,037h,052h,042h,036h	; 6e04  3A20AAE10A10A7RA6G7RG6A7RA6B7RB6
	defb 04fh,034h,043h,032h,030h,043h,043h,04fh,033h,047h,031h,030h,04fh,034h,043h,031h,030h,043h,037h,052h,043h,036h,04fh,033h,042h,037h,052h,042h,036h,041h,037h,052h	; 6e24  O4C20CCO3G10O4C10C7RC6O3B7RB6A7R
	defb 041h,036h,047h,037h,052h,047h,036h,04fh,033h,041h,032h,030h,041h,041h,045h,031h,030h,041h,031h,030h,041h,037h,052h,041h,036h,047h,037h,052h,047h,036h,041h,037h	; 6e44  A6G7RG6O3A20AAE10A10A7RA6G7RG6A7
	defb 052h,041h,036h,042h,037h,052h,042h,036h,05dh,03ah,04eh,031h,035h,05bh,02ah,032h,04fh,031h,043h,032h,030h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,02ah	; 6e64  RA6B7RB6]:N15[*2O1C20*3O3C*2O1C*
	defb 033h,04fh,033h,043h,031h,030h,02ah,032h,04fh,031h,043h,052h,037h,052h,043h,036h,02ah,033h,04fh,033h,043h,037h,043h,043h,036h,043h,037h,043h,043h,036h,043h,032h	; 6e84  3O3C10*2O1CR7RC6*3O3C7CC6C7CC6C2
	defb 030h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,031h,030h,02ah,032h,04fh,031h,043h,052h,037h,052h,043h	; 6ea4  0*2O1C*3O3C*2O1C*3O3C10*2O1CR7RC
	defb 036h,02ah,033h,04fh,033h,043h,037h,043h,043h,036h,043h,037h,043h,043h,036h,043h,032h,030h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h	; 6ec4  6*3O3C7CC6C7CC6C20*2O1C*3O3C*2O1
	defb 043h,02ah,033h,04fh,033h,043h,031h,030h,02ah,032h,04fh,031h,043h,052h,037h,052h,043h,036h,02ah,033h,04fh,033h,043h,037h,043h,043h,036h,043h,037h,043h,043h,036h	; 6ee4  C*3O3C10*2O1CR7RC6*3O3C7CC6C7CC6
	defb 043h,032h,030h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,031h,030h,02ah,032h,04fh,031h,043h,052h,037h	; 6f04  C20*2O1C*3O3C*2O1C*3O3C10*2O1CR7
	defb 052h,043h,036h,02ah,033h,04fh,033h,043h,037h,043h,043h,036h,043h,037h,043h,043h,036h,043h,032h,030h,05dh,03ah,000h	; 6f24  RC6*3O3C7CC6C7CC6C20]:.

; ----------------------------------------------------------------------
; DATOS INST_09: Instrumentos de CITY ROUTE 201: 4 de 11 bytes
;   0x6f3b..0x6f67  (44 bytes)
DATA_INST_09:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,008h,004h,002h	; 6f3b  ......7....
	defb 00eh,00fh,000h,001h,00eh,003h,01eh,000h,008h,003h,002h	; 6f46  ...........
	defb 00dh,00dh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 6f51  ...........
	defb 00eh,00eh,000h,002h,000h,000h,014h,000h,000h,000h,000h	; 6f5c  ...........

; ----------------------------------------------------------------------
; DATOS MEL_09: CITY ROUTE 201: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x6f67..0x712e  (455 bytes)
DATA_MEL_09:
	defb 054h,031h,05bh,02ah,030h,04fh,035h,041h,031h,030h,04fh,036h,044h,023h,046h,04fh,035h,041h,04fh,036h,044h,047h,04fh,035h,041h,04fh,036h,044h,041h,044h,04fh,035h	; 6f67  T1[*0O5A10O6D#FO5AO6DGO5AO6DADO5
	defb 041h,04fh,036h,047h,044h,04fh,035h,041h,04fh,036h,023h,046h,044h,04fh,035h,041h,04fh,036h,044h,023h,046h,04fh,035h,041h,04fh,036h,044h,047h,04fh,035h,041h,04fh	; 6f87  AO6GDO5AO6#FDO5AO6D#FO5AO6DGO5AO
	defb 036h,044h,041h,044h,04fh,035h,041h,04fh,036h,047h,044h,04fh,035h,041h,04fh,036h,023h,046h,044h,04fh,035h,042h,04fh,036h,044h,047h,04fh,035h,042h,04fh,036h,044h	; 6fa7  6DADO5AO6GDO5AO6#FDO5BO6DGO5BO6D
	defb 041h,04fh,035h,042h,04fh,036h,044h,024h,042h,044h,04fh,035h,024h,042h,04fh,036h,041h,044h,04fh,035h,024h,042h,04fh,036h,047h,044h,04fh,035h,041h,04fh,036h,044h	; 6fc7  AO5BO6D$BDO5$BO6ADO5$BO6GDO5AO6D
	defb 023h,046h,04fh,035h,041h,04fh,036h,044h,045h,04fh,035h,041h,04fh,036h,044h,023h,046h,04fh,035h,041h,04fh,036h,044h,047h,044h,04fh,035h,041h,04fh,036h,023h,046h	; 6fe7  #FO5AO6DEO5AO6D#FO5AO6DGDO5AO6#F
	defb 044h,05dh,03ah,05bh,02ah,031h,04fh,033h,044h,031h,030h,044h,023h,046h,044h,044h,047h,044h,044h,041h,044h,044h,047h,044h,044h,023h,046h,044h,042h,042h,023h,046h	; 7007  D]:[*1O3D10D#FDDGDDADDGDD#FDBB#F
	defb 042h,042h,047h,042h,042h,041h,042h,042h,047h,042h,042h,023h,046h,042h,047h,047h,047h,047h,047h,041h,047h,047h,024h,042h,047h,047h,041h,047h,047h,047h,047h,044h	; 7027  BBGBBABBGBB#FBGGGGGAGG$BGGAGGGGD
	defb 044h,023h,046h,044h,044h,045h,044h,044h,023h,046h,044h,044h,047h,044h,044h,023h,046h,044h,05dh,03ah,04eh,031h,030h,05bh,02ah,032h,04fh,031h,043h,032h,030h,02ah	; 7047  D#FDDEDD#FDDGDD#FD]:N10[*2O1C20*
	defb 033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,02ah,032h,04fh	; 7067  3O3C*2O1C10C*3O3C20*2O1C*3O3C*2O
	defb 031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,043h,02ah,032h,04fh,031h,043h,032h,030h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah	; 7087  1C10C*3O3CC*2O1C20*3O3C*2O1C10C*
	defb 033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,043h,02ah,032h	; 70a7  3O3C20*2O1C*3O3C*2O1C10C*3O3CC*2
	defb 04fh,031h,043h,032h,030h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,02ah,033h	; 70c7  O1C20*3O3C*2O1C10C*3O3C20*2O1C*3
	defb 04fh,033h,043h,02ah,032h,04fh,031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,043h,02ah,032h,04fh,031h,043h,032h,030h,02ah,033h,04fh,033h,043h,02ah,032h,04fh	; 70e7  O3C*2O1C10C*3O3CC*2O1C20*3O3C*2O
	defb 031h,043h,031h,030h,043h,02ah,033h,04fh,033h,043h,032h,030h,02ah,032h,04fh,031h,043h,02ah,033h,04fh,033h,043h,02ah,032h,04fh,031h,043h,031h,030h,02ah,033h,04fh	; 7107  1C10C*3O3C20*2O1C*3O3C*2O1C10*3O
	defb 033h,043h,043h,043h,05dh,03ah,000h	; 7127

; ----------------------------------------------------------------------
; DATOS INST_10: Instrumentos de FINAL TOUCH DOWN: 4 de 11 bytes
;   0x712e..0x715a  (44 bytes)
DATA_INST_10:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,014h,005h,002h	; 712e  ......7....
	defb 00eh,00fh,000h,001h,00eh,003h,01eh,000h,008h,003h,002h	; 7139  ...........
	defb 00eh,00eh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 7144  ...........
	defb 00fh,00fh,000h,002h,000h,000h,014h,000h,000h,000h,000h	; 714f  ...........

; ----------------------------------------------------------------------
; DATOS MEL_10: FINAL TOUCH DOWN: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x715a..0x730b  (433 bytes)
DATA_MEL_10:
	defb 054h,031h,05bh,02ah,030h,04fh,035h,042h,035h,030h,04fh,036h,043h,031h,030h,044h,04fh,035h,042h,036h,030h,04fh,036h,043h,031h,030h,044h,04fh,035h,042h,036h,030h	; 715a  T1[*0O5B50O6C10DO5B60O6C10DO5B60
	defb 04fh,036h,043h,031h,030h,044h,04fh,035h,042h,036h,030h,04fh,036h,043h,031h,030h,044h,043h,036h,030h,044h,031h,030h,045h,043h,036h,030h,044h,031h,030h,045h,043h	; 717a  O6C10DO5B60O6C10DC60D10EC60D10EC
	defb 04fh,035h,047h,034h,030h,023h,046h,047h,032h,030h,041h,042h,04fh,036h,043h,05dh,03ah,05bh,02ah,031h,04fh,033h,047h,031h,030h,047h,047h,047h,047h,047h,047h,023h	; 719a  O5G40#FG20ABO6C]:[*1O3G10GGGGGG#
	defb 046h,032h,030h,023h,046h,031h,030h,023h,046h,023h,046h,023h,046h,023h,046h,023h,046h,046h,032h,030h,046h,031h,030h,046h,046h,046h,046h,046h,045h,032h,030h,045h	; 71ba  F20#F10#F#F#F#F#FF20F10FFFFFE20E
	defb 031h,030h,023h,046h,045h,047h,045h,023h,047h,041h,032h,030h,041h,031h,030h,041h,041h,041h,041h,041h,023h,047h,032h,030h,023h,047h,031h,030h,023h,047h,023h,047h	; 71da  10#FEGE#GA20A10AAAAA#G20#G10#G#G
	defb 023h,047h,023h,047h,023h,047h,023h,047h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,045h,044h,023h,046h,047h,041h,041h,05dh,03ah,04eh,031h,030h,05bh,02ah	; 71fa  #G#G#G#GDDDDDDDDDDED#FGAA]:N10[*
	defb 033h,04fh,033h,045h,032h,030h,045h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h	; 721a  3O3E20EE10*2O1#F*3O3E*2O1#F*3O3E
	defb 032h,030h,045h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,035h,023h,046h,02ah,033h,04fh,033h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h	; 723a  20EE10*2O1#F5#F*3O3E10*2O1#F*3O3
	defb 045h,032h,030h,045h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,032h,030h,045h	; 725a  E20EE10*2O1#F*3O3E*2O1#F*3O3E20E
	defb 045h,031h,030h,02ah,032h,04fh,031h,023h,046h,035h,023h,046h,02ah,033h,04fh,033h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,032h,030h	; 727a  E10*2O1#F5#F*3O3E10*2O1#F*3O3E20
	defb 045h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,032h,030h,045h,045h,031h,030h	; 729a  EE10*2O1#F*3O3E*2O1#F*3O3E20EE10
	defb 02ah,032h,04fh,031h,023h,046h,035h,023h,046h,02ah,033h,04fh,033h,045h,031h,030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,032h,030h,045h,045h,031h	; 72ba  *2O1#F5#F*3O3E10*2O1#F*3O3E20EE1
	defb 030h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,023h,046h,02ah,033h,04fh,033h,045h,032h,030h,045h,045h,031h,030h,02ah,032h,04fh	; 72da  0*2O1#F*3O3E*2O1#F*3O3E20EE10*2O
	defb 031h,023h,046h,035h,023h,046h,02ah,033h,04fh,033h,045h,045h,045h,045h,05dh,03ah,000h	; 72fa  1#F5#F*3O3EEEE]:.

; ----------------------------------------------------------------------
; DATOS INST_11: Instrumentos de CHILDREN PLAZA: 4 de 11 bytes
;   0x730b..0x7337  (44 bytes)
DATA_INST_11:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,012h,003h,002h	; 730b  ......7....
	defb 00eh,00fh,000h,001h,00eh,002h,01eh,000h,008h,003h,002h	; 7316  ...........
	defb 00dh,00dh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 7321  ...........
	defb 00eh,00eh,000h,002h,000h,000h,014h,000h,000h,000h,000h	; 732c  ...........

; ----------------------------------------------------------------------
; DATOS MEL_11: CHILDREN PLAZA: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x7337..0x74bd  (390 bytes)
DATA_MEL_11:
	defb 054h,031h,05bh,02ah,030h,04fh,035h,043h,031h,030h,044h,045h,032h,030h,043h,031h,030h,044h,045h,032h,030h,052h,031h,030h,043h,044h,045h,046h,045h,044h,043h,044h	; 7337  T1[*0O5C10DE20C10DE20R10CDEFEDCD
	defb 032h,030h,052h,031h,030h,045h,039h,030h,046h,032h,030h,045h,044h,033h,030h,043h,04fh,034h,024h,042h,032h,030h,024h,041h,033h,030h,047h,046h,032h,030h,052h,031h	; 7357  20R10E90F20ED30CO4$B20$A30GF20R1
	defb 030h,041h,041h,041h,042h,032h,030h,047h,04fh,035h,043h,038h,030h,05dh,03ah,05bh,02ah,031h,04fh,034h,043h,031h,030h,043h,043h,043h,043h,043h,043h,043h,043h,043h	; 7377  0AAAB20GO5C80]:[*1O4C10CCCCCCCCC
	defb 043h,043h,043h,043h,043h,043h,04fh,033h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,04fh,034h,043h,04fh,033h,041h,04fh,034h,045h,044h,043h,04fh,033h,042h	; 7397  CCCCCCO3AAAAAAAAAAO4CO3AO4EDCO3B
	defb 024h,042h,024h,042h,024h,042h,024h,042h,024h,042h,024h,042h,024h,042h,024h,042h,024h,041h,024h,041h,024h,041h,024h,041h,024h,041h,024h,041h,024h,041h,024h,041h	; 73b7  $B$B$B$B$B$B$B$B$A$A$A$A$A$A$A$A
	defb 046h,046h,046h,046h,047h,047h,047h,047h,04fh,034h,043h,043h,043h,043h,043h,04fh,033h,047h,041h,042h,05dh,03ah,04eh,031h,030h,05bh,02ah,032h,04fh,031h,041h,032h	; 73d7  FFFFGGGGO4CCCCCO3GAB]:N10[*2O1A2
	defb 030h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,02ah,033h,04fh,033h,045h,02ah	; 73f7  0*3O3E*2O1A10A*3O3E20*2O1A*3O3E*
	defb 032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,041h,031h,030h,041h	; 7417  2O1A10A*3O3E20*2O1A*3O3E*2O1A10A
	defb 02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h	; 7437  *3O3E20*2O1A*3O3E*2O1A10A*3O3E20
	defb 02ah,032h,04fh,031h,041h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,02ah,033h	; 7457  *2O1A*3O3E*2O1A10A*3O3E20*2O1A*3
	defb 04fh,033h,045h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h	; 7477  O3E*2O1A10A*3O3E20*2O1A*3O3E*2O1
	defb 041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,02ah,033h,04fh,033h,045h,02ah,032h,04fh,031h,041h,031h,030h,02ah,033h,04fh,033h	; 7497  A10A*3O3E20*2O1A*3O3E*2O1A10*3O3
	defb 045h,045h,045h,05dh,03ah,000h	; 74b7

; ----------------------------------------------------------------------
; DATOS INST_12: Instrumentos de PRI PRI HIPS !: 4 de 11 bytes
;   0x74bd..0x74e9  (44 bytes)
DATA_INST_12:
	defb 00eh,00fh,000h,001h,00dh,008h,037h,000h,008h,004h,002h	; 74bd  ......7....
	defb 00eh,00fh,000h,001h,00eh,002h,01eh,000h,008h,003h,002h	; 74c8  ...........
	defb 00dh,00dh,000h,001h,000h,001h,014h,000h,000h,000h,000h	; 74d3  ...........
	defb 00eh,00eh,000h,002h,000h,000h,014h,000h,000h,000h,000h	; 74de  ...........

; ----------------------------------------------------------------------
; DATOS MEL_12: PRI PRI HIPS !: la partitura en texto, tres voces separadas
;   por `:` y un 0 al final
;   0x74e9..0x76da  (497 bytes)
DATA_MEL_12:
	defb 054h,031h,05bh,02ah,030h,04fh,036h,043h,031h,030h,052h,043h,032h,030h,043h,031h,030h,04fh,035h,047h,041h,032h,030h,024h,042h,052h,031h,030h,041h,032h,030h,047h	; 74e9  T1[*0O6C10RC20C10O5GA20$BR10A20G
	defb 031h,030h,041h,047h,04fh,036h,043h,052h,043h,032h,030h,043h,031h,030h,04fh,035h,047h,041h,032h,030h,024h,042h,052h,031h,030h,041h,032h,030h,04fh,036h,043h,031h	; 7509  10AGO6CRC20C10O5GA20$BR10A20O6C1
	defb 030h,044h,043h,043h,052h,043h,032h,030h,043h,031h,030h,04fh,035h,047h,041h,032h,030h,024h,042h,052h,031h,030h,041h,032h,030h,047h,031h,030h,041h,047h,04fh,036h	; 7529  0DCCRC20C10O5GA20$BR10A20G10AGO6
	defb 043h,052h,043h,032h,030h,043h,031h,030h,04fh,035h,047h,041h,032h,030h,024h,042h,052h,031h,030h,041h,032h,030h,04fh,036h,043h,031h,030h,044h,043h,05dh,03ah,05bh	; 7549  CRC20C10O5GA20$BR10A20O6C10DC]:[
	defb 02ah,031h,04fh,034h,043h,031h,030h,043h,04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h,04fh,034h,043h,043h,04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h	; 7569  *1O4C10CO3GGAA$B$BO4CCO3GGAA$B$B
	defb 04fh,034h,043h,043h,04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h,04fh,034h,043h,043h,04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h,04fh,034h,043h,043h	; 7589  O4CCO3GGAA$B$BO4CCO3GGAA$B$BO4CC
	defb 04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h,04fh,034h,043h,043h,04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h,04fh,034h,043h,043h,04fh,033h,047h,047h	; 75a9  O3GGAA$B$BO4CCO3GGAA$B$BO4CCO3GG
	defb 041h,041h,024h,042h,024h,042h,04fh,034h,043h,043h,04fh,033h,047h,047h,041h,041h,024h,042h,024h,042h,05dh,03ah,05bh,04eh,031h,030h,02ah,032h,04fh,031h,041h,031h	; 75c9  AA$B$BO4CCO3GGAA$B$B]:[N10*2O1A1
	defb 030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h	; 75e9  0A*3O3E20*2O1A10A*3O3E20*2O1A10A
	defb 02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h	; 7609  *3O3E20*2O1A10A*3O3E20*2O1A10A*3
	defb 04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h	; 7629  O3E20*2O1A10A*3O3E20*2O1A10A*3O3
	defb 045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h	; 7649  E20*2O1A10A*3O3E20*2O1A10A*3O3E2
	defb 030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah	; 7669  0*2O1A10A*3O3E20*2O1A10A*3O3E20*
	defb 032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh	; 7689  2O1A10A*3O3E20*2O1A10A*3O3E20*2O
	defb 031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h,031h,030h,041h,02ah,033h,04fh,033h,045h,032h,030h,02ah,032h,04fh,031h,041h	; 76a9  1A10A*3O3E20*2O1A10A*3O3E20*2O1A
	defb 031h,030h,02ah,033h,04fh,033h,045h,031h,030h,045h,045h,04eh,033h,032h,05dh,03ah,000h	; 76c9  10*3O3E10EEN32]:.

; ----------------------------------------------------------------------
; DATOS INST_13: Instrumentos de la musiquilla de abrir CONFIG: 2 de 11 bytes
;   0x76da..0x76f0  (22 bytes)
DATA_INST_13:
	defb 00ch,00eh,002h,005h,003h,004h,000h,000h,000h,000h,000h	; 76da  ...........
	defb 00ah,00ch,002h,005h,003h,004h,000h,000h,000h,000h,000h	; 76e5  ...........

; ----------------------------------------------------------------------
; DATOS MEL_13: la musiquilla de abrir CONFIG: la partitura en texto, tres
;   voces separadas por `:` y un 0 al final
;   0x76f0..0x771c  (44 bytes)
DATA_MEL_13:
	defb 054h,033h,02ah,030h,04fh,034h,041h,031h,04fh,035h,043h,045h,042h,04fh,036h,045h,047h,042h,04fh,037h,043h,03ah,02ah,031h,052h,034h,04fh,034h,041h,031h,04fh,035h	; 76f0  T3*0O4A1O5CEBO6EGBO7C:*1R4O4A1O5
	defb 043h,045h,042h,04fh,036h,045h,047h,042h,04fh,037h,043h,000h	; 7710  CEBO6EGBO7C.

; ----------------------------------------------------------------------
; DATOS MEL_14: la musiquilla de cerrar CONFIG: la partitura en texto, tres
;   voces separadas por `:` y un 0 al final
;   0x771c..0x7748  (44 bytes)
DATA_MEL_14:
	defb 054h,032h,02ah,030h,04fh,037h,043h,031h,04fh,036h,042h,047h,045h,04fh,035h,042h,045h,043h,04fh,034h,041h,03ah,02ah,031h,052h,034h,04fh,037h,043h,031h,04fh,036h	; 771c  T2*0O7C1O6BGEO5BECO4A:*1R4O7C1O6
	defb 042h,047h,045h,04fh,035h,042h,045h,043h,04fh,034h,041h,000h	; 773c  BGEO5BECO4A.

; ======================================================================
; CODIGO 0x7748..0x7dca  (1666 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MOTOR DE MUSICA: PARTITURAS EN TEXTO =====
; Ordenes: C D E F G A B nota, R silencio, detras los cuadros; # sostenido y $ bemol, delante; O octava, T tempo,
; *n instrumento, @n desafina, N ruido, [n ... ] repite (sin n, para siempre), : cambia de voz.
; El motor entiende ademas P (portamento), V (volumen fijo), + y - (octava de la nota) y >, que ninguna partitura usa.
; ----------------------------------------------------------------------
toca_musica:		; Empieza la melodia A (1 a 14); con 0, silencio
	push af			;7748
	ld a,0ffh		;7749   ; el motor de la interrupcion, parado mientras tanto
	ld (0c970h),a		;774b   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	ld e,0bfh		;774e   ; R#7 del PSG: todo cerrado
	ld a,007h		;7750
	call 00093h		;7752   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,008h		;7755   ; los tres volumenes a 0
	ld c,000h		;7757
	call 00093h		;7759   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc a			;775c
	call 00093h		;775d   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc a			;7760
	call 00093h		;7761   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop af			;7764
	or a			;7765   ; 0: solo callar
	ret z			;7766
	dec a			;7767
	add a,a			;7768
	push af			;7769
	ld hl,05856h		;776a   ; 0x5856 tabla PARTITURAS
	add a,l			;776d   ; HL + A
	ld l,a			;776e
	jr nc,L_7772		;776f   ; sin pasar de pagina
	inc h			;7771
L_7772:
	ld e,(hl)			;7772   ; la partitura
	inc hl			;7773
	ld d,(hl)			;7774
	ld (0c965h),de		;7775   ; 0xC965 partitura en curso
	pop af			;7779
	ld hl,05872h		;777a   ; 0x5872 tabla INSTRUMENTOS
	add a,l			;777d   ; HL + A
	ld l,a			;777e
	jr nc,L_7782		;777f   ; sin pasar de pagina
	inc h			;7781
L_7782:
	ld e,(hl)			;7782   ; sus instrumentos
	inc hl			;7783
	ld d,(hl)			;7784
	ld (0c967h),de		;7785   ; 0xC967 sus instrumentos
	ld hl,0c9f8h		;7789   ; las tres pilas de repeticiones, vacias
	ld (0c9f6h),hl		;778c   ; 0xC9F6 pila de repeticiones, voz 0
	ld hl,0ca08h		;778f   ; 0xCA08 su primer hueco
	ld (0ca06h),hl		;7792   ; 0xCA06 pila de repeticiones, voz 1
	ld hl,0ca18h		;7795   ; 0xCA18 su primer hueco
	ld (0ca16h),hl		;7798   ; 0xCA16 pila de repeticiones, voz 2
	ld hl,0c969h		;779b   ; las tres voces, sin partitura
	ld b,006h		;779e
L_77A0:
	ld (hl),0ffh		;77a0
	inc hl			;77a2
	djnz L_77A0		;77a3
	ld de,(0c965h)		;77a5   ; 0xC965 partitura en curso
	ld hl,0c969h		;77a9   ; 0xC969 principio de las tres voces
	ld b,003h		;77ac
L_77AE:
	ld (hl),e			;77ae   ; la voz empieza aqui
	inc hl			;77af
	ld (hl),d			;77b0
	inc hl			;77b1
L_77B2:
	ld a,(de)			;77b2
	inc de			;77b3
	or a			;77b4   ; 0: se acabo la partitura
	jr z,L_77BD		;77b5
	cp 03ah		;77b7   ; `:`: empieza la voz siguiente
	jr nz,L_77B2		;77b9
	djnz L_77AE		;77bb
L_77BD:
	ld hl,0c978h		;77bd   ; las tres fichas a cero
	ld bc,0007eh		;77c0
L_77C3:
	ld (hl),000h		;77c3
	inc hl			;77c5
	dec bc			;77c6
	ld a,b			;77c7
	or c			;77c8   ; quedan?
	jr nz,L_77C3		;77c9
	ld hl,0c969h		;77cb   ; 0xC969 principio de las tres voces
	ld ix,0c978h		;77ce   ; 0xC978 las tres fichas de voz, de 42 bytes
	ld b,003h		;77d2
	ld de,0002ah		;77d4   ; 42 bytes por ficha
L_77D7:
	ld c,(hl)			;77d7
	inc hl			;77d8
	ld (ix+001h),c		;77d9   ; por donde va
	ld (ix+003h),c		;77dc   ; y donde empieza
	ld a,(hl)			;77df
	inc hl			;77e0
	ld (ix+002h),a		;77e1   ; +0x02 por donde va (alto)
	ld (ix+004h),a		;77e4   ; +0x04 principio (alto)
	and c			;77e7   ; los dos a 0xFF: no hay voz
	add a,001h		;77e8
	sbc a,a			;77ea
	ld (ix+000h),a		;77eb   ; +0x00 fase de la envolvente (4: callada, bit 7: acabada)
	ld (ix+005h),001h		;77ee   ; la primera nota, al primer cuadro
	ld (ix+006h),000h		;77f2   ; +0x06 cuadros de esta nota (alto)
	add ix,de		;77f6
	djnz L_77D7		;77f8
	xor a			;77fa   ; y que suene
	ld (0c971h),a		;77fb   ; 0xC971 la N (ruido) quita el tono
	ld (0c970h),a		;77fe   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	ret			;7801
cuadro_musica:		; La musica, un cuadro
	ld a,(0c970h)		;7802   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	cp 0ffh		;7805   ; callado
	ret z			;7807
	ld (0c972h),a		;7808   ; 0xC972 la orden, en esta pasada
	ld a,0ffh		;780b   ; el motor no se pisa si la interrupcion llega tarde
	ld (0c970h),a		;780d   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	ld ix,0c978h		;7810   ; 0xC978 las tres fichas de voz, de 42 bytes
	inc a			;7814
	ld (0c973h),a		;7815   ; suma de volumenes
cuadro_voz:		; Una voz tras otra
	ld (0c974h),a		;7818   ; 0xC974 voz en curso (0 a 2)
	bit 7,(ix+000h)		;781b   ; bit 7: esta voz ya ha acabado
	jr nz,L_7831		;781f
	xor a			;7821
	ld (0c970h),a		;7822   ; alguien sigue: no se calla
	call voz		;7825   ; voz: Un cuadro de la voz IX
	ld a,(0c973h)		;7828   ; 0xC973 suma de volumenes
	or (ix+00fh)		;782b   ; +0x0F volumen
	ld (0c973h),a		;782e   ; 0xC973 suma de volumenes
L_7831:
	ld de,0002ah		;7831
	add ix,de		;7834
	ld a,(0c974h)		;7836   ; 0xC974 voz en curso (0 a 2)
	inc a			;7839
	cp 003h		;783a   ; tres voces
	jr c,cuadro_voz		;783c   ; cuadro_voz: Una voz tras otra
	ld a,(0c972h)		;783e   ; 0xC972 la orden, en esta pasada
	cp 001h		;7841   ; se esta apagando?
	ret nz			;7843
	ld a,(0c970h)		;7844   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	cp 0ffh		;7847
	ret z			;7849
	ld a,001h		;784a
	ld (0c970h),a		;784c   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	ld a,(0c973h)		;784f   ; queda volumen en alguna?
	or a			;7852
	ret nz			;7853
	ld a,0ffh		;7854   ; no: callado
	ld (0c970h),a		;7856   ; 0xC970 orden al motor: 0 toca, 1 se apaga, 0xFF callado
	ret			;7859
voz:		; Un cuadro de la voz IX: si la nota se ha acabado, lee la partitura hasta la nota siguiente
	ld l,(ix+005h)		;785a   ; +0x05 cuadros de esta nota (bajo)
	ld h,(ix+006h)		;785d   ; +0x06 cuadros de esta nota (alto)
	dec hl			;7860   ; un cuadro menos
	ld (ix+005h),l		;7861   ; +0x05 cuadros de esta nota (bajo)
	ld (ix+006h),h		;7864   ; +0x06 cuadros de esta nota (alto)
	ld a,l			;7867
	or h			;7868
	jp nz,voz_sigue		;7869   ; sigue la misma nota
	ld e,(ix+001h)		;786c   ; +0x01 por donde va (bajo)
	ld d,(ix+002h)		;786f   ; +0x02 por donde va (alto)
	ld a,(ix+010h)		;7872   ; la octava de la ficha
	ld (0c975h),a		;7875   ; 0xC975 octava de esta nota
	xor a			;7878
	ld (0c976h),a		;7879   ; 0xC976 +1 sostenido, -1 bemol
	ld (ix+014h),a		;787c   ; sin portamento
voz_lee:		; Orden tras orden
	ld a,(de)			;787f
	or a			;7880
	jr z,voz_acaba		;7881   ; 0: fin
	cp 03ah		;7883   ; `:`: fin de la voz
	jr z,voz_acaba		;7885   ; voz_acaba: La voz no da para mas
	inc de			;7887
	call orden		;7888   ; orden: La orden A
	jr voz_lee		;788b   ; voz_lee: Orden tras orden
orden:		; La orden A; vuelve si no es una nota
	cp 04eh		;788d   ; `N`: ruido
	jp z,orden_ruido		;788f   ; orden_ruido: `Nn`
	cp 05bh		;7892   ; `[`: repetir desde aqui
	jp z,orden_abre		;7894   ; orden_abre: `[n`
	cp 05dh		;7897   ; `]`: hasta aqui
	jp z,orden_cierra		;7899   ; orden_cierra: `]`
	cp 02ah		;789c   ; `*`: instrumento
	jp z,orden_instrumento		;789e   ; orden_instrumento: `*n`
	cp 050h		;78a1   ; `P`: portamento
	jp z,orden_portamento		;78a3   ; orden_portamento: `Pnota1 nota2`
	cp 040h		;78a6   ; `@`: desafinar
	jp z,orden_arroba		;78a8   ; orden_arroba: `@n`
	cp 054h		;78ab   ; `T`: tempo
	jp z,orden_tempo		;78ad   ; orden_tempo: `Tn`
	cp 056h		;78b0   ; `V`: volumen fijo
	jp z,orden_volumen		;78b2   ; orden_volumen: `Vn`
	cp 04fh		;78b5   ; `O`: octava
	jp z,orden_octava		;78b7   ; orden_octava: `On`, o `O+` y `O-` para subir y bajar una
	cp 02bh		;78ba   ; `+`: una octava mas, solo esta nota
	jp z,octava_mas		;78bc   ; octava_mas: Una octava mas para esta nota. Ninguna partitura la usa
	cp 02dh		;78bf   ; `-`: una octava menos, solo esta nota
	jp z,octava_menos		;78c1   ; octava_menos: Una octava menos para esta nota. Ninguna partitura la usa
	cp 023h		;78c4   ; `#`: sostenido
	jp z,orden_sostenido		;78c6   ; orden_sostenido: `#`
	cp 024h		;78c9   ; `$`: bemol
	jp z,orden_bemol		;78cb   ; orden_bemol: `$`
	cp 03eh		;78ce   ; `>`: apagar
	jr z,orden_apaga		;78d0   ; orden_apaga: `>`
	pop hl			;78d2   ; una nota o un silencio: no vuelve
	call nota		;78d3   ; nota: La nota A a periodo del PSG en HL
	jr c,voz_lee		;78d6   ; voz_lee: Orden tras orden
	call duracion		;78d8   ; su duracion
	call env_empieza		;78db   ; y su envolvente
	jr voz_suena		;78de   ; voz_suena: Guarda por donde va y manda el tono
orden_apaga:		; `>`: la melodia se apaga poco a poco. Ninguna partitura la lleva
	ld a,001h		;78e0
	ld (0c972h),a		;78e2   ; 0xC972 la orden, en esta pasada
	ret			;78e5
voz_acaba:		; La voz no da para mas: silencio y marcada
	xor a			;78e6
	ld (ix+012h),a		;78e7   ; +0x12 periodo (bajo)
	ld (ix+013h),a		;78ea   ; +0x13 periodo (alto)
	set 7,(ix+000h)		;78ed   ; +0x00 fase de la envolvente (4: callada, bit 7: acabada)
voz_suena:		; Guarda por donde va y manda el tono
	ld (ix+001h),e		;78f1   ; +0x01 por donde va (bajo)
	ld (ix+002h),d		;78f4   ; +0x02 por donde va (alto)
	ld l,(ix+012h)		;78f7   ; +0x12 periodo (bajo)
	ld h,(ix+013h)		;78fa   ; +0x13 periodo (alto)
	ld a,(0c974h)		;78fd   ; 0xC974 voz en curso (0 a 2)
	ld c,a			;7900
	jp manda_nota		;7901   ; manda_nota: Tono y mezclador
orden_arroba:		; `@n`: suma n al periodo, para que dos voces iguales no suenen iguales
	call numero		;7904   ; numero: El numero decimal que sigue en la partitura
	jr nc,L_790A		;7907
	xor a			;7909
L_790A:
	ld (ix+01eh),a		;790a   ; +0x1E desafinado (@)
	ret			;790d
orden_abre:		; `[n`: apila las vueltas y donde empieza
	ld a,(0c974h)		;790e   ; 0xC974 voz en curso (0 a 2)
	add a,a			;7911   ; 16 bytes de pila por voz
	add a,a			;7912   ; x4
	add a,a			;7913   ; x8
	add a,a			;7914
	ld hl,0c9f6h		;7915   ; 0xC9F6 pila de repeticiones, voz 0
	add a,l			;7918   ; HL + A
	ld l,a			;7919
	jr nc,L_791D		;791a   ; sin pasar de pagina
	inc h			;791c
L_791D:
	call numero		;791d   ; cuantas veces
	jr nc,L_7924		;7920
	ld a,0ffh		;7922   ; sin numero: 0xFF, para siempre
L_7924:
	ld c,(hl)			;7924   ; donde queda hueco en la pila
	inc hl			;7925
	ld b,(hl)			;7926
	ld (bc),a			;7927   ; las vueltas
	inc bc			;7928
	ld a,e			;7929
	ld (bc),a			;792a   ; y la direccion de despues del corchete
	inc bc			;792b
	ld a,d			;792c
	ld (bc),a			;792d
	inc bc			;792e
	ld (hl),b			;792f   ; la pila ha crecido tres bytes
	dec hl			;7930
	ld (hl),c			;7931
	ret			;7932
orden_cierra:		; `]`: si quedan vueltas, atras; si no, desapila
	push de			;7933
	ld a,(0c974h)		;7934   ; 0xC974 voz en curso (0 a 2)
	add a,a			;7937   ; 16 bytes de pila por voz
	add a,a			;7938   ; x4
	add a,a			;7939   ; x8
	add a,a			;793a
	ld hl,0c9f6h		;793b   ; 0xC9F6 pila de repeticiones, voz 0
	add a,l			;793e   ; HL + A
	ld l,a			;793f
	jr nc,L_7943		;7940   ; sin pasar de pagina
	inc h			;7942
L_7943:
	push hl			;7943
	ld e,(hl)			;7944
	inc hl			;7945
	ld d,(hl)			;7946
	inc hl			;7947
	or a			;7948
	sbc hl,de		;7949   ; la pila esta vacia?
	jr z,cierra_todo		;794b   ; cierra_todo: Un `]` sin `[`
	ex de,hl			;794d
	dec hl			;794e
	ld d,(hl)			;794f
	dec hl			;7950
	ld e,(hl)			;7951
	dec hl			;7952
	ld a,(hl)			;7953
	cp 0ffh		;7954   ; 0xFF: para siempre
	jr z,cierra_vuelve		;7956   ; cierra_vuelve: Otra vuelta
	dec (hl)			;7958   ; una menos
	jr nz,cierra_vuelve		;7959   ; cierra_vuelve: Otra vuelta
	ex de,hl			;795b
	pop hl			;795c
	ld (hl),e			;795d   ; la pila queda como estaba antes del `[`
	inc hl			;795e
	ld (hl),d			;795f
	pop de			;7960
	ret			;7961
cierra_vuelve:		; Otra vuelta: DE = principio de la repeticion
	pop hl			;7962
	pop af			;7963
	ret			;7964
cierra_todo:		; Un `]` sin `[`: al principio de la voz
	pop hl			;7965
	pop de			;7966
	ld e,(ix+003h)		;7967   ; +0x03 principio (bajo)
	ld d,(ix+004h)		;796a   ; +0x04 principio (alto)
	ret			;796d
orden_ruido:		; `Nn`: solo en la voz 2; n menor de 32, periodo del ruido; de 32 en adelante, fuera ruido
	ld a,(0c974h)		;796e   ; 0xC974 voz en curso (0 a 2)
	cp 002h		;7971   ; la voz 2 es el canal C
	ret nz			;7973
	call numero		;7974   ; numero: El numero decimal que sigue en la partitura
	push de			;7977
	cp 020h		;7978   ; menor de 32
	jr nc,L_7986		;797a
	ld e,a			;797c
	ld a,006h		;797d   ; R#6 del PSG
	call 00093h		;797f   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,001h		;7982   ; mientras haya ruido no hay tono
	jr L_7994		;7984
L_7986:
	ld a,007h		;7986
	call 00096h		;7988   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	or 020h		;798b   ; cierra el ruido C
	ld e,a			;798d
	ld a,007h		;798e
	call 00093h		;7990   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	xor a			;7993
L_7994:
	ld (0c971h),a		;7994   ; 0xC971 la N (ruido) quita el tono
	pop de			;7997
	ret			;7998
orden_instrumento:		; `*n`: 7 bytes de envolvente y 4 de vibrato
	call numero		;7999   ; numero: El numero decimal que sigue en la partitura
	ret c			;799c
	ld hl,(0c967h)		;799d   ; 0xC967 sus instrumentos
	or a			;79a0
	jr z,L_79AA		;79a1
	ld bc,0000bh		;79a3   ; 11 bytes por instrumento
L_79A6:
	add hl,bc			;79a6
	dec a			;79a7
	jr nz,L_79A6		;79a8
L_79AA:
	push de			;79aa
	push ix		;79ab
	pop de			;79ad
	ld a,008h		;79ae   ; a +8 de la ficha
	add a,e			;79b0
	ld e,a			;79b1
	jr nc,L_79B5		;79b2
	inc d			;79b4
L_79B5:
	ld bc,00007h		;79b5   ; siete
	ldir		;79b8
	pop de			;79ba
	ld a,(hl)			;79bb   ; clase de vibrato
	ld (ix+025h),a		;79bc   ; +0x25 vibrato: clase
	inc hl			;79bf
	ld a,(hl)			;79c0   ; cuadros antes de que empiece
	ld (ix+023h),a		;79c1   ; +0x23 vibrato: espera
	ld (ix+024h),a		;79c4   ; +0x24 vibrato: espera que queda
	inc hl			;79c7
	ld c,(hl)			;79c8   ; medio periodo y profundidad
	inc hl			;79c9
	ld b,(hl)			;79ca
	jp prepara_vibrato		;79cb   ; prepara_vibrato: Medio periodo C y profundidad B
orden_tempo:		; `Tn`: cada unidad de duracion son n cuadros; vale para las tres voces
	call numero		;79ce   ; numero: El numero decimal que sigue en la partitura
	ret c			;79d1
	ld (0c977h),a		;79d2   ; 0xC977 tempo (T): por cuanto se multiplica una duracion
	ret			;79d5
orden_volumen:		; `Vn`: volumen fijo, sin subida ni caida. Ninguna partitura la lleva
	call numero		;79d6   ; numero: El numero decimal que sigue en la partitura
	ret c			;79d9
	ld (ix+00ch),a		;79da   ; +0x0C volumen sostenido
	xor a			;79dd
	ld (ix+00ah),a		;79de   ; +0x0A ritmo de subida
	ld (ix+00bh),a		;79e1   ; +0x0B ritmo de caida
	ld (ix+00eh),a		;79e4   ; +0x0E cuadros antes del final en que se apaga
	ret			;79e7
orden_octava:		; `On`, o `O+` y `O-` para subir y bajar una
	ld a,(de)			;79e8
	cp 02bh		;79e9   ; `+`
	jr z,L_79F7		;79eb
	cp 02dh		;79ed   ; `-`
	jr z,L_79FB		;79ef
	call numero		;79f1   ; numero: El numero decimal que sigue en la partitura
	ret c			;79f4
	jr L_7A01		;79f5
L_79F7:
	ld a,001h		;79f7
	jr L_79FD		;79f9
L_79FB:
	ld a,0ffh		;79fb
L_79FD:
	add a,(ix+010h)		;79fd   ; +0x10 octava
	inc de			;7a00
L_7A01:
	ld (ix+010h),a		;7a01   ; +0x10 octava
	ld (0c975h),a		;7a04   ; 0xC975 octava de esta nota
	ret			;7a07
octava_mas:		; Una octava mas para esta nota. Ninguna partitura la usa
	ld hl,0c975h		;7a08   ; 0xC975 octava de esta nota
	inc (hl)			;7a0b
	ret			;7a0c
octava_menos:		; Una octava menos para esta nota. Ninguna partitura la usa
	ld hl,0c975h		;7a0d   ; 0xC975 octava de esta nota
	dec (hl)			;7a10
	ret			;7a11
orden_sostenido:		; `#`
	ld a,001h		;7a12
	ld (0c976h),a		;7a14   ; 0xC976 +1 sostenido, -1 bemol
	ret			;7a17
orden_bemol:		; `$`
	ld a,0ffh		;7a18
	ld (0c976h),a		;7a1a   ; 0xC976 +1 sostenido, -1 bemol
	ret			;7a1d
nota:		; La nota A a periodo del PSG en HL; acarreo si no es una nota
	ld b,008h		;7a1e   ; siete notas y el silencio
	ld hl,07dcah		;7a20   ; 0x7DCA tabla NOTAS
L_7A23:
	cp (hl)			;7a23   ; es esta?
	inc hl			;7a24
	jr z,L_7A2C		;7a25
	inc hl			;7a27
	djnz L_7A23		;7a28
	scf			;7a2a   ; ni una cosa ni otra: se salta la letra
	ret			;7a2b
L_7A2C:
	ld a,(hl)			;7a2c
	cp 0ffh		;7a2d   ; `R`: silencio
	jr z,L_7A6F		;7a2f
	ld a,(ix+023h)		;7a31   ; +0x23 vibrato: espera
	or a			;7a34   ; el vibrato vuelve a empezar
	jr z,L_7A44		;7a35
	ld (ix+024h),a		;7a37   ; +0x24 vibrato: espera que queda
	ld a,(ix+027h)		;7a3a   ; +0x27 vibrato: medio periodo
	ld (ix+028h),a		;7a3d   ; +0x28 vibrato: cuadros que quedan
	ld (ix+01fh),000h		;7a40   ; +0x1F vibrato: lo que se suma
L_7A44:
	ld a,(0c976h)		;7a44   ; 0xC976 +1 sostenido, -1 bemol
	add a,(hl)			;7a47   ; mas el semitono
	add a,a			;7a48
	ld hl,07ddah		;7a49   ; el periodo de la octava 1
	add a,l			;7a4c   ; HL + A
	ld l,a			;7a4d
	jr nc,L_7A51		;7a4e   ; sin pasar de pagina
	inc h			;7a50
L_7A51:
	ld a,(hl)			;7a51
	inc hl			;7a52
	ld h,(hl)			;7a53
	ld l,a			;7a54
	ld a,(0c975h)		;7a55   ; 0xC975 octava de esta nota
	or a			;7a58
	jp m,L_7A5E		;7a59
	jr nz,L_7A60		;7a5c
L_7A5E:
	ld a,001h		;7a5e   ; por debajo de la octava 1 no hay
L_7A60:
	cp 009h		;7a60   ; ni por encima de la 9
	jr c,L_7A66		;7a62
	ld a,009h		;7a64
L_7A66:
	dec a			;7a66
	jr z,L_7A74		;7a67
	srl h		;7a69   ; cada octava, la mitad
	rr l		;7a6b
	jr L_7A66		;7a6d
L_7A6F:
	ld hl,00000h		;7a6f
	jr L_7A7F		;7a72
L_7A74:
	jr nc,L_7A77		;7a74   ; el ultimo bit perdido, redondeado
	inc hl			;7a76
L_7A77:
	ld a,(ix+01eh)		;7a77   ; lo desafinado
	add a,l			;7a7a   ; HL + A
	ld l,a			;7a7b
	jr nc,L_7A7F		;7a7c   ; sin pasar de pagina
	inc h			;7a7e
L_7A7F:
	ld a,(ix+014h)		;7a7f   ; +0x14 portamento: 1 sube, 0xFF baja
	or a			;7a82   ; con portamento, el tono de salida ya esta
	jr nz,L_7A8B		;7a83
	ld (ix+012h),l		;7a85   ; +0x12 periodo (bajo)
	ld (ix+013h),h		;7a88   ; +0x13 periodo (alto)
L_7A8B:
	xor a			;7a8b
	ret			;7a8c
duracion:		; El numero de detras de la nota, o el ultimo que hubo, por el tempo
	call numero		;7a8d   ; numero: El numero decimal que sigue en la partitura
	jr c,L_7A95		;7a90
	ld (ix+011h),a		;7a92   ; +0x11 duracion por defecto
L_7A95:
	ld c,(ix+011h)		;7a95   ; +0x11 duracion por defecto
	ld a,(0c977h)		;7a98   ; 0xC977 tempo (T): por cuanto se multiplica una duracion
	ld hl,00000h		;7a9b
	ld b,h			;7a9e
L_7A9F:
	add hl,bc			;7a9f
	dec a			;7aa0   ; tantas veces como el tempo
	jr nz,L_7A9F		;7aa1
	ld (ix+005h),l		;7aa3   ; +0x05 cuadros de esta nota (bajo)
	ld (ix+006h),h		;7aa6   ; +0x06 cuadros de esta nota (alto)
	ret			;7aa9
voz_sigue:		; Un cuadro de una nota que sigue: vibrato, portamento y envolvente
	xor a			;7aaa
	ld (0c96fh),a		;7aab   ; 0xC96F hay que mandar el tono
	call vibrato		;7aae   ; vibrato: Un cuadro de vibrato
	call portamento		;7ab1   ; portamento: Un cuadro de portamento
	ld a,(0c96fh)		;7ab4   ; 0xC96F hay que mandar el tono
	or a			;7ab7
	call nz,manda_tono_1		;7ab8   ; solo si ha cambiado el tono
	ld a,(0c972h)		;7abb   ; 0xC972 la orden, en esta pasada
	cp 001h		;7abe   ; se esta apagando?
	jr nz,envolvente		;7ac0   ; envolvente: Fases
	dec (ix+007h)		;7ac2   ; un paso de volumen cada tantos cuadros
	ret nz			;7ac5
	ld a,(ix+00fh)		;7ac6   ; +0x0F volumen
	or a			;7ac9
	ret z			;7aca
	dec (ix+00fh)		;7acb   ; +0x0F volumen
	ld a,(ix+00fh)		;7ace   ; +0x0F volumen
	add a,a			;7ad1   ; cuatro cuadros por cada punto de volumen: cada vez mas deprisa
	add a,a			;7ad2
	ld (ix+007h),a		;7ad3   ; +0x07 cuadros hasta el siguiente paso de volumen
	jp manda_volumen		;7ad6   ; manda_volumen: El volumen de la ficha al canal
envolvente:		; Fases: 0 sube, 1 cae, 2 se sostiene, 3 se apaga, 4 callada
	dec (ix+007h)		;7ad9   ; +0x07 cuadros hasta el siguiente paso de volumen
	ret nz			;7adc
	ld a,(ix+000h)		;7add   ; la fase
	or a			;7ae0
	jr z,env_sube		;7ae1   ; env_sube: Hasta el volumen maximo
	dec a			;7ae3
	jr z,env_cae		;7ae4   ; env_cae: Hasta el sostenido
	dec a			;7ae6
	jr z,env_sostiene		;7ae7   ; env_sostiene: Hasta que le quedan los cuadros del final
	dec a			;7ae9
	jr z,env_apaga		;7aea   ; env_apaga: Hasta 0
	ret			;7aec
env_sube:		; Hasta el volumen maximo
	ld a,(ix+00fh)		;7aed   ; +0x0F volumen
	cp (ix+009h)		;7af0   ; +0x09 volumen maximo
	jr z,L_7B5A		;7af3
	jr nc,L_7AFC		;7af5
	inc (ix+00fh)		;7af7   ; +0x0F volumen
	jr L_7AFF		;7afa
L_7AFC:
	dec (ix+00fh)		;7afc   ; +0x0F volumen
L_7AFF:
	ld a,(ix+00ah)		;7aff   ; +0x0A ritmo de subida
	jp L_7B91		;7b02
env_cae:		; Hasta el sostenido
	ld a,(ix+00ch)		;7b05   ; +0x0C volumen sostenido
	cp (ix+00fh)		;7b08   ; +0x0F volumen
	jr z,L_7B68		;7b0b
	jr nc,L_7B14		;7b0d
	dec (ix+00fh)		;7b0f   ; +0x0F volumen
	jr L_7B17		;7b12
L_7B14:
	inc (ix+00fh)		;7b14   ; +0x0F volumen
L_7B17:
	ld a,(ix+00bh)		;7b17   ; +0x0B ritmo de caida
	jr L_7B91		;7b1a
env_sostiene:		; Hasta que le quedan los cuadros del final
	ld a,(ix+006h)		;7b1c   ; +0x06 cuadros de esta nota (alto)
	or a			;7b1f
	jr nz,L_7B2A		;7b20
	ld a,(ix+00eh)		;7b22   ; +0x0E cuadros antes del final en que se apaga
	cp (ix+005h)		;7b25   ; +0x05 cuadros de esta nota (bajo)
	jr nc,L_7B80		;7b28
L_7B2A:
	ld a,001h		;7b2a
	jr L_7B91		;7b2c
env_apaga:		; Hasta 0
	dec (ix+00fh)		;7b2e   ; +0x0F volumen
	jr z,env_calla		;7b31   ; env_calla: Fase 4
	ld a,(ix+00dh)		;7b33   ; +0x0D ritmo del final
	jr L_7B91		;7b36
env_empieza:		; Al empezar una nota: la primera fase que dure algo
	ld a,(0c972h)		;7b38   ; 0xC972 la orden, en esta pasada
	cp 001h		;7b3b   ; apagandose: no se toca
	ret z			;7b3d
	ld a,(ix+012h)		;7b3e   ; +0x12 periodo (bajo)
	or (ix+013h)		;7b41   ; +0x13 periodo (alto)
	jr z,env_calla		;7b44   ; silencio
	ld a,(ix+008h)		;7b46   ; +0x08 volumen de ataque
	ld (ix+00fh),a		;7b49   ; +0x0F volumen
	ld b,000h		;7b4c
	ld a,(ix+00ah)		;7b4e   ; la subida
	or a			;7b51
	jr nz,L_7B8E		;7b52
	ld a,(ix+009h)		;7b54   ; +0x09 volumen maximo
	ld (ix+00fh),a		;7b57   ; +0x0F volumen
L_7B5A:
	ld b,001h		;7b5a
	ld a,(ix+00bh)		;7b5c   ; la caida
	or a			;7b5f
	jr nz,L_7B8E		;7b60
	ld a,(ix+00ch)		;7b62   ; +0x0C volumen sostenido
	ld (ix+00fh),a		;7b65   ; +0x0F volumen
L_7B68:
	ld a,(ix+00fh)		;7b68   ; +0x0F volumen
	or a			;7b6b
	jr z,env_calla		;7b6c   ; env_calla: Fase 4
	ld a,(ix+006h)		;7b6e   ; +0x06 cuadros de esta nota (alto)
	or a			;7b71
	jr nz,L_7B7A		;7b72
	ld a,(ix+005h)		;7b74   ; +0x05 cuadros de esta nota (bajo)
	cp (ix+00eh)		;7b77   ; le queda menos que el final?
L_7B7A:
	ld b,002h		;7b7a
	ld a,001h		;7b7c
	jr nc,L_7B8E		;7b7e
L_7B80:
	ld b,003h		;7b80
	ld a,(ix+00dh)		;7b82   ; el final
	or a			;7b85
	jr nz,L_7B8E		;7b86
	ld (ix+00fh),000h		;7b88   ; +0x0F volumen
env_calla:		; Fase 4
	ld b,004h		;7b8c
L_7B8E:
	ld (ix+000h),b		;7b8e   ; +0x00 fase de la envolvente (4: callada, bit 7: acabada)
L_7B91:
	ld (ix+007h),a		;7b91   ; +0x07 cuadros hasta el siguiente paso de volumen
	jp manda_volumen		;7b94   ; manda_volumen: El volumen de la ficha al canal
prepara_vibrato:		; Medio periodo C y profundidad B: calcula el reparto para sumar la profundidad entera en C cuadros
	ld (ix+027h),c		;7b97   ; +0x27 vibrato: medio periodo
	ld (ix+028h),c		;7b9a   ; +0x28 vibrato: cuadros que quedan
	ld (ix+029h),b		;7b9d   ; +0x29 vibrato: profundidad
	xor a			;7ba0
	ld (ix+026h),a		;7ba1   ; +0x26 vibrato: sentido
	ld (ix+01fh),a		;7ba4   ; +0x1F vibrato: lo que se suma
	ld a,(ix+025h)		;7ba7   ; +0x25 vibrato: clase
	cp 001h		;7baa   ; clase 1: salta de uno a otro
	jr z,vibrato_salto		;7bac   ; vibrato_salto: Clase 1
	ld a,b			;7bae
	or a			;7baf
	ret z			;7bb0   ; sin profundidad no hay vibrato
	ld (ix+026h),001h		;7bb1   ; +0x26 vibrato: sentido
	jp p,L_7BBF		;7bb5
	neg		;7bb8   ; profundidad negativa: empieza al reves
	ld b,a			;7bba
	ld (ix+026h),0ffh		;7bbb   ; +0x26 vibrato: sentido
L_7BBF:
	sub c			;7bbf
	jr nc,L_7BD5		;7bc0   ; mas cuadros que puntos
	res 7,(ix+025h)		;7bc2   ; +0x25 vibrato: clase
L_7BC6:
	ld (ix+020h),b		;7bc6   ; +0x20 vibrato: el lado corto
	ld (ix+021h),c		;7bc9   ; +0x21 vibrato: el lado largo
	srl c		;7bcc   ; la mitad, redondeada
	jr nc,L_7BD1		;7bce
	inc c			;7bd0
L_7BD1:
	ld (ix+022h),c		;7bd1   ; +0x22 vibrato: resto
	ret			;7bd4
L_7BD5:
	set 7,(ix+025h)		;7bd5   ; mas puntos que cuadros
	ld a,b			;7bd9
	ld b,c			;7bda
	ld c,a			;7bdb
	jr L_7BC6		;7bdc
vibrato_salto:		; Clase 1: el tono salta y vuelve
	ld a,b			;7bde
	or a			;7bdf
	ret z			;7be0
	ld (ix+026h),001h		;7be1   ; +0x26 vibrato: sentido
	ld (ix+01fh),b		;7be5   ; +0x1F vibrato: lo que se suma
	ret			;7be8
vibrato:		; Un cuadro de vibrato
	ld a,(ix+029h)		;7be9   ; +0x29 vibrato: profundidad
	or a			;7bec
	ret z			;7bed
	ld a,(ix+024h)		;7bee   ; +0x24 vibrato: espera que queda
	or a			;7bf1   ; todavia espera
	jr z,L_7BF8		;7bf2
	dec (ix+024h)		;7bf4   ; +0x24 vibrato: espera que queda
	ret			;7bf7
L_7BF8:
	ld a,(ix+028h)		;7bf8   ; +0x28 vibrato: cuadros que quedan
	or a			;7bfb
	jp nz,vib_cuenta		;7bfc   ; sigue medio periodo
	ld a,(ix+027h)		;7bff   ; +0x27 vibrato: medio periodo
	ld (ix+028h),a		;7c02   ; +0x28 vibrato: cuadros que quedan
	ld a,(ix+025h)		;7c05   ; +0x25 vibrato: clase
	and 003h		;7c08   ; las cuatro clases
	jr z,vib_triangulo		;7c0a   ; vib_triangulo: Clase 0
	dec a			;7c0c
	jr z,vib_salta		;7c0d   ; vib_salta: Clase 1
	dec a			;7c0f
	jr z,vib_sierra		;7c10   ; vib_sierra: Clase 2
	xor a			;7c12   ; clase 3: una vez y se quita
	ld (ix+028h),a		;7c13   ; +0x28 vibrato: cuadros que quedan
	ld (ix+01fh),a		;7c16   ; +0x1F vibrato: lo que se suma
	ret			;7c19
vib_salta:		; Clase 1: entero o nada
	ld a,(ix+01fh)		;7c1a   ; +0x1F vibrato: lo que se suma
	or a			;7c1d
	jr z,L_7C23		;7c1e
	xor a			;7c20
	jr L_7C26		;7c21
L_7C23:
	ld a,(ix+029h)		;7c23   ; +0x29 vibrato: profundidad
L_7C26:
	ld (ix+01fh),a		;7c26   ; +0x1F vibrato: lo que se suma
	ld a,001h		;7c29
	ld (0c96fh),a		;7c2b   ; 0xC96F hay que mandar el tono
	ret			;7c2e
vib_sierra:		; Clase 2: vuelve de golpe al principio
	ld (ix+01fh),000h		;7c2f   ; +0x1F vibrato: lo que se suma
	jr L_7C3D		;7c33
vib_triangulo:		; Clase 0: cambia de sentido
	ld a,(ix+026h)		;7c35   ; +0x26 vibrato: sentido
	neg		;7c38
	ld (ix+026h),a		;7c3a   ; +0x26 vibrato: sentido
L_7C3D:
	ld a,(ix+021h)		;7c3d   ; +0x21 vibrato: el lado largo
	srl a		;7c40
	jr nc,L_7C45		;7c42
	inc a			;7c44
L_7C45:
	ld (ix+022h),a		;7c45   ; +0x22 vibrato: resto
vib_cuenta:		; Un cuadro del medio periodo
	dec (ix+028h)		;7c48   ; +0x28 vibrato: cuadros que quedan
	ld a,(ix+025h)		;7c4b   ; +0x25 vibrato: clase
	cp 001h		;7c4e
	ret z			;7c50
	ld h,(ix+022h)		;7c51   ; +0x22 vibrato: resto
	ld l,(ix+021h)		;7c54   ; +0x21 vibrato: el lado largo
	ld c,(ix+01fh)		;7c57   ; +0x1F vibrato: lo que se suma
	ld b,(ix+026h)		;7c5a   ; +0x26 vibrato: sentido
	call reparte		;7c5d   ; reparte: Suma el lado corto y resta el largo
	ld (ix+022h),h		;7c60   ; +0x22 vibrato: resto
	ld a,c			;7c63
	cp (ix+01fh)		;7c64   ; no ha cambiado
	ret z			;7c67
	ld (ix+01fh),c		;7c68   ; +0x1F vibrato: lo que se suma
	ld a,001h		;7c6b
	ld (0c96fh),a		;7c6d   ; 0xC96F hay que mandar el tono
	ret			;7c70
reparte:		; Suma el lado corto y resta el largo: Bresenham, para repartir la profundidad entre los cuadros
	or a			;7c71
	jp m,reparte_varios		;7c72   ; mas puntos que cuadros: varios puntos por cuadro
	ld a,(ix+020h)		;7c75   ; +0x20 vibrato: el lado corto
	add a,h			;7c78
	ld h,a			;7c79
	sub l			;7c7a
	ret c			;7c7b
	ld h,a			;7c7c
	ld a,c			;7c7d
	add a,b			;7c7e
	ld c,a			;7c7f
	ret			;7c80
reparte_varios:		; Hasta que el resto se acabe
	ld a,c			;7c81
	add a,b			;7c82
	ld c,a			;7c83
	ld a,(ix+020h)		;7c84   ; +0x20 vibrato: el lado corto
	add a,h			;7c87
	ld h,a			;7c88
	sub l			;7c89
	jr c,reparte_varios		;7c8a   ; reparte_varios: Hasta que el resto se acabe
	ld h,a			;7c8c
	ret			;7c8d
orden_portamento:		; `Pnota1 nota2`: resbala de una a otra. Ninguna partitura la lleva
	ld a,(ix+011h)		;7c8e   ; +0x11 duracion por defecto
	push af			;7c91
	call duracion		;7c92   ; duracion: El numero de detras de la nota, o el ultimo que hubo, por el tempo
	pop af			;7c95
	ld (ix+011h),a		;7c96   ; +0x11 duracion por defecto
	push de			;7c99
	call marca_nota		;7c9a   ; marca_nota: Las marcas de una nota del portamento
	ld l,(ix+012h)		;7c9d   ; +0x12 periodo (bajo)
	ld h,(ix+013h)		;7ca0   ; +0x13 periodo (alto)
	push hl			;7ca3
	ld a,(de)			;7ca4
	call nota		;7ca5   ; la nota de llegada
	ld e,(ix+012h)		;7ca8   ; +0x12 periodo (bajo)
	ld d,(ix+013h)		;7cab   ; +0x13 periodo (alto)
	pop hl			;7cae
	ld (ix+012h),l		;7caf   ; +0x12 periodo (bajo)
	ld (ix+013h),h		;7cb2   ; +0x13 periodo (alto)
	ld (ix+014h),0ffh		;7cb5   ; +0x14 portamento: 1 sube, 0xFF baja
	or a			;7cb9
	sbc hl,de		;7cba   ; hacia donde
	jr nc,L_7CC9		;7cbc
	ld a,h			;7cbe
	cpl			;7cbf
	ld h,a			;7cc0
	ld a,l			;7cc1
	cpl			;7cc2
	ld l,a			;7cc3
	inc hl			;7cc4
	ld (ix+014h),001h		;7cc5   ; +0x14 portamento: 1 sube, 0xFF baja
L_7CC9:
	push hl			;7cc9
	ld e,(ix+005h)		;7cca   ; +0x05 cuadros de esta nota (bajo)
	ld d,(ix+006h)		;7ccd   ; +0x06 cuadros de esta nota (alto)
	ld (ix+01ch),e		;7cd0   ; +0x1C portamento: cuadros (bajo)
	ld (ix+01dh),d		;7cd3   ; +0x1D portamento: cuadros (alto)
	or a			;7cd6
	sbc hl,de		;7cd7   ; mas recorrido que cuadros?
	pop hl			;7cd9
	jr nc,L_7CFB		;7cda
	ld (ix+015h),000h		;7cdc   ; +0x15 portamento de mas de un punto por cuadro
L_7CE0:
	ld (ix+016h),l		;7ce0   ; +0x16 portamento: recorrido (bajo)
	ld (ix+017h),h		;7ce3   ; +0x17 portamento: recorrido (alto)
	ld (ix+018h),e		;7ce6   ; +0x18 portamento: reparto (bajo)
	ld (ix+019h),d		;7ce9   ; +0x19 portamento: reparto (alto)
	srl h		;7cec   ; la mitad, redondeada
	rr l		;7cee
	jr nc,L_7CF3		;7cf0
	inc hl			;7cf2
L_7CF3:
	ld (ix+01ah),l		;7cf3   ; +0x1A portamento: resto (bajo)
	ld (ix+01bh),h		;7cf6   ; +0x1B portamento: resto (alto)
	pop de			;7cf9
	ret			;7cfa
L_7CFB:
	ld (ix+015h),001h		;7cfb   ; +0x15 portamento de mas de un punto por cuadro
	ex de,hl			;7cff
	jr L_7CE0		;7d00
marca_nota:		; Las marcas de una nota del portamento: + - # $
	ld a,(ix+010h)		;7d02   ; +0x10 octava
	ld (0c975h),a		;7d05   ; 0xC975 octava de esta nota
	xor a			;7d08
	ld (0c976h),a		;7d09   ; 0xC976 +1 sostenido, -1 bemol
	ld a,(de)			;7d0c
	inc de			;7d0d
	cp 02bh		;7d0e
	jp z,octava_mas		;7d10   ; octava_mas: Una octava mas para esta nota. Ninguna partitura la usa
	cp 02dh		;7d13
	jp z,octava_menos		;7d15   ; octava_menos: Una octava menos para esta nota. Ninguna partitura la usa
	cp 023h		;7d18
	jp z,orden_sostenido		;7d1a   ; orden_sostenido: `#`
	cp 024h		;7d1d
	jp z,orden_bemol		;7d1f   ; orden_bemol: `$`
	dec de			;7d22
	ret			;7d23
portamento:		; Un cuadro de portamento
	ld a,(ix+014h)		;7d24   ; +0x14 portamento: 1 sube, 0xFF baja
	or a			;7d27
	ret z			;7d28
	ld l,(ix+01ch)		;7d29   ; +0x1C portamento: cuadros (bajo)
	ld h,(ix+01dh)		;7d2c   ; +0x1D portamento: cuadros (alto)
	ld a,h			;7d2f
	or l			;7d30
	ret z			;7d31
	dec hl			;7d32
	ld (ix+01ch),l		;7d33   ; +0x1C portamento: cuadros (bajo)
	ld (ix+01dh),h		;7d36   ; +0x1D portamento: cuadros (alto)
	ld a,(ix+015h)		;7d39   ; +0x15 portamento de mas de un punto por cuadro
	or a			;7d3c
	jr nz,portamento_varios		;7d3d   ; mas de un punto por cuadro
	ld l,(ix+01ah)		;7d3f   ; +0x1A portamento: resto (bajo)
	ld h,(ix+01bh)		;7d42   ; +0x1B portamento: resto (alto)
	ld e,(ix+016h)		;7d45   ; +0x16 portamento: recorrido (bajo)
	ld d,(ix+017h)		;7d48   ; +0x17 portamento: recorrido (alto)
	add hl,de			;7d4b
	ld (ix+01ah),l		;7d4c   ; +0x1A portamento: resto (bajo)
	ld (ix+01bh),h		;7d4f   ; +0x1B portamento: resto (alto)
	ld e,(ix+018h)		;7d52   ; +0x18 portamento: reparto (bajo)
	ld d,(ix+019h)		;7d55   ; +0x19 portamento: reparto (alto)
	or a			;7d58
	sbc hl,de		;7d59   ; toca mover?
	ret c			;7d5b
	ld (ix+01ah),l		;7d5c   ; +0x1A portamento: resto (bajo)
	ld (ix+01bh),h		;7d5f   ; +0x1B portamento: resto (alto)
	jr resbala		;7d62   ; resbala: Un punto arriba o abajo
portamento_varios:		; Varios puntos en este cuadro
	call resbala		;7d64   ; resbala: Un punto arriba o abajo
	ld l,(ix+01ah)		;7d67   ; +0x1A portamento: resto (bajo)
	ld h,(ix+01bh)		;7d6a   ; +0x1B portamento: resto (alto)
	ld e,(ix+016h)		;7d6d   ; +0x16 portamento: recorrido (bajo)
	ld d,(ix+017h)		;7d70   ; +0x17 portamento: recorrido (alto)
	add hl,de			;7d73
	ld (ix+01ah),l		;7d74   ; +0x1A portamento: resto (bajo)
	ld (ix+01bh),h		;7d77   ; +0x1B portamento: resto (alto)
	ld e,(ix+018h)		;7d7a   ; +0x18 portamento: reparto (bajo)
	ld d,(ix+019h)		;7d7d   ; +0x19 portamento: reparto (alto)
	or a			;7d80
	sbc hl,de		;7d81
	jr c,portamento_varios		;7d83   ; portamento_varios: Varios puntos en este cuadro
	ld (ix+01ah),l		;7d85   ; +0x1A portamento: resto (bajo)
	ld (ix+01bh),h		;7d88   ; +0x1B portamento: resto (alto)
	ret			;7d8b
resbala:		; Un punto arriba o abajo
	ld l,(ix+012h)		;7d8c   ; +0x12 periodo (bajo)
	ld h,(ix+013h)		;7d8f   ; +0x13 periodo (alto)
	ld a,(ix+014h)		;7d92   ; +0x14 portamento: 1 sube, 0xFF baja
	cp 001h		;7d95
	jr nz,L_7D9C		;7d97
	inc hl			;7d99
	jr L_7D9D		;7d9a
L_7D9C:
	dec hl			;7d9c
L_7D9D:
	ld (ix+012h),l		;7d9d   ; +0x12 periodo (bajo)
	ld (ix+013h),h		;7da0   ; +0x13 periodo (alto)
	ld a,001h		;7da3
	ld (0c96fh),a		;7da5   ; 0xC96F hay que mandar el tono
	ret			;7da8
numero:		; El numero decimal que sigue en la partitura; acarreo si no hay
	call digito		;7da9   ; digito: Una cifra
	ret c			;7dac
	push bc			;7dad
L_7DAE:
	ld b,a			;7dae
	call digito		;7daf   ; digito: Una cifra
	jr c,L_7DBD		;7db2
	ld c,a			;7db4
	ld a,b			;7db5
	add a,a			;7db6   ; por 10
	add a,a			;7db7
	add a,b			;7db8
	add a,a			;7db9
	add a,c			;7dba
	jr L_7DAE		;7dbb
L_7DBD:
	ld a,b			;7dbd
	or a			;7dbe
	pop bc			;7dbf
	ret			;7dc0
digito:		; Una cifra; acarreo si no lo es
	ld a,(de)			;7dc1
	sub 030h		;7dc2   ; de letra a numero
	cp 00ah		;7dc4   ; pasa de 9?
	ccf			;7dc6
	ret c			;7dc7
	inc de			;7dc8   ; y a la letra siguiente
	ret			;7dc9

; ----------------------------------------------------------------------
; DATOS NOTAS: Letra y semitono: C 1, D 3, E 5, F 6, G 8, A 10, B 12 y R, 0xFF
;   0x7dca..0x7dda  (16 bytes)
DATA_NOTAS:
	defb 043h,001h	; 7dca
	defb 044h,003h	; 7dcc
	defb 045h,005h	; 7dce
	defb 046h,006h	; 7dd0
	defb 047h,008h	; 7dd2
	defb 041h,00ah	; 7dd4
	defb 042h,00ch	; 7dd6
	defb 052h,0ffh	; 7dd8

; ----------------------------------------------------------------------
; DATOS PERIODOS: El periodo del PSG de cada semitono en la octava 1, del 0
;   (do bemol) al 13 (si sostenido). El 1, el do, da 29,3 Hz: suena un si
;   bemol, dos semitonos por debajo de lo escrito
;   0x7dda..0x7df6  (28 bytes)
DATA_PERIODOS:
	defw 00fd2h,00eeeh,00e18h,00d4dh,00c8eh,00bdah,00b2fh	; 7dda
	defw 00a8fh,009f7h,00968h,008e1h,00861h,007e9h,00777h	; 7de8

; ======================================================================
; CODIGO 0x7df6..0x7e7b  (133 bytes)
; ======================================================================


manda_nota:		; Tono y mezclador; con periodo 0, silencio
	ld a,h			;7df6
	or l			;7df7
	jr z,cierra_canal		;7df8   ; cierra_canal: Y lo cierra
	call manda_tono		;7dfa   ; manda_tono: Periodo mas vibrato al canal
	call abre_canal		;7dfd   ; abre_canal: Abre el canal C en R#7
	ret			;7e00
manda_tono:		; Periodo mas vibrato al canal
	push af			;7e01
	push de			;7e02
	ld a,(ix+029h)		;7e03   ; +0x29 vibrato: profundidad
	or a			;7e06
	jr z,L_7E16		;7e07
	ld d,000h		;7e09   ; el vibrato, con signo
	ld a,(ix+01fh)		;7e0b   ; +0x1F vibrato: lo que se suma
	or a			;7e0e
	jp p,L_7E14		;7e0f
	ld d,0ffh		;7e12
L_7E14:
	ld e,a			;7e14
	add hl,de			;7e15
L_7E16:
	ld a,(0c974h)		;7e16   ; 0xC974 voz en curso (0 a 2)
	add a,a			;7e19   ; dos registros por canal
	ld e,l			;7e1a
	call 00093h		;7e1b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc a			;7e1e
	ld e,h			;7e1f
	call 00093h		;7e20   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7e23
	pop af			;7e24
	ret			;7e25
abre_canal:		; Abre el canal C en R#7
	push af			;7e26
	push de			;7e27
	call bit_canal		;7e28   ; bit_canal: E = el bit del canal en R#7, y el del ruido C si hay ruido
	ld a,e			;7e2b
	cpl			;7e2c
	ld e,a			;7e2d
	ld a,007h		;7e2e
	call 00096h		;7e30   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	and e			;7e33
	ld e,a			;7e34
	ld a,007h		;7e35
	call 00093h		;7e37   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7e3a
	pop af			;7e3b
	ret			;7e3c
cierra_canal:		; Y lo cierra
	push af			;7e3d
	push de			;7e3e
	call bit_canal		;7e3f   ; bit_canal: E = el bit del canal en R#7, y el del ruido C si hay ruido
	ld a,007h		;7e42
	call 00096h		;7e44   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	or e			;7e47
	ld e,a			;7e48
	ld a,007h		;7e49
	call 00093h		;7e4b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7e4e
	pop af			;7e4f
	ret			;7e50
bit_canal:		; E = el bit del canal en R#7, y el del ruido C si hay ruido
	ld a,c			;7e51
	ld e,001h		;7e52
	or a			;7e54
	ret z			;7e55
L_7E56:
	rlc e		;7e56   ; un bit por canal
	dec a			;7e58
	jr nz,L_7E56		;7e59
	ld a,(0c971h)		;7e5b   ; 0xC971 la N (ruido) quita el tono
	or a			;7e5e
	ret z			;7e5f
	set 5,e		;7e60   ; bit 5: el ruido C
	ret			;7e62
manda_volumen:		; El volumen de la ficha al canal
	push de			;7e63
	ld a,(ix+00fh)		;7e64   ; +0x0F volumen
	ld e,a			;7e67
	ld a,(0c974h)		;7e68   ; 0xC974 voz en curso (0 a 2)
	or 008h		;7e6b   ; R#8 a R#10
	call 00093h		;7e6d   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	pop de			;7e70
	ret			;7e71
manda_tono_1:		; El periodo de la ficha, al canal
	ld l,(ix+012h)		;7e72   ; +0x12 periodo (bajo)
	ld h,(ix+013h)		;7e75   ; +0x13 periodo (alto)
	jp manda_tono		;7e78   ; manda_tono: Periodo mas vibrato al canal

; ----------------------------------------------------------------------
; DATOS SOBRA: Ceros hasta el final del banco
;   0x7e7b..0x8000  (389 bytes)
DATA_SOBRA:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e7b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e9b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ebb  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7edb  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7efb  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f1b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f3b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f5b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f7b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f9b  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fbb  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fdb  ................................
	defb 000h,000h,000h,000h,000h	; 7ffb
