; ==========================================================================
; Decathlon - 16 KB, vistos dos veces en el volcado de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00000


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_05F6:	equ 0x005f6
L_0811:	equ 0x00811

; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x003B
;   0x0000..0x0004  (4 bytes)
DATA_cabecera:
	defb 041h,042h	; 0000
	defw 0003bh	; 0002  -> init

; ======================================================================
; CODIGO 0x0004..0x0006  (2 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE, RST E INTERRUPCION =====
; El cartucho ocupa la pagina 0 en lugar de la BIOS: los RST y la interrupcion 0x0038 son suyos y no llama a la BIOS nunca.
; ----------------------------------------------------------------------
reinicia:		; Segunda parte de la cabecera "AB". El `rst 0` y el `jp 0000` ejecutan 41 42 3B 00 (ld b,c / ld b,d / dec sp / nop) y llegan aqui
	jr $+55		;0004

; ----------------------------------------------------------------------
; DATOS h0006: Los otros dos bytes de la cabecera (STATEMENT ya es el `jr` de
;   0x0004)
;   0x0006..0x0008  (2 bytes)
DATA_h0006:
	defb 000h,000h	; 0006

; ======================================================================
; CODIGO 0x0008..0x000c  (4 bytes)
; ======================================================================


que_prueba:		; rst 08: A = la prueba en curso (0 = portada, 1 a 10 = las diez pruebas, en 0xE2F6)
	ld a,(0e2f6h)		;0008
	ret			;000b

; ----------------------------------------------------------------------
; DATOS h000C: Hueco hasta el rst siguiente
;   0x000c..0x0010  (4 bytes)
DATA_h000C:
	defb 000h,000h,000h,000h	; 000c

; ======================================================================
; CODIGO 0x0010..0x0017  (7 bytes)
; ======================================================================


palabra_de_prueba:		; rst 10: HL = la palabra que le toca a la prueba en la tabla HL
	rst 30h			;0010   ; A = byte bajo, HL + 1 vez la prueba
	add hl,bc			;0011   ; otra vez la prueba: las entradas son de dos bytes
	ld a,(hl)			;0012   ; byte bajo
	inc hl			;0013   ; pasa al byte alto
	ld h,(hl)			;0014   ; byte alto
	ld l,a			;0015   ; HL ya es la palabra
	ret			;0016

; ----------------------------------------------------------------------
; DATOS h0017: Hueco
;   0x0017..0x0018  (1 bytes)
DATA_h0017:
	defb 000h	; 0017

; ======================================================================
; CODIGO 0x0018..0x001d  (5 bytes)
; ======================================================================


estado_intento:		; rst 18: HL = 0xE032 y A = lo que hay: el estado del intento
	ld hl,0e032h		;0018   ; bit 0 hay intento, 1 marcas en el suelo, 2 objeto en el aire, 3 y 4 corre el 2 y el 1, 5 y 6 siguen en la prueba el 2 y el 1, 7 espera la salida
	ld a,(hl)			;001b   ; A = los bits del intento
	ret			;001c

; ----------------------------------------------------------------------
; DATOS h001D: Hueco
;   0x001d..0x0020  (3 bytes)
DATA_h001D:
	defb 000h,000h,000h	; 001d

; ======================================================================
; CODIGO 0x0020..0x0025  (5 bytes)
; ======================================================================


estado_salto:		; rst 20: HL = 0xE033 y A = lo que hay: el estado del salto o lanzamiento
	ld hl,0e033h		;0020   ; bit 2 boton soltado, 3 marca valida, 4 ya ha saltado o lanzado, 5 se suelta la pertiga, 6 el boton vale, 7 se sigue al objeto
	ld a,(hl)			;0023   ; A = los bits del salto
	ret			;0024

; ----------------------------------------------------------------------
; DATOS h0025: Hueco
;   0x0025..0x0028  (3 bytes)
DATA_h0025:
	defb 000h,000h,000h	; 0025

; ======================================================================
; CODIGO 0x0028..0x002e  (6 bytes)
; ======================================================================


tipo_prueba:		; rst 28: HL = 0xE034 y Z si la prueba es una carrera (bit 7 a cero)
	ld hl,0e034h		;0028
	bit 7,(hl)		;002b   ; bit 7: prueba de campo
	ret			;002d

; ----------------------------------------------------------------------
; DATOS h002E: Hueco
;   0x002e..0x0030  (2 bytes)
DATA_h002E:
	defb 000h,000h	; 002e

; ======================================================================
; CODIGO 0x0030..0x0036  (6 bytes)
; ======================================================================


byte_de_prueba:		; rst 30: A = el byte que le toca a la prueba en la tabla HL. BC = la prueba
	call bc_prueba		;0030
	add hl,bc			;0033   ; HL = tabla + prueba
	ld a,(hl)			;0034
	ret			;0035

; ----------------------------------------------------------------------
; DATOS h0036: Hueco
;   0x0036..0x0038  (2 bytes)
DATA_h0036:
	defb 000h,000h	; 0036

; ======================================================================
; CODIGO 0x0038..0x0082  (74 bytes)
; ======================================================================


interrupcion:		; Vector del modo 1
	jp int_cuadro		;0038
init:		; La BIOS llama aqui con el cartucho visto en 0x4000 (por eso el volcado son los 16 KB dos veces)
	di			;003b
	ld sp,0e3c0h		;003c   ; la pila, justo debajo de las variables de teclado
	call sonido_calla		;003f   ; calla los tres canales y pone a cero la RAM del sonido
	ld h,03fh		;0042   ; 63 vueltas de 256 mas la primera: los 16 KB de VRAM a cero
	xor a			;0044   ; dato 0, direccion 0 y cuenta 256
	ld d,a			;0045
	ld e,a			;0046
	ld b,a			;0047
	ld c,a			;0048
	call llena_vram		;0049   ; la primera tanda pone la direccion
L_004C:
	call repite_a		;004c
	dec h			;004f   ; otras 256
	jr nz,L_004C		;0050
	ld hl,DATA_registros_ini		;0052   ; seis registros del VDP: SCREEN 2 con sprites de 16x16
	call tres_registros		;0055   ; modo, color del fondo y direcciones de nombres
	call tres_registros		;0058   ; y las de sprites
	ld hl,0e000h		;005b   ; borra 0xE000-0xE3FF
	ld de,0e001h		;005e
	ld (hl),l			;0061   ; el cero del que tira el `ldir`
	ld bc,003ffh		;0062
	ldir		;0065   ; 1.024 bytes
	in a,(099h)		;0067   ; quita un aviso pendiente
L_0069:
	in a,(099h)		;0069   ; espera al principio de un cuadro
	rla			;006b   ; bit 7 del estado: ha empezado un cuadro
	jr nc,L_0069		;006c
	ld hl,00600h		;006e   ; cuanto cabe entre dos cuadros: a 60 Hz sobran mas de 256 vueltas y a 50 Hz menos
L_0071:
	dec hl			;0071   ; una vuelta de espera
	ld a,h			;0072
	or l			;0073
	jr z,L_007B		;0074   ; cero: se ha acabado la espera
	in a,(099h)		;0076   ; el aviso del cuadro siguiente
	rla			;0078   ; ha llegado antes el cuadro
	jr nc,L_0071		;0079
L_007B:
	ld a,h			;007b   ; H = 0 si el MSX va a 50 Hz
	ld (0e000h),a		;007c   ; 0xE000: 0 = 50 Hz, y entonces se hacen cinco cuadros de juego cada cuatro interrupciones (0x0224)
	jp portada		;007f

; ----------------------------------------------------------------------
; DATOS registros_ini: Registros del VDP al arrancar: 0, 1, 7, 2, 5 y 6
;   (valor, numero)
;   0x0082..0x008e  (12 bytes)
DATA_registros_ini:
	defb 000h,000h	; 0082
	defb 080h,001h	; 0084
	defb 000h,007h	; 0086
	defb 006h,002h	; 0088
	defb 036h,005h	; 008a
	defb 007h,006h	; 008c

; ======================================================================
; CODIGO 0x008e..0x01f0  (354 bytes)
; ======================================================================


portada:		; Prueba 0: la pantalla del titulo y los menus. Tambien vuelve aqui la practica al pasar de la decima
	ld bc,002c8h		;008e   ; 712 bytes: de 0xE02F a 0xE2F6
	call borra_variables		;0091
	call graficos		;0094   ; letras, tribuna y graficos comunes
	call atletas_portada		;0097   ; los dos atletas en su sitio
	call pantalla		;009a   ; cesped, calles y nombre de la prueba
	ld a,081h		;009d   ; bit 0 la tribuna se mueve, bit 7 el logotipo pasa
	ld (0e02fh),a		;009f
	ld hl,0e2b5h		;00a2   ; el logotipo empieza ya dentro de su recorrido
	ld (hl),048h		;00a5
	ld hl,0e035h		;00a7   ; 0xE035
	set 3,(hl)		;00aa   ; bit 3: modo menu
	ld hl,prueba_siguiente		;00ac   ; a donde se va al elegir: la prueba siguiente, o sea la 1
	ld (0e2f9h),hl		;00af
	ld (0e2fbh),hl		;00b2   ; las dos salidas llevan a la prueba siguiente
	ld hl,nada		;00b5   ; en la portada el bucle principal no hace nada propio (un `ret`)
	jp empieza		;00b8
empieza:		; HL = la rutina del bucle principal para esta prueba (0xE2F2). Entra en el bucle
	ld (0e2f2h),hl		;00bb
	ld sp,0e3c0h		;00be   ; pila limpia: aqui se entra desde cualquier sitio
	call prepara_tribuna		;00c1   ; prepara la tribuna
	call tribuna_a_vram		;00c4   ; y la manda a la pantalla
	call enciende		;00c7   ; enciende la imagen
bucle_principal:		; Lo que no cabe en la interrupcion: reglas de la prueba, relojes, menus y puntos
	ei			;00ca   ; entre vuelta y vuelta puede entrar el cuadro
	ld hl,(0e2f2h)		;00cb   ; la rutina de la prueba
	call salta_a_hl		;00ce   ; `call (hl)`
	call velocidad_tribuna		;00d1   ; a que velocidad pasa la tribuna
	call atiende_relojes		;00d4   ; relojes que han llegado a cero
	call menus		;00d7   ; RETURN, SELECT, 1 y 2
	call mira_salida		;00da   ; la salida del atleta
	call mira_fin_intento		;00dd   ; si se ha acabado el intento
	call descuenta_puntos		;00e0   ; baja los puntos en las carreras y mide la distancia en las demas
	call teclas_de_control		;00e3   ; pausa, STOP y descanso de la pantalla
	jr bucle_principal		;00e6
mira_fin_intento:		; Cuando nadie corre y ya se ha escrito el rotulo: intento siguiente, liston mas alto o prueba acabada
	rst 18h			;00e8
	bit 0,a		;00e9   ; bit 0: habia intento
	ret z			;00eb
	and 064h		;00ec   ; queda alguien corriendo o algo en el aire
	ret nz			;00ee
	ld a,(0e036h)		;00ef   ; MISSED o SCRATCH por escribir
	and 030h		;00f2   ; bits 4 y 5
	ret nz			;00f4
	res 0,(hl)		;00f5   ; el intento se da por cerrado
	rst 28h			;00f7   ; carreras: con una vez basta
	jr z,prueba_acabada		;00f8
	ld a,(0e2deh)		;00fa   ; turnos gastados (0xE2DE): seis, tres por jugador
	cp 005h		;00fd   ; el tercero del jugador 1
	ld hl,0e02eh		;00ff
	jr nz,L_010C		;0102
	bit 0,(hl)		;0104   ; ha pasado el liston
	jr nz,L_0116		;0106
	res 2,(hl)		;0108   ; fuera el jugador 1
	jr L_0116		;010a   ; ya no tiene mas intentos
L_010C:
	cp 006h		;010c   ; el tercero del jugador 2
	jr nz,L_0116		;010e
	bit 1,(hl)		;0110   ; ha pasado el liston
	jr nz,L_0116		;0112
	res 3,(hl)		;0114   ; fuera el jugador 2
L_0116:
	ld a,(hl)			;0116   ; quien sigue: bit 2 el jugador 1, bit 3 el 2
	and 00ch		;0117
	jr z,prueba_acabada		;0119   ; nadie: prueba acabada
	ld b,a			;011b
	ld a,(hl)			;011c   ; bits 0 y 1: quien ha pasado ya esta altura
	rla			;011d   ; se ponen a la altura de los bits 2 y 3
	rla			;011e
	xor b			;011f
	and 00ch		;0120
	jr nz,L_012F		;0122   ; a alguno de los que siguen le falta
	ld (0e2deh),a		;0124   ; todos la han pasado: los turnos vuelven a cero
	res 0,(hl)		;0127   ; nadie ha pasado la altura nueva
	res 1,(hl)		;0129
	ld hl,0e2d7h		;012b   ; sube el liston
	inc (hl)			;012e   ; y su numero sirve para la altura, los puntos y los dibujos
L_012F:
	ld a,006h		;012f   ; seis segundos y el intento siguiente
	ld (0e04ch),a		;0131   ; 0xE04C cuenta segundos
	ret			;0134
prueba_acabada:		; Fin de la prueba: a la siguiente en 8 segundos, o espera si es practica
	ld hl,0e035h		;0135
	set 0,(hl)		;0138   ; bit 0: prueba acabada
	ld a,(0e2f7h)		;013a   ; 0xE2F7: 0 competicion, otro valor practica
	and a			;013d   ; distinto de cero: practica
	jr nz,espera_practica		;013e
	rst 8			;0140
	cp 00ah		;0141   ; 1500 m es la ultima
	jr c,siguiente_en_8		;0143   ; no lo es
	set 4,(hl)		;0145   ; decatlon acabado: GAME OVER y espera a RETURN o SELECT
	ret			;0147
siguiente_en_8:		; Pone el reloj que pasa a la prueba siguiente
	ld a,008h		;0148
	ld (0e04bh),a		;014a
	ret			;014d
espera_practica:		; Practica: se queda hasta que se pulse RETURN o SELECT
	set 6,(hl)		;014e   ; el bit 6 no lo mira nadie
	ret			;0150

; ----------------------------------------------------------------------
; ===== CAMBIO DE PRUEBA =====
; ----------------------------------------------------------------------
prueba_siguiente:		; Pasa a la prueba siguiente. Se llega con la direccion guardada en 0xE2F9 o 0xE2FB
	ld hl,monta_prueba		;0151   ; desde ahora, "repetir" es repetir esta
	ld (0e2f9h),hl		;0154   ; 0xE2F9
	ld hl,0e2f6h		;0157   ; 0xE2F6
	inc (hl)			;015a   ; la siguiente
	ld a,(hl)			;015b
	cp 00bh		;015c   ; tras la decima
	jr c,monta_prueba		;015e
	ld (hl),000h		;0160   ; vuelta a la portada
	ld hl,0e02eh		;0162
	set 7,(hl)		;0165   ; bit 7 de 0xE02E: la portada pregunta directamente GAME OR PRACTICE
	jp portada		;0167
monta_prueba:		; Pone en marcha la prueba de 0xE2F6 con sus tres intentos
	call graficos		;016a
	xor a			;016d   ; el logotipo, en su primera postura
	call postura_logotipo		;016e
	call un_jugador		;0171   ; cuantos jugadores
	ld a,004h		;0174   ; bit 2: solo el jugador 1
	jr z,L_017A		;0176
	ld a,00ch		;0178   ; bits 2 y 3: los dos
L_017A:
	ld (0e02eh),a		;017a
monta_intento:		; Prepara un intento: decorado, atletas, tablas de puntos y ritmo de la prueba
	call decorado		;017d   ; lo que solo tiene esta prueba
	call pantalla		;0180   ; pantalla y rotulos
	ld hl,monta_intento		;0183   ; el intento siguiente vuelve aqui
	call turno		;0186   ; ATTEMPT y numero de jugador
	ld hl,02441h		;0189   ; puntos de partida, o lo que se suma
	rst 10h			;018c   ; la palabra de la prueba
	ld (0e2cah),hl		;018d   ; 0xE2CA: los puntos
	call coloca_atletas		;0190   ; los atletas, con su guion
	ld hl,02455h		;0193   ; puntos que se pierden por cuadro
	rst 10h			;0196   ; la segunda palabra
	ld (0e2bch),hl		;0197   ; 0xE2BC
	ld hl,02419h		;019a   ; cuanto cuesta avanzar
	rst 30h			;019d   ; el byte de la prueba
	ld (0e2c2h),a		;019e   ; 0xE2C2: divide la velocidad
	call rutina_bucle		;01a1   ; HL = la rutina del bucle principal
	jp empieza		;01a4   ; a jugar
prepara_tribuna:		; Monta en 0xE050 las seis filas de la tribuna con el desplazamiento de 0xE2BB
	ld hl,0e02fh		;01a7
	bit 6,(hl)		;01aa   ; bit 6: ya hay una lista sin enviar
	ret nz			;01ac
	push hl			;01ad
	ld a,(0e2bbh)		;01ae   ; 0xE2BB: desplazamiento, en puntos
	ld d,a			;01b1
	and 007h		;01b2   ; los puntos sueltos: cual de los ocho juegos de dibujos ya corridos
	inc a			;01b4   ; de 1 a 8 vueltas
	ld b,a			;01b5
	ld a,0e8h		;01b6
L_01B8:
	add a,018h		;01b8   ; 24 caracteres por juego
	djnz L_01B8		;01ba
	ld e,a			;01bc   ; E = el primer caracter
	ld a,d			;01bd   ; y las casillas enteras, de cuatro en cuatro
	rra			;01be
	rra			;01bf
	rra			;01c0
	and 003h		;01c1   ; 0 a 3
	ld c,a			;01c3
	ld hl,DATA_columnas_tribuna		;01c4   ; 0, 3, 2, 1: por donde se empieza la fila
	add hl,bc			;01c7   ; tabla de 0x01F0
	ld c,(hl)			;01c8
	ld hl,DATA_tribuna_nombres		;01c9   ; los siete nombres de cada fila
	add hl,bc			;01cc   ; HL = la primera fila, empezando por la columna que toca
	ld c,e			;01cd   ; C = el juego de dibujos
	ld de,0e050h		;01ce
	ld b,006h		;01d1   ; seis filas
L_01D3:
	push bc			;01d3
	ld a,008h		;01d4   ; ocho veces
L_01D6:
	ex af,af'			;01d6
	ld b,004h		;01d7   ; los mismos cuatro caracteres
	push hl			;01d9   ; vuelve a leer los mismos cuatro
L_01DA:
	ld a,(hl)			;01da
	inc hl			;01db
	add a,c			;01dc   ; el dibujo ya corrido
	ld (de),a			;01dd   ; al buffer
	inc de			;01de
	djnz L_01DA		;01df
	pop hl			;01e1   ; otra vez desde el principio
	ex af,af'			;01e2
	dec a			;01e3   ; ocho grupos de cuatro: 32 columnas
	jr nz,L_01D6		;01e4
	ld c,007h		;01e6
	add hl,bc			;01e8   ; la fila siguiente de la tabla
	pop bc			;01e9
	djnz L_01D3		;01ea   ; otra fila
	pop hl			;01ec
	set 6,(hl)		;01ed   ; lista para enviar
	ret			;01ef

; ----------------------------------------------------------------------
; DATOS columnas_tribuna: Por que columna empieza la tribuna segun los bits 3
;   y 4 del desplazamiento
;   0x01f0..0x01f4  (4 bytes)
DATA_columnas_tribuna:
	defb 000h,003h,002h,001h	; 01f0

; ======================================================================
; CODIGO 0x01f4..0x0268  (116 bytes)
; ======================================================================


int_cuadro:		; La interrupcion entera: guarda los registros, hace el cuadro y los deja como estaban
	push hl			;01f4   ; guarda los registros uno a uno
	push af			;01f5
	push bc			;01f6
	push de			;01f7
	ex af,af'			;01f8
	exx			;01f9   ; tambien los registros alternativos
	push af			;01fa
	push bc			;01fb
	push de			;01fc
	push hl			;01fd
	push ix		;01fe   ; y los indices
	push iy		;0200
	ld hl,0e2b9h		;0202   ; 0xE2B9: cuantas interrupciones hay sin atender
	inc (hl)			;0205
	ld a,(hl)			;0206
	dec a			;0207   ; si ya se estaba haciendo un cuadro, solo se apunta
	jr nz,L_0246		;0208   ; el cuadro de fuera los atendera
hace_cuadro:		; Un cuadro del juego. Se repite si han llegado mas interrupciones mientras tanto
	ld a,(0e034h)		;020a   ; carrera o prueba de campo: el bit 0 lo tienen salto de altura y pertiga
	rra			;020d
	jr c,L_0213		;020e   ; en esas dos no se dejan entrar interrupciones durante el cuadro
	in a,(099h)		;0210   ; borra el aviso del VDP
	ei			;0212   ; las demas pruebas dejan que entren
L_0213:
	call cuadro		;0213   ; la pantalla y los atletas
	call descuenta_relojes		;0216   ; los relojes
	call sonido_cuadro		;0219   ; el sonido
	ld hl,0e02fh		;021c
	res 1,(hl)		;021f   ; bit 1: de momento, el juego va con retraso
	ld a,(0e000h)		;0221   ; 60 Hz
	and a			;0224   ; distinto de cero: 60 Hz
	jr nz,L_0234		;0225   ; a 60 Hz no hay nada que compensar
	ld hl,0e001h		;0227   ; a 50 Hz
	inc (hl)			;022a
	ld a,(hl)			;022b
	cp 005h		;022c   ; el quinto cuadro de juego
	jr nz,L_0234		;022e
	ld (hl),000h		;0230   ; vuelve a contar
	jr hace_cuadro		;0232   ; y se hace otro en la misma interrupcion, que tambien cuenta: cinco por cada cuatro, 62,5 por segundo
L_0234:
	ld hl,0e2b9h		;0234   ; una interrupcion atendida
	dec (hl)			;0237
	jr nz,hace_cuadro		;0238   ; habian llegado mas
	ld hl,0e02fh		;023a
	set 1,(hl)		;023d   ; al dia: la tribuna se puede enviar
	di			;023f   ; sin interrupciones mientras lee las teclas
	call lee_entradas		;0240   ; lee teclado y mandos
	in a,(099h)		;0243
	ei			;0245   ; fuera del cuadro ya pueden entrar
L_0246:
	pop iy		;0246   ; devuelve todos los registros
	pop ix		;0248
	pop hl			;024a   ; el juego alternativo
	pop de			;024b
	pop bc			;024c
	pop af			;024d
	exx			;024e
	ex af,af'			;024f   ; y el de siempre
	pop de			;0250
	pop bc			;0251
	pop af			;0252
	pop hl			;0253
	ret			;0254
rutina_bucle:		; HL = la rutina del bucle principal de esta prueba (tabla 0x027C)
	ld hl,DATA_tabla_bucle		;0255
	call bc_prueba		;0258   ; BC = la prueba
	add hl,bc			;025b   ; dos bytes por prueba
	add hl,bc			;025c
	ld e,(hl)			;025d
	inc hl			;025e   ; la direccion de la rutina
	ld d,(hl)			;025f
	ex de,hl			;0260
no_hace_nada:		; 100, 400 y 1500 metros no tienen reglas propias
	ret			;0261
rutina_interrupcion:		; Salta a la rutina de la prueba que corre dentro de la interrupcion (tabla 0x0268)
	ld hl,DATA_tabla_interrupcion		;0262
	jp salta_segun_prueba		;0265   ; con la prueba como indice

; ----------------------------------------------------------------------
; DATOS tabla_interrupcion: Lo que hace la interrupcion en cada prueba, de la
;   0 a la 9 (la 10 es la primera entrada de la tabla siguiente)
;   0x0268..0x027c  (20 bytes)
DATA_tabla_interrupcion:
	defw 00261h	; 0268  -> no_hace_nada
	defw 00261h	; 026a  -> no_hace_nada
	defw 0043ch	; 026c  -> salta_boton
	defw 002b1h	; 026e  -> lanza_boton
	defw 0043ch	; 0270  -> salta_boton
	defw 00261h	; 0272  -> no_hace_nada
	defw 00520h	; 0274  -> vallas_boton
	defw 002b1h	; 0276  -> lanza_boton
	defw 0054fh	; 0278  -> pertiga_boton
	defw 002b1h	; 027a  -> lanza_boton

; ----------------------------------------------------------------------
; DATOS tabla_bucle: Lo que hace el bucle principal en cada prueba, de la 0 a
;   la 10
;   0x027c..0x0292  (22 bytes)
DATA_tabla_bucle:
	defw 00261h	; 027c  -> no_hace_nada
	defw 00261h	; 027e  -> no_hace_nada
	defw 00387h	; 0280  -> salta_bucle
	defw 00292h	; 0282  -> lanza_bucle
	defw 00387h	; 0284  -> salta_bucle
	defw 00261h	; 0286  -> no_hace_nada
	defw 004cah	; 0288  -> vallas_bucle
	defw 00292h	; 028a  -> lanza_bucle
	defw 00387h	; 028c  -> salta_bucle
	defw 00292h	; 028e  -> lanza_bucle
	defw 00261h	; 0290  -> no_hace_nada

; ======================================================================
; CODIGO 0x0292..0x0360  (206 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LANZAMIENTOS: PESO, DISCO Y JABALINA =====
; ----------------------------------------------------------------------
lanza_bucle:		; Bucle principal de los lanzamientos: el objeto no pasa de la columna 0xA6 y desde ahi se mueve el suelo
	ld b,01ch		;0292
	call en_marcha_y_saltado		;0294   ; en marcha y ya lanzado
	ret z			;0297   ; aun no hay nada volando
	ld a,(ix+066h)		;0298   ; X del objeto
	cp 0a6h		;029b   ; 0xA6
	ret c			;029d
	ld (ix+064h),000h		;029e   ; velocidad horizontal a cero
	ld (ix+063h),000h		;02a2   ; se queda en la columna 0xA6: lo que se mueve es la pista
	ret			;02a6
en_marcha_y_saltado:		; Z si no toca mirar nada: (0xE032 y B) = 0 o el atleta aun no ha saltado o lanzado
	rst 18h			;02a7   ; 0xE032
	and b			;02a8
	ret z			;02a9
	call atleta_del_turno		;02aa   ; IX = el atleta que tiene el turno
	inc hl			;02ad   ; 0xE033
	bit 4,(hl)		;02ae
	ret			;02b0   ; Z si aun no ha saltado
lanza_boton:		; Interrupcion de los lanzamientos: al pulsar el boton suelta el objeto con la velocidad que lleve
	call boton_y_para		;02b1   ; A distinto de cero: boton valido
	ret z			;02b4
	call ha_saltado		;02b5   ; vale y ya no hay marcha atras
	set 0,(ix+000h)		;02b8   ; bit 0: el atleta puede salirse por la izquierda
	ld hl,(0e2d1h)		;02bc   ; avance por cuadro, en 1/256 de punto
	ld de,0ff00h		;02bf   ; menos uno
	add hl,de			;02c2
	ld a,h			;02c3
	cp 003h		;02c4   ; y como mucho tres
	jr c,L_02CB		;02c6   ; cabe
	ld hl,00300h		;02c8
L_02CB:
	ld (ix+063h),l		;02cb   ; velocidad horizontal del objeto
	ld (ix+064h),h		;02ce
	rst 28h			;02d1
	res 5,(hl)		;02d2   ; bit 5 de 0xE034: el suelo ya no va a un octavo
	dec hl			;02d4
	set 7,(hl)		;02d5   ; 0xE033 bit 7: las marcas del suelo siguen al objeto
	dec hl			;02d7   ; bit 7: a partir de ahora la X de las marcas es la del objeto
	set 2,(hl)		;02d8   ; 0xE032 bits 2 y 1
	set 1,(hl)		;02da   ; bit 1: hay rayas en el suelo
	ld hl,0e02fh		;02dc
	set 0,(hl)		;02df   ; la tribuna se mueve
	ld a,(ix+006h)		;02e1   ; altura del atleta
	ld (ix+062h),a		;02e4   ; Y del objeto
	ld a,080h		;02e7   ; bit 7
	ld (0e2adh),a		;02e9   ; bit 7 del color: los sprites, 32 puntos a la izquierda para poder salir de la pantalla
	ld hl,00000h		;02ec   ; jabalina, peso y disco se ven volar arriba
	ld (0e2d3h),hl		;02ef
	ld (0e2d5h),hl		;02f2   ; borra los nombres de la jabalina en la mano: tres ceros
	ld bc,00008h		;02f5
	rst 8			;02f8   ; la prueba
	cp 003h		;02f9   ; peso
	ld hl,DATA_tiros		;02fb   ; ocho bytes por lanzamiento
	jr z,L_031C		;02fe   ; el peso usa los ocho primeros
L_0300:
	cp 007h		;0300   ; disco
	add hl,bc			;0302   ; los ocho del disco
	jr z,L_031C		;0303
	set 6,(ix+05ch)		;0305   ; jabalina: dos sprites
	add hl,bc			;0309   ; los ocho de la jabalina
	push hl			;030a
	ld hl,DATA_jabalina_vuelo		;030b   ; sus cinco posturas en el aire
	call copia_posturas		;030e   ; su cabecera
	ld hl,0e030h		;0311
	set 4,(hl)		;0314   ; bit 4 de 0xE030: rotulo de la jabalina
	pop hl			;0316
	ld a,015h		;0317   ; y el suelo pasa mas deprisa
	ld (0e2c2h),a		;0319   ; divisor 21 en vez de 44
L_031C:
	ld a,(hl)			;031c   ; gravedad
	ld (ix+05dh),a		;031d   ; ix+93
	inc hl			;0320
	ld a,(hl)			;0321
	ld (ix+05fh),a		;0322   ; velocidad vertical, byte bajo
	inc hl			;0325
	ld a,(hl)			;0326
	ld (ix+060h),a		;0327   ; y alto
	push hl			;032a   ; HL por dentro del tiro
	ld hl,02422h		;032b   ; la linea desde la que se mide
	rst 10h			;032e   ; la palabra de la prueba
	ld e,(ix+012h)		;032f
	ld d,(ix+013h)		;0332   ; lo recorrido
	and a			;0335
	sbc hl,de		;0336   ; lo que falta para la linea
	ld a,l			;0338
	pop hl			;0339
	inc hl			;033a
	sub (hl)			;033b   ; ajuste de cada lanzamiento
	add a,010h		;033c   ; mas 16
	neg		;033e   ; y cambiado de signo
	ld (0e2d0h),a		;0340   ; para dibujar el final del vuelo en su sitio
	inc hl			;0343
	ld a,(hl)			;0344   ; de la mano del atleta al objeto
	ld d,a			;0345
	ld e,000h		;0346   ; en 256avos
	push de			;0348   ; la suma se hace con la rutina de avanzar
	add a,(ix+00ah)		;0349   ; X del objeto
	ld (ix+066h),a		;034c   ; ix+66
	ex (sp),hl			;034f
	call suma_recorrido		;0350   ; lo recorrido se cuenta desde el objeto
	pop hl			;0353   ; HL, otra vez en el tiro
	call pone_duracion		;0354   ; cuadros de vuelo
	set 7,(ix+05ch)		;0357   ; bit 7: hay objeto
	inc hl			;035b
	ld a,(hl)			;035c   ; el octavo byte
	jp pone_postura		;035d   ; el atleta pasa a la postura de despues del tiro

; ----------------------------------------------------------------------
; DATOS tiros: Peso, disco y jabalina: gravedad, velocidad vertical (2),
;   ajuste, separacion de la mano, cuadros de vuelo, 1 = 256 mas y postura
;   final
;   0x0360..0x0378  (24 bytes)
DATA_tiros:
	defb 00ah,018h,0feh,000h,01ch,073h,000h,00ch	; 0360  .....s..
	defb 001h,089h,0ffh,00ch,030h,034h,001h,011h	; 0368  ....04..
	defb 002h,015h,0ffh,000h,018h,004h,001h,014h	; 0370  ........

; ----------------------------------------------------------------------
; DATOS jabalina_vuelo: Cinco posturas: cuantas, donde estan y en que cuadro
;   entra cada una
;   0x0378..0x037d  (5 bytes)
DATA_jabalina_vuelo:
	defb 005h	; 0378
	defw 0037dh,00382h	; 0379  -> DATA_jabalina_posturas DATA_jabalina_cuadros

; ----------------------------------------------------------------------
; DATOS jabalina_posturas: Los dibujos de la jabalina, de caer a subir
;   0x037d..0x0382  (5 bytes)
DATA_jabalina_posturas:
	defb 004h,003h,002h,001h,000h	; 037d

; ----------------------------------------------------------------------
; DATOS jabalina_cuadros: Cuadros que faltan para clavarse cuando cambia de
;   dibujo
;   0x0382..0x0387  (5 bytes)
DATA_jabalina_cuadros:
	defb 0e6h,0b8h,087h,05ch,02eh	; 0382

; ======================================================================
; CODIGO 0x0387..0x0435  (174 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== SALTOS: LONGITUD, ALTURA Y PERTIGA =====
; ----------------------------------------------------------------------
salta_bucle:		; Bucle principal de los saltos: mira si se pasa el liston y elige la postura
	ld b,078h		;0387
	call en_marcha_y_saltado		;0389   ; en marcha y ya ha saltado
	ret z			;038c
	bit 5,(ix+000h)		;038d   ; el atleta esta en el aire
	ret nz			;0391
	rst 8			;0392   ; la prueba
	cp 002h		;0393   ; longitud: no hay liston
	jr z,postura_en_el_aire		;0395   ; longitud: directamente a la postura
	cp 008h		;0397   ; pertiga
	ld d,008h		;0399   ; altura: postura 8, X 0x84, Y 0x4D
	ld bc,0844dh		;039b
	jr nz,L_03C6		;039e
	ld d,00ah		;03a0   ; pertiga: postura 10, X 0x60, Y 0x3B
	ld bc,0603bh		;03a2
	bit 5,(ix+050h)		;03a5   ; el liston ya esta en su sitio
	jr z,L_03C6		;03a9   ; el liston aun viene de camino
	ld a,(0e2bah)		;03ab   ; 0xE2BA: por donde va la pertiga
	and a			;03ae
	jr nz,L_03C6		;03af   ; ya esta subiendo
	ld hl,0e031h		;03b1   ; borra el atleta corriendo con la pertiga
	set 5,(hl)		;03b4   ; bit 5: la pertiga clavada
	call sin_mando		;03b6   ; los mandos de carrera dejan de contar
	ld a,003h		;03b9   ; bits 0 y 1 de 0xE039
	ld (0e039h),a		;03bb   ; la carrera y la bajada, acabadas
	ld a,00ah		;03be   ; bits 1 y 3 de 0xE2C3
	ld (0e2c3h),a		;03c0   ; el suelo se para
	jp pertiga_paso		;03c3   ; primera postura colgado de la pertiga
L_03C6:
	ld a,(ix+01bh)		;03c6
	cp d			;03c9   ; la postura que toca sobre el liston
	jr nz,L_03D2		;03ca
	ld a,(ix+00ah)		;03cc   ; la X
	cp b			;03cf   ; ha caido antes de llegar: nulo
	jr c,derriba		;03d0
L_03D2:
	bit 3,(ix+000h)		;03d2   ; bit 3: ya se ha mirado
	jr nz,postura_en_el_aire		;03d6
	ld a,(ix+00ah)		;03d8
	cp b			;03db   ; todavia no ha llegado al liston
	jr c,postura_en_el_aire		;03dc
	set 3,(ix+000h)		;03de   ; desde aqui ya esta decidido
	ld a,(0e2d7h)		;03e2   ; 0xE2D7: el liston, de 0 en adelante
	ld e,a			;03e5   ; E, para la tabla
	sub c			;03e6   ; cada altura, un punto mas arriba en la pantalla
	add a,(ix+006h)		;03e7   ; Y del atleta: si no cabe por encima
	jr c,derriba		;03ea   ; nulo
	rst 8			;03ec
	cp 004h		;03ed
	jr nz,L_0401		;03ef   ; la pertiga no pide velocidad
	ld d,000h		;03f1
	ld hl,DATA_altura_velocidad		;03f3   ; en altura hace falta ademas haber llegado corriendo
	add hl,de			;03f6
	ld a,(ix+010h)		;03f7   ; la velocidad con la que ha saltado
	cp (hl)			;03fa   ; la velocidad minima de esta altura
	jr c,derriba		;03fb
	ld a,007h		;03fd   ; la postura de pasar el liston
	jr L_0403		;03ff
L_0401:
	ld a,009h		;0401   ; la de la pertiga
L_0403:
	sub (ix+01bh)		;0403
	jr nz,derriba		;0406   ; si no es la que toca, nulo
postura_en_el_aire:		; Cambia a la postura que toca y coloca los sprites segun ella
	call cambia_postura		;0408   ; Z si ya la tenia
	ret z			;040b
	ld a,b			;040c   ; bit 7: es una postura colgado de la pertiga
	and a			;040d
	ret p			;040e
	sub 087h		;040f
	inc a			;0411   ; desplazamiento de los sprites
	ld (0e2d6h),a		;0412   ; 0xE2D6
	ret			;0415
derriba:		; El liston cae: sonido y nulo
	rst 20h			;0416
	bit 3,a		;0417   ; bit 3: aun era valido
	ret z			;0419
	dec hl			;041a   ; 0xE031
	dec hl			;041b
	set 3,(hl)		;041c   ; bit 3: borrar el liston
	ld a,008h		;041e
	ld (0e2feh),a		;0420   ; sonido 7
nulo:		; Marca el intento como no valido y pide MISSED
	rst 20h			;0423
	res 3,(hl)		;0424
	ld hl,0e036h		;0426   ; 0xE036
	bit 6,(ix+000h)		;0429
	jr z,L_0432		;042d
	set 5,(hl)		;042f   ; jugador 2
	ret z			;0431   ; nunca se cumple: sigue y marca tambien al jugador 1. No se nota, los dos bits escriben lo mismo
L_0432:
	set 4,(hl)		;0432   ; jugador 1
	ret			;0434

; ----------------------------------------------------------------------
; DATOS altura_velocidad: Velocidad minima al saltar para cada altura. La
;   maxima posible es 0x7E: con 0x7F, 2,40 m no se pasa nunca
;   0x0435..0x043c  (7 bytes)
DATA_altura_velocidad:
	defb 046h,052h,05ah,062h,067h,06ah,07fh	; 0435

; ======================================================================
; CODIGO 0x043c..0x04a4  (104 bytes)
; ======================================================================


salta_boton:		; Interrupcion de longitud y altura: al pulsar el boton, salta
	call boton_y_para		;043c
	ret z			;043f   ; sin boton no hay salto
	call ha_saltado		;0440   ; 0xE033: vale y ya ha saltado
	set 3,(hl)		;0443   ; hasta que se demuestre lo contrario, vale
	ld bc,00008h		;0445
	ld hl,DATA_saltos		;0448   ; los datos de la altura
	rst 8			;044b
	cp 004h		;044c   ; salto de altura
	jr z,arranca_salto		;044e
	add hl,bc			;0450   ; longitud: los ocho bytes siguientes
	ld de,(0e2d1h)		;0451   ; avance por cuadro
	ld a,d			;0455
	cp 003h		;0456   ; como mucho 3
	jr c,L_045D		;0458
	ld de,00300h		;045a
L_045D:
	ld (ix+007h),e		;045d   ; velocidad horizontal: la de la carrera
	ld (ix+008h),d		;0460
	set 1,(ix+01fh)		;0463   ; bit 1: el dibujo no cambia solo
arranca_salto:		; Copia los datos del salto de la tabla HL: ritmo, gravedad, duracion, velocidad vertical y posturas
	ld a,(ix+01bh)		;0467   ; la postura de ahora
	ld (0e296h),a		;046a   ; se guarda aparte, para saber si cambia
	ld a,(hl)			;046d
	ld (0e2c2h),a		;046e   ; cuanto divide la velocidad de aqui en adelante
	inc hl			;0471
	ld a,(hl)			;0472   ; el siguiente
	ld (ix+001h),a		;0473   ; gravedad
	call pone_duracion		;0476   ; duracion
	inc hl			;0479   ; la velocidad de despegue
	ld e,(hl)			;047a
	inc hl			;047b
	ld d,(hl)			;047c
	ld (ix+003h),e		;047d   ; velocidad vertical
	ld (ix+004h),d		;0480
	inc hl			;0483   ; donde estan sus posturas
	ld e,(hl)			;0484
	inc hl			;0485
	ld d,(hl)			;0486
	ex de,hl			;0487   ; las posturas
copia_posturas:		; Copia la cabecera de cinco bytes de una lista de posturas a 0xE2C4
	ld de,0e2c4h		;0488
	ld bc,00005h		;048b
	ldir		;048e   ; cinco bytes: cuantas, que y cuando
	jr L_049E		;0490
pone_duracion:		; Cuadros de vuelo (0xE2B1) y las marcas de 0xE039: con el segundo byte a 1, 256 cuadros mas
	inc hl			;0492
	ld a,(hl)			;0493
	ld (0e2b1h),a		;0494   ; 0xE2B1
	inc hl			;0497
	ld a,(hl)			;0498
	and a			;0499
	ld a,00eh		;049a
	jr nz,L_04A0		;049c   ; bits 1, 2 y 3
L_049E:
	ld a,006h		;049e   ; bits 1 y 2
L_04A0:
	ld (0e039h),a		;04a0   ; 0xE039
	ret			;04a3

; ----------------------------------------------------------------------
; DATOS saltos: Altura y longitud: ritmo, gravedad, cuadros en el aire, 1 =
;   256 mas, velocidad vertical y posturas
;   0x04a4..0x04b4  (16 bytes)
DATA_saltos:
	defb 0b0h,00dh,039h,000h	; 04a4
	defw 0fe60h,004b9h	; 04a8  -> 0xfe60 DATA_posturas_altura
	defw 00d28h,00032h	; 04ac
	defw 0febbh,004b4h	; 04b0  -> 0xfebb DATA_posturas_longitud

; ----------------------------------------------------------------------
; DATOS posturas_longitud: Tres posturas en el salto de longitud
;   0x04b4..0x04b9  (5 bytes)
DATA_posturas_longitud:
	defb 003h	; 04b4
	defw 004beh,004c4h	; 04b5  -> DATA_posturas_longitud_n DATA_posturas_longitud_t

; ----------------------------------------------------------------------
; DATOS posturas_altura: Tres posturas en el salto de altura
;   0x04b9..0x04be  (5 bytes)
DATA_posturas_altura:
	defb 003h	; 04b9
	defw 004c1h,004c7h	; 04ba  -> DATA_posturas_altura_n DATA_posturas_altura_t

; ----------------------------------------------------------------------
; DATOS posturas_longitud_n: Que postura
;   0x04be..0x04c1  (3 bytes)
DATA_posturas_longitud_n:
	defb 005h,004h,003h	; 04be

; ----------------------------------------------------------------------
; DATOS posturas_altura_n: Que postura: el bit 7 dice que mueve los sprites
;   0x04c1..0x04c4  (3 bytes)
DATA_posturas_altura_n:
	defb 088h,087h,006h	; 04c1

; ----------------------------------------------------------------------
; DATOS posturas_longitud_t: En que cuadro
;   0x04c4..0x04c7  (3 bytes)
DATA_posturas_longitud_t:
	defb 019h,00ch,004h	; 04c4

; ----------------------------------------------------------------------
; DATOS posturas_altura_t: En que cuadro
;   0x04c7..0x04ca  (3 bytes)
DATA_posturas_altura_t:
	defb 038h,028h,010h	; 04c7

; ======================================================================
; CODIGO 0x04ca..0x065b  (401 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== 110 METROS VALLAS =====
; ----------------------------------------------------------------------
vallas_bucle:		; Bucle principal de las vallas: mira si los atletas tropiezan
	ld hl,0e046h		;04ca   ; 0xE046: cuadros sin poder correr del jugador 1
	ld c,000h		;04cd
	ld ix,0e180h		;04cf
	call mira_valla		;04d3
	ld hl,0e047h		;04d6   ; 0xE047: los del jugador 2
	ld c,000h		;04d9
	ld ix,0e1f0h		;04db
	call un_jugador		;04df   ; con un jugador, el atleta 2 salta solo
	jr z,ordenador_salta		;04e2
mira_valla:		; Tropiezo: la valla esta a menos de 24 puntos y el atleta no va por el aire
	bit 7,(ix+05eh)		;04e4   ; bit 7: hay valla
	ret z			;04e8   ; en esta calle no hay valla
	ld a,(ix+05dh)		;04e9   ; X de la valla
	sub (ix+00ah)		;04ec   ; menos la del atleta
	cp 018h		;04ef   ; lejos
	jr nc,valla_lejos		;04f1
	bit 2,(ix+05eh)		;04f3   ; bit 2: esta valla ya se ha mirado
	ret nz			;04f7
	ld a,(ix+01bh)		;04f8   ; postura 11: saltando la valla
	cp 00bh		;04fb   ; la va a pasar bien
	ret z			;04fd
	set 2,(ix+05eh)		;04fe   ; solo se mira una vez
	ld (hl),028h		;0502   ; 40 cuadros sin poder acelerar
	set 3,(ix+05eh)		;0504   ; bit 3: la valla cae
	ret			;0508
valla_lejos:		; Lista para mirar la valla siguiente
	res 2,(ix+05eh)		;0509   ; bit 2
	ret			;050d
ordenador_salta:		; El rival del ordenador salta cuando tiene la valla a menos de 40 puntos
	ld a,(ix+05dh)		;050e   ; X de la valla
	sub (ix+00ah)		;0511   ; lo que falta
	cp 028h		;0514   ; 40 puntos
	ret nc			;0516
	ld a,00bh		;0517   ; postura de salto
	cp (ix+01bh)		;0519   ; ya estaba saltando
	ret z			;051c
	jp pone_postura		;051d   ; salta
vallas_boton:		; Interrupcion de las vallas: boton de cada jugador
	ld a,(0e048h)		;0520   ; 60 cuadros entre salto y salto
	and a			;0523   ; aun no han pasado
	jr nz,L_0531		;0524
	call boton_1		;0526   ; boton del jugador 1
	jr z,L_0531		;0529   ; no lo ha pulsado
	ld hl,0e046h		;052b
	call salta_valla		;052e
L_0531:
	ld a,(0e049h)		;0531   ; lo mismo para el jugador 2
	and a			;0534
	ret nz			;0535   ; el del 2 tampoco puede
	call boton_2		;0536
	ret z			;0539   ; no lo ha pulsado
	ld hl,0e047h		;053a
salta_valla:		; Pone la postura de salto. HL = 0xE046 o 0xE047
	ld (hl),005h		;053d   ; cinco cuadros sin acelerar
	inc hl			;053f   ; del contador de castigo al de espera entre saltos
	inc hl			;0540
	ld (hl),03ch		;0541   ; y 60 sin poder saltar otra vez (0xE048 o 0xE049)
	ld a,00bh		;0543   ; postura 11
	jp pone_postura		;0545

; ----------------------------------------------------------------------
; ===== PERTIGA: EL BOTON =====
; ----------------------------------------------------------------------
boton_suelto:		; Sin boton: si la pertiga ya esta en marcha, se podra soltar
	rst 20h			;0548
	bit 4,(hl)		;0549   ; aun no ha empezado
	ret z			;054b
	set 2,(hl)		;054c   ; bit 2: el boton se ha soltado
	ret			;054e
pertiga_boton:		; Interrupcion de la pertiga: el primer boton la clava y el segundo la suelta
	call turno_de		;054f
	jr nc,L_055B		;0552   ; turno del jugador 2
	call boton_1		;0554
	jr z,boton_suelto		;0557   ; no lo pulsa
	jr L_0560		;0559
L_055B:
	call boton_2		;055b   ; lo mismo con su mando
	jr z,boton_suelto		;055e
L_0560:
	call marca_hecho		;0560   ; deja de correr
	set 6,(hl)		;0563   ; el boton sigue valiendo
	ld a,(0e2bah)		;0565   ; por donde va la pertiga
	and a			;0568
	jr z,clava_pertiga		;0569   ; aun no la ha clavado
	cp 009h		;056b   ; antes del noveno paso no se puede soltar
	ret c			;056d   ; aun no
	bit 2,(hl)		;056e   ; hace falta haber levantado el boton
	ret z			;0570   ; no lo habia soltado
	set 5,(hl)		;0571   ; bit 5: que la suelte
	ret			;0573
clava_pertiga:		; Baja la pertiga y corre con ella hasta el cajetin
	ld hl,0e039h		;0574
	set 1,(hl)		;0577   ; bit 1: se acaba la carrera
	bit 7,(hl)		;0579   ; ya estaba bajada
	ret nz			;057b
	set 7,(hl)		;057c   ; bit 7: ahora se pierde el doble de velocidad por cuadro
	ld hl,0e031h		;057e
	set 6,(hl)		;0581   ; bit 6: dibuja la pertiga al frente
	ld a,017h		;0583   ; postura 23: corre con la pertiga bajada
	ld (0e296h),a		;0585
	jp pone_postura		;0588   ; y empieza a correr con ella
cambia_postura:		; Pone la postura de 0xE296 si no es la que ya tenia
	ld a,(0e296h)		;058b
	ld b,a			;058e
	and 07fh		;058f   ; sin el bit 7
	cp (ix+01dh)		;0591   ; la ultima pedida
	ret z			;0594   ; ya esta en ella
	res 1,(ix+01fh)		;0595   ; y vuelve a cambiar de dibujo
pone_postura:		; Empieza la postura A
	set 0,(ix+01fh)		;0599   ; bit 0: desde el primer dibujo
	ld (ix+01dh),a		;059d   ; la que se ha pedido
	set 5,(ix+01fh)		;05a0   ; bit 5: hay una esperando
	ld (ix+01eh),000h		;05a4   ; sin esperar al dibujo de ahora
	ret			;05a8

; ----------------------------------------------------------------------
; ===== LA SALIDA =====
; ----------------------------------------------------------------------
cuenta_atras:		; READY, SET y GO en las carreras. Lo llama el reloj 0xE044
	ld hl,0e031h		;05a9
	set 2,(hl)		;05ac   ; bit 2: escribir la palabra que toca
	ld hl,0e2b3h		;05ae   ; 0xE2B3: por que palabra va
	inc (hl)			;05b1   ; 1, 2, 3 o 4
	ld a,(hl)			;05b2
	cp 004h		;05b3   ; la cuarta es el rotulo en blanco
	ret z			;05b5
	cp 003h		;05b6   ; GO
	ld a,03ch		;05b8   ; un segundo entre palabra y palabra
	jr nz,L_05BE		;05ba
	ld a,01eh		;05bc   ; medio, y se borra GO
L_05BE:
	ld (0e044h),a		;05be   ; 0xE044: cuadros hasta la siguiente
	ret nz			;05c1   ; READY y SET: a esperar
	ld a,006h		;05c2   ; el disparo de salida: sonido 5
	ld (0e2feh),a		;05c4   ; sonido pedido 6
	rst 28h			;05c7
	ld b,(hl)			;05c8   ; B = el tipo de la prueba
	jr sale_todos		;05c9   ; a correr
mira_salida:		; Pruebas de campo: el intento empieza cuando el jugador mueve el mando
	rst 18h			;05cb
	rla			;05cc   ; bit 7: se espera la salida
	ret nc			;05cd   ; no se espera a nadie
	rst 28h			;05ce
	ld b,(hl)			;05cf
	jr nz,turno_mando		;05d0   ; el campo va por turnos
	call mando_1		;05d2   ; si alguna carrera esperase asi, valdria cualquiera de los dos
	call un_jugador		;05d5   ; un jugador
	ret z			;05d8   ; un solo jugador
mando_2:		; El mando del jugador 2
	ld a,(0e3c2h)		;05d9
	and 00fh		;05dc   ; cualquier direccion
	ret z			;05de   ; no se mueve
	jr sale_uno		;05df
turno_mando:		; El mando del que tiene el turno
	call turno_de		;05e1
	jr nc,mando_2		;05e4
mando_1:		; El mando del jugador 1
	ld a,(0e3c1h)		;05e6
	and 00fh		;05e9   ; los cuatro sentidos
	ret z			;05eb
sale_uno:		; Sale solo el atleta del turno
	ld de,05110h		;05ec   ; jugador 1: crono y carrera
	call turno_de		;05ef   ; mira de quien es el turno
	jr c,$+4		;05f2
	ld de,02920h		;05f4   ; jugador 2
	bit 7,b		;05f7   ; siempre en las pruebas de campo
	jr nz,echa_a_andar		;05f9
sale_todos:		; Salen los dos a la vez
	ld de,07930h		;05fb   ; crono y carrera de los dos
echa_a_andar:		; Marca quien corre, da la velocidad inicial y pone el reloj en marcha
	rst 18h			;05fe
	and 07fh		;05ff   ; ya no se espera la salida
	or d			;0601
	ld (hl),a			;0602   ; y se queda lo que hubiera
	ld a,00ah		;0603   ; velocidad inicial 10
	ld (0e190h),a		;0605
	ld (0e200h),a		;0608   ; los dos
	bit 6,b		;060b   ; marcas en el suelo
	jr z,L_0611		;060d   ; siempre: todas las pruebas llevan rayas
	set 1,(hl)		;060f
L_0611:
	ld hl,0e02eh		;0611
	set 5,(hl)		;0614   ; bit 5 de 0xE02E
	bit 2,b		;0616   ; peso y disco: se gira en el sitio
	jr nz,L_061D		;0618   ; no se avanza por la pista
	inc hl			;061a
	set 0,(hl)		;061b   ; bit 0 de 0xE02F: la tribuna pasa
L_061D:
	ld hl,0e038h		;061d
	ld a,(hl)			;0620
	or e			;0621   ; E: quien cuenta velocidad y quien crono
	ld (hl),a			;0622   ; 0xE038
	bit 7,b		;0623   ; las carreras llevan crono
	jr nz,L_0630		;0625
	ld a,001h		;0627   ; la primera decima
	ld (0e043h),a		;0629   ; 0xE043: un cuadro
	set 6,(hl)		;062c   ; crono del jugador 1
	set 7,(hl)		;062e   ; y del 2
L_0630:
	bit 4,b		;0630   ; vallas, peso, disco y pertiga
	jr z,L_0637		;0632   ; las cuatro que no dejan pulsar desde el principio
	rst 20h			;0634
	set 6,(hl)		;0635   ; en las demas el boton vale desde el principio
L_0637:
	push bc			;0637   ; el tipo, para luego
	ld hl,DATA_postura_salida		;0638   ; la postura de salida de cada prueba
	rst 30h			;063b
	pop bc			;063c
	push af			;063d   ; la postura, para los dos
	ld ix,0e180h		;063e   ; jugador 1
	call sale_atleta		;0642
	pop af			;0645
	ld ix,0e1f0h		;0646   ; jugador 2
	call sale_atleta		;064a
pinta_cronos:		; Escribe los cronos o los borra segun 0xE2B2
	ld a,(0e2b2h)		;064d   ; bits 0 y 1
	rra			;0650   ; bit 0: el del jugador 1
	push af			;0651
	call c,crono_final_1		;0652   ; el del 1
	pop af			;0655
	rra			;0656   ; bit 1: el del 2
	call c,crono_final_2		;0657   ; el del 2
	ret			;065a

; ----------------------------------------------------------------------
; DATOS postura_salida: Con que postura arranca cada prueba, de la portada a
;   los 1500 m
;   0x065b..0x0666  (11 bytes)
DATA_postura_salida:
	defb 001h,001h,001h,00dh,001h,001h,001h,010h,016h,013h,001h	; 065b  ...........

; ======================================================================
; CODIGO 0x0666..0x08f5  (655 bytes)
; ======================================================================


sale_atleta:		; Le pone la postura A al atleta IX
	bit 4,b		;0666   ; vallas, peso, disco y pertiga: el paso va por tiempo
	jr nz,L_066E		;0668
	res 1,(ix+000h)		;066a   ; en las demas, por distancia: un dibujo cada ocho puntos de suelo
L_066E:
	jp pone_postura		;066e

; ----------------------------------------------------------------------
; ===== LO QUE HACE CADA CUADRO =====
; ----------------------------------------------------------------------
cuadro:		; Pantalla y movimiento. Los cuadros pares son cortos y los impares hacen lo que da menos prisa
	ld a,(0e3c0h)		;0671
	rra			;0674   ; el contador de cuadros del segundo: par o impar
	jr c,cuadro_impar		;0675
	ld a,004h		;0677   ; par: la tribuna solo si iba retrasada
	call mueve_tribuna		;0679   ; solo la manda si se quedo pendiente
	call atleta_2_a_vram		;067c   ; atleta 2 a la VRAM
	call pinta_pendiente		;067f   ; marcas, liston y rotulos pendientes
	call pinta_vallas		;0682   ; vallas o el objeto lanzado
	call atleta_1_a_vram		;0685   ; atleta 1 a la VRAM
	call rutina_interrupcion		;0688   ; las reglas de la prueba que van con el cuadro
	call prepara_tribuna		;068b   ; la tribuna siguiente
	jr resto_cuadro		;068e   ; el resto es comun
cuadro_impar:		; Lo que solo se hace un cuadro si y otro no
	ld a,0ffh		;0690
	call mueve_tribuna		;0692   ; impar: la tribuna siempre
	call atleta_2_a_vram		;0695
	call pinta_pendiente		;0698
	call pinta_vallas		;069b
	call atleta_1_a_vram		;069e
	call mensajes		;06a1   ; mensajes
	call puntuaciones		;06a4   ; puntos
	call pinta_0xE031		;06a7   ; pertiga, salida y colchoneta
	call logotipo		;06aa   ; el logotipo de la portada
	call rival		;06ad   ; el rival del ordenador mueve su mando
resto_cuadro:		; Lo comun a los dos
	call cronos_y_barras		;06b0   ; cronos y barras de velocidad
	call mueve_centesimas		;06b3   ; las centesimas del crono
	call avanza		;06b6   ; avanzan los atletas
	call reloj_vuelo		;06b9   ; el reloj del vuelo
	call atletas		;06bc   ; posturas de los atletas
	call marcas		;06bf   ; las marcas del suelo que van llegando
	call rayas		;06c2   ; y donde se dibujan
	call vallas_y_objeto		;06c5   ; las vallas o el vuelo del objeto
	rst 18h			;06c8
	and 07ch		;06c9   ; alguien sigue en marcha
	jr z,L_06D1		;06cb
	ld hl,0e2afh		;06cd   ; 0xE2AF: cuadros que el bucle principal tiene que descontar de los puntos
	inc (hl)			;06d0   ; uno mas
L_06D1:
	call liston		;06d1   ; el liston, si ya se ve
	call lee_carrera		;06d4   ; las barras de velocidad
	call pide_sonido		;06d7   ; lanza el sonido pedido
	jp carteles		;06da   ; los carteles de los metros
rival:		; Con un solo jugador, el atleta 2 lo lleva el ordenador en las carreras
	rst 28h			;06dd
	ret nz			;06de   ; prueba de campo
	call un_jugador		;06df
	ret nz			;06e2   ; hay dos jugadores
	ld hl,023ffh		;06e3   ; la velocidad a la que quiere ir en esta prueba
	rst 30h			;06e6   ; A = lo que quiere
	ld c,a			;06e7
	ld a,(0e200h)		;06e8
	and a			;06eb   ; parado: aun no han dado la salida
	ret z			;06ec   ; aun no se ha movido
	ld b,a			;06ed
	ld hl,0e2b8h		;06ee   ; 0xE2B8: su velocidad de ahora
	ld a,(hl)			;06f1
	cp c			;06f2   ; mas que la de crucero
	jr nc,L_06F8		;06f3   ; ya la tiene
	add a,004h		;06f5   ; cuatro mas por vuelta hasta llegar
	ld (hl),a			;06f7   ; 0xE2B8 no baja: solo decide cuanto acelera al principio
L_06F8:
	cp b			;06f8   ; contra la de verdad
	ret c			;06f9   ; va bastante deprisa
	ld hl,0e3c2h		;06fa   ; si no, cambia de izquierda a soltado
	ld a,(hl)			;06fd
	xor 004h		;06fe   ; como si moviera el mando
	ld (hl),a			;0700
	ret			;0701
reloj_vuelo:		; Descuenta los cuadros de vuelo y cambia la postura cuando toca. Al acabar, a tierra
	ld hl,0e039h		;0702
	bit 0,(hl)		;0705   ; bit 0: ya ha caido
	ret nz			;0707
	ld de,0e2b1h		;0708   ; 0xE2B1
	ld a,(de)			;070b
	and a			;070c   ; a cero
	jr nz,L_0714		;070d
	bit 3,(hl)		;070f   ; bit 3: quedan otros 256
	ret z			;0711   ; y no habia mas
	res 3,(hl)		;0712   ; gasta los 256 de propina
L_0714:
	dec a			;0714
	ld (de),a			;0715
	jr nz,L_071C		;0716   ; aun en el aire
	bit 3,(hl)		;0718   ; al cero, si no quedan 256 mas, cae
	jr z,cae		;071a   ; se acabo
L_071C:
	bit 2,(hl)		;071c   ; bit 2: hay posturas que cambiar
	ret z			;071e   ; no
	ld a,(0e2c4h)		;071f   ; cuantas
	and a			;0722
	ret z			;0723   ; ninguna
	ld c,a			;0724
	ld b,000h		;0725
	ld hl,(0e2c7h)		;0727   ; los cuadros en que cambian
	ld a,(de)			;072a   ; alguno es el de ahora
	cpir		;072b
	ret nz			;072d   ; ninguno es
	ld hl,(0e2c5h)		;072e   ; y la postura que le toca
	add hl,bc			;0731   ; las posturas van al reves que los tiempos, por como acaba el `cpir`
	ld a,(hl)			;0732
	ld (0e296h),a		;0733   ; 0xE296
	ret			;0736
cae:		; El salto o el lanzamiento ha terminado
	rst 18h			;0737   ; 0xE032
	res 2,(hl)		;0738   ; 0xE032 bit 2: nada en el aire
	dec hl			;073a   ; 0xE031
	set 0,(hl)		;073b   ; 0xE031 bit 0: ha caido
	ld hl,0e02eh		;073d   ; 0xE02E
	res 5,(hl)		;0740   ; bit 5
	ld hl,0e180h		;0742
	set 5,(hl)		;0745   ; bit 5 del atleta 1: su guion puede seguir
	ld hl,0e1f0h		;0747
	set 5,(hl)		;074a   ; y el del 2
	rst 28h			;074c
	bit 3,(hl)		;074d   ; solo los lanzamientos
	ret z			;074f
	ld a,005h		;0750   ; sonido 4: el objeto toca el suelo
	ld (0e2feh),a		;0752   ; pide el sonido
	ret			;0755
pasa_de:		; Compara lo recorrido con el valor de la tabla HL para esta prueba. Acarreo si aun no ha llegado
	rst 10h			;0756   ; HL = lo que dice la tabla
	ex de,hl			;0757   ; y ahora DE
	ld l,(ix+012h)		;0758   ; lo recorrido, en puntos
	ld h,(ix+013h)		;075b
	sbc hl,de		;075e
	ret			;0760
lee_carrera:		; Convierte los movimientos del mando en velocidad y prepara las barras
	ld hl,0e038h		;0761
	bit 5,(hl)		;0764   ; bit 5: cuenta la carrera del jugador 2
	jr z,L_079A		;0766   ; no toca
	bit 1,(hl)		;0768   ; bit 1: su barra aun no se ha pintado
	jr nz,L_079A		;076a   ; la anterior aun no se ha pintado
	push hl			;076c
	ld hl,0e29dh		;076d   ; 0xE29D: como tenia el mando la ultima vez
	ld a,(0e3c2h)		;0770
	ld d,a			;0773
	ld a,(0e047h)		;0774   ; 0xE047: castigo
	call mira_mando		;0777   ; A = 0 y Z si no ha movido
	ld ix,0e1f0h		;077a   ; atleta 2
	call cambia_velocidad		;077e   ; nueva velocidad
	ld hl,0e113h		;0781   ; la barra en caracteres
	ld de,03d35h		;0784   ; llena y a medias, en el color de cada jugador
	call barra		;0787
	rst 28h			;078a   ; en las carreras, a la derecha
	ld hl,01a92h		;078b
	jr z,L_0793		;078e
	ld hl,01a83h		;0790   ; en las de campo, en el mismo sitio que la del 1
L_0793:
	add hl,bc			;0793   ; mas las casillas llenas
	ld (0e299h),hl		;0794   ; por donde acaba
	pop hl			;0797
	set 1,(hl)		;0798   ; lista para pintar
L_079A:
	bit 4,(hl)		;079a   ; lo mismo para el jugador 1
	ret z			;079c   ; no toca
	bit 0,(hl)		;079d   ; su barra aun esta pendiente
	ret nz			;079f
	push hl			;07a0   ; 0xE038
	ld hl,0e29bh		;07a1   ; 0xE29B
	ld a,(0e3c1h)		;07a4
	ld d,a			;07a7
	ld a,(0e046h)		;07a8   ; 0xE046
	call mira_mando		;07ab
	ld ix,0e180h		;07ae   ; atleta 1
	call cambia_velocidad		;07b2
	ld hl,0e110h		;07b5   ; 0xE110
	ld de,0352dh		;07b8   ; los caracteres azules: a medias y lleno
	call barra		;07bb
	ld hl,01a83h		;07be   ; fila 20, columna 3
	add hl,bc			;07c1
	ld (0e297h),hl		;07c2
	pop hl			;07c5   ; lista
	set 0,(hl)		;07c6
	ret			;07c8
mira_mando:		; NZ si el mando ha cambiado a izquierda, derecha o las dos. Vale con dar siempre a la misma y soltar
	and a			;07c9   ; A = cuadros de castigo por una valla
	jr nz,castigado		;07ca
	ld a,d			;07cc
	and 00ch		;07cd   ; izquierda y derecha
	ld e,(hl)			;07cf   ; como estaba
	ld (hl),a			;07d0   ; lo guarda siempre
	inc hl			;07d1
	cp e			;07d2   ; igual: no cuenta
	ret z			;07d3
	and a			;07d4   ; soltar tampoco cuenta
	ret			;07d5   ; NZ salvo que lo haya soltado
castigado:		; No puede acelerar
	xor a			;07d6
	ret			;07d7
cambia_velocidad:		; Suma o resta velocidad al atleta IX. Entra NZ si ha dado un paso
	ld b,(ix+010h)		;07d8   ; B = la velocidad
	jr z,frena		;07db   ; no ha movido
	ld a,087h		;07dd   ; cuanto mas deprisa va, menos gana
	sub b			;07df
	rra			;07e0   ; (135 - velocidad) / 8
	rra			;07e1
	rra			;07e2
	and 01fh		;07e3
	cp 00ah		;07e5   ; y como mucho 10
	jr c,L_07EB		;07e7
	ld a,00ah		;07e9
L_07EB:
	add a,b			;07eb   ; la suma
	cp 07fh		;07ec   ; tope: 126
	jr c,L_07F2		;07ee
	ld a,07eh		;07f0   ; ahi se queda
L_07F2:
	ld (ix+010h),a		;07f2   ; velocidad
	ret			;07f5
frena:		; Sin mover el mando se pierde velocidad
	ld a,b			;07f6
	cp 00ah		;07f7   ; por debajo de 10 ya no baja
	ret c			;07f9   ; ya va al minimo
	ld a,(0e039h)		;07fa   ; el bit 7, al acarreo
	rla			;07fd   ; bit 7 de 0xE039: la pertiga esta bajada
	ld a,0ffh		;07fe   ; uno por cuadro
	jr nc,L_0803		;0800
	add a,a			;0802   ; o dos
L_0803:
	bit 4,(ix+000h)		;0803   ; bit 4: la parte larga de los 1500 m
	jr z,L_07EB		;0807   ; lo normal: resta en cada cuadro
	dec (hl)			;0809   ; ahi solo uno de cada siete
	jp p,L_0811		;080a   ; el destino cae en medio del `jp` de abajo: ejecuta su 07 (`rlca`), que no molesta porque sigue un `xor a`
	ld (hl),006h		;080d   ; otros siete
	jp L_07EB		;080f
	xor a			;0812   ; no pierde
	jr L_07EB		;0813   ; suma cero
barra:		; Pasa la velocidad A a tres caracteres de barra. BC = casillas llenas
	ld b,a			;0815
	srl b		;0816   ; un cuarto menos
	srl b		;0818   ; un cuarto
	sub b			;081a   ; tres cuartos: 96 puntos de barra
	ld b,a			;081b   ; B = la longitud de la barra
	rrca			;081c   ; cada casilla, ocho puntos
	rrca			;081d
	rrca			;081e
	and 01fh		;081f
	inc a			;0821   ; una mas, para el hueco
	ld c,a			;0822
	dec c			;0823   ; vacia del todo
	ld (hl),02bh		;0824   ; vacia
	jr z,L_0829		;0826
	ld (hl),d			;0828   ; la primera, con color
L_0829:
	inc hl			;0829   ; segundo caracter
	ld a,b			;082a
	and 007h		;082b   ; la parte suelta
	ld (hl),02dh		;082d   ; en blanco
	jr z,L_0833		;082f   ; justa: sin resto
	add a,e			;0831   ; uno de los ocho caracteres a medias
	ld (hl),a			;0832   ; segun el color del jugador
L_0833:
	ld b,000h		;0833
	inc hl			;0835   ; y la que queda detras se borra
	ld a,c			;0836   ; tercero
	cp 00bh		;0837   ; en la ultima casilla no hay detras
	ld (hl),02dh		;0839   ; en blanco
	ret c			;083b
	ld (hl),02ch		;083c   ; el remate de la barra
	ret			;083e

; ----------------------------------------------------------------------
; ===== LO QUE SE MANDA A LA VRAM =====
; ----------------------------------------------------------------------
pinta_marca_2:		; La marca del suelo del atleta 2
	res 1,(hl)		;083f   ; bit 1 de 0xE030
	ld hl,0e14ah		;0841   ; las cuatro filas montadas por 0x21DB
	jr pinta_marca		;0844
pinta_marca_1:		; La marca del suelo del atleta 1
	res 0,(hl)		;0846
	ld hl,0e132h		;0848
pinta_marca:		; Cuatro filas de cuatro caracteres, cada una en su direccion: la linea va en diagonal
	ld b,004h		;084b
L_084D:
	push bc			;084d   ; quedan B filas
	ld e,(hl)			;084e   ; direccion de la fila
	inc hl			;084f
	ld d,(hl)			;0850   ; ya esta la direccion
	inc hl			;0851
	ld bc,00004h		;0852
	call copia_a_vram		;0855   ; sus cuatro caracteres
	pop bc			;0858
	djnz L_084D		;0859
	ret			;085b
pinta_pendiente:		; Dibuja lo que pidan los bits de 0xE030, uno detras de otro
	ld hl,0e030h		;085c
	ld a,(hl)			;085f   ; el bit 7 no pide nada
	and 07fh		;0860
	ret z			;0862   ; nada que dibujar
	ld de,pinta_pendiente		;0863   ; cada rutina vuelve aqui por si queda otro
	push de			;0866   ; como si hubiera sido un `call`
	rra			;0867
	jr c,pinta_marca_1		;0868   ; bit 0: raya del 1
	rra			;086a
	jr c,pinta_marca_2		;086b   ; bit 1: raya del 2
	rra			;086d
	jr c,pinta_colchoneta		;086e   ; bit 2: colchoneta
	rra			;0870
	jr c,pinta_liston		;0871   ; bit 3: liston
	rra			;0873
	jr c,jabalina_en_la_mano		;0874   ; bit 4: jabalina en la mano
	rra			;0876
	jr c,limpia_pertiga		;0877   ; bit 5: vaciar los caracteres de la pertiga
	res 6,(hl)		;0879   ; bit 6: hacer sitio a las puntuaciones
	bit 7,(hl)		;087b   ; ya se hizo
	ret nz			;087d
	set 7,(hl)		;087e   ; solo una vez por pantalla
	ld de,00318h		;0880   ; tres filas de 24 casillas
	ld hl,01824h		;0883   ; fila 1, columna 4
	xor a			;0886
	jp borra_rectangulo		;0887   ; en blanco
limpia_pertiga:		; Vacia los caracteres 0xC0-0xFF de los dos tercios de abajo, donde se dibuja la pertiga
	res 5,(hl)		;088a
	ld de,00e00h		;088c
	call llena_512		;088f
	ld de,01600h		;0892   ; el tercio de abajo
	call llena_512		;0895
	ld de,02e00h		;0898   ; y sus colores
	call colorea_pertiga		;089b
	ld de,03600h		;089e
colorea_pertiga:		; Los colores de 64 caracteres
	ld hl,DATA_col_pertiga		;08a1   ; 40 caracteres de un color y 24 de otro
	jp colorea		;08a4
jabalina_en_la_mano:		; Pinta o borra los tres caracteres de la jabalina que lleva el atleta
	res 4,(hl)		;08a7
	ld de,019a3h		;08a9   ; fila 13, columna 3
	call pinta_jabalina		;08ac
	ld de,01985h		;08af   ; fila 12, columna 5
pinta_jabalina:		; Tres caracteres en DE
	ld hl,0e2d3h		;08b2   ; 0xE2D3: los tres, o tres ceros
	ld bc,00003h		;08b5
	jp copia_a_vram		;08b8
pinta_colchoneta:		; La colchoneta, tres filas de siete
	res 2,(hl)		;08bb
	ld hl,0e14dh		;08bd   ; la plantilla de la colchoneta
	exx			;08c0
	ld hl,(0e290h)		;08c1   ; donde toca
	ld bc,00307h		;08c4
	push hl			;08c7
	push bc			;08c8
	call rectangulo		;08c9
	ld hl,008fah		;08cc   ; cesped
	exx			;08cf
	pop bc			;08d0
	jr borra_detras		;08d1
pinta_liston:		; El liston y sus postes, nueve filas de tres
	res 3,(hl)		;08d3
	ld hl,0e132h		;08d5   ; la del liston
	exx			;08d8
	ld hl,(0e292h)		;08d9   ; donde toca
	ld bc,00903h		;08dc
	push hl			;08df
	push bc			;08e0
	call rectangulo		;08e1
	ld hl,DATA_columna_fondo		;08e4   ; cielo, borde y cesped
	exx			;08e7
	pop bc			;08e8
	ld b,006h		;08e9   ; solo seis filas: las de abajo las tapa la colchoneta
borra_detras:		; Vacia la columna que queda a la derecha al avanzar
	jp columna_derecha		;08eb   ; el dibujo ya esta: ahora la columna de detras
llena_512:		; 512 bytes a cero (B llega a cero)
	ld c,b			;08ee   ; B es cero al llegar: valor cero y 256 veces
	call llena_vram		;08ef
	jp repite_a		;08f2   ; y otras 256

; ----------------------------------------------------------------------
; DATOS columna_fondo: Lo que hay detras del liston, de arriba abajo: cielo,
;   borde del cesped y cesped
;   0x08f5..0x08fd  (8 bytes)
DATA_columna_fondo:
	defb 000h,000h,000h,000h,006h,026h,026h,026h	; 08f5  .....&&&

; ======================================================================
; CODIGO 0x08fd..0x0c13  (790 bytes)
; ======================================================================


mensajes:		; Escribe un mensaje de 0xE036 por cuadro, del bit 7 al 0
	ld hl,0e036h		;08fd
	ld a,(hl)			;0900
	and a			;0901
	ret z			;0902   ; nada que decir
	ld b,000h		;0903
	rla			;0905   ; bit 7: cartel de los metros del atleta 2
	jr c,cartel_2		;0906
	rla			;0908   ; bit 6: el del 1
	jr c,cartel_1		;0909
	rla			;090b   ; bits 5 y 4: MISSED
	jr c,missed_1		;090c
	rla			;090e
	jr c,L_097C		;090f
	rla			;0911   ; bit 3: SCRATCH del jugador 2
	jr c,L_0983		;0912
	rla			;0914   ; bit 2: SCRATCH del 1
	jr c,L_0934		;0915
	rla			;0917   ; bit 1: SELECT PLAYERS
	jr c,L_0925		;0918
	res 0,(hl)		;091a   ; bit 0: SELECT GAME OR PRACTICE
	ld hl,DATA_t_modo		;091c
	exx			;091f
	ld bc,00217h		;0920   ; dos lineas de 23 letras
	jr L_092E		;0923
L_0925:
	res 1,(hl)		;0925
	ld hl,DATA_t_players		;0927   ; SELECT PLAYERS
	exx			;092a
	ld bc,0020eh		;092b   ; dos lineas de 14
L_092E:
	ld hl,01aa2h		;092e   ; al centro de la parte de abajo
	jp rectangulo		;0931
L_0934:
	res 2,(hl)		;0934   ; bit 2
L_0936:
	ld hl,DATA_t_scratch		;0936   ; SCRATCH
L_0939:
	ld de,01a94h		;0939   ; donde ponia ATTEMPT
	ld c,007h		;093c
L_093E:
	jp copia_a_vram		;093e
cartel_2:		; Dibuja en los sprites los metros del cartel del atleta 2
	res 7,(hl)		;0941   ; bit 7
	ld hl,(0e2c0h)		;0943   ; metros en BCD: miles y centenas en H, decenas y unidades en L
	push hl			;0946   ; las cifras altas, despues
	call dos_cifras_vacias		;0947   ; las dos cifras de la izquierda
	ld de,03e60h		;094a   ; primer sprite
	call cartel_a_vram		;094d
	pop hl			;0950   ; y la otra mitad
	ld a,l			;0951
	call dos_cifras		;0952   ; y las dos de la derecha
	ld de,03e40h		;0955   ; segundo sprite
	jr cartel_a_vram		;0958
cartel_1:		; Lo mismo para el atleta 1
	res 6,(hl)		;095a   ; bit 6
	ld hl,(0e2beh)		;095c   ; 0xE2BE
	push hl			;095f
	call dos_cifras_vacias		;0960
	ld de,03e20h		;0963   ; patrones del atleta 1
	call cartel_a_vram		;0966   ; a la VRAM
	pop hl			;0969
	ld a,l			;096a
	call dos_cifras		;096b   ; las dos de la izquierda
	ld de,03e00h		;096e
cartel_a_vram:		; Los 32 bytes de un sprite
	ld hl,0e338h		;0971   ; el buffer de 32 bytes
	ld c,020h		;0974
	jr L_093E		;0976
missed_1:		; Escribe MISSED
	res 5,(hl)		;0978   ; bit 5
	jr missed		;097a
L_097C:
	res 4,(hl)		;097c   ; bit 4
missed:		; Escribe MISSED y vuelve
	ld hl,DATA_t_missed		;097e
	jr L_0939		;0981
L_0983:
	res 3,(hl)		;0983   ; bit 3
	jr L_0936		;0985
dos_cifras_vacias:		; Empieza un sprite de cifras vacio y pone las dos de A, sin ceros delante
	xor a			;0987
	ld i,a		;0988   ; I = 0: todavia no ha salido ninguna cifra
	ld a,h			;098a
	ld hl,0e338h		;098b   ; HL = donde se monta
	ld bc,02000h		;098e   ; 32 bytes
L_0991:
	ld (hl),c			;0991   ; borra
	inc hl			;0992
	djnz L_0991		;0993
dos_cifras:		; Pone las dos cifras BCD de A
	push af			;0995
	rra			;0996   ; la de la izquierda
	ld de,0e340h		;0997   ; mitad izquierda del sprite
	call una_cifra		;099a   ; primera cifra
	pop af			;099d   ; y la de la derecha
	rla			;099e
	rla			;099f
	rla			;09a0
	ld de,0e350h		;09a1   ; mitad derecha
una_cifra:		; Copia el dibujo de la cifra si no es un cero de los de delante
	and 078h		;09a4   ; la cifra, por ocho
	ld c,a			;09a6
	jr nz,L_09AD		;09a7   ; no es cero
	ld a,i		;09a9   ; ya habia salido alguna
	and a			;09ab
	ret z			;09ac   ; cero de los de delante: en blanco
L_09AD:
	ld i,a		;09ad   ; desde aqui salen todas
	ld hl,DATA_cifras_cartel		;09af   ; letras negras sobre blanco
	add hl,bc			;09b2   ; ocho bytes por cifra
	ld c,008h		;09b3
	ldir		;09b5   ; a su sitio
	ret			;09b7
centesimas:		; La ultima cifra del crono, de 0xE2CF
	ld a,(0e2cfh)		;09b8
	rrca			;09bb   ; cuatro giros: la mitad alta
	rrca			;09bc
	rrca			;09bd
	rrca			;09be
	and 00fh		;09bf   ; una cifra
	ret			;09c1
mueve_centesimas:		; La ultima cifra del crono no se cuenta: da vueltas 1, 3, 4, 6, 8, 9 y vuelve a 0 con cada decima
	ld a,(0e038h)		;09c2   ; bits 7 y 6: que cronos corren
	and 0c0h		;09c5
	ret z			;09c7   ; ninguno
	ld hl,0e2cfh		;09c8
	ld a,(hl)			;09cb
	add a,01ah		;09cc   ; suma 0x1A
	cp 09fh		;09ce   ; y no pasa de 0x9F
	jr c,L_09D3		;09d0
	xor a			;09d2   ; vuelve a empezar
L_09D3:
	ld (hl),a			;09d3
	ld a,(0e038h)		;09d4
	rla			;09d7
	jr nc,L_09E3		;09d8   ; el del jugador 2
	call centesimas		;09da
	add a,01ah		;09dd   ; como caracter
	ld c,a			;09df
	call ultima_cifra_2		;09e0   ; en su sitio
L_09E3:
	ld a,(0e038h)		;09e3
	bit 6,a		;09e6   ; y el del 1
	ret z			;09e8
	call centesimas		;09e9   ; el del 1
	add a,01ah		;09ec
	ld c,a			;09ee
ultima_cifra_1:		; La cifra C al final del crono 1
	ld de,01ac8h		;09ef   ; fila 22, columna 8
L_09F2:
	ld b,001h		;09f2   ; una casilla
	jp llena_vram		;09f4
ultima_cifra_2:		; La cifra C al final del crono 2
	rst 28h			;09f7   ; 0xE034
	jr nz,ultima_cifra_1		;09f8
	ld de,01ad8h		;09fa   ; fila 22, columna 24
	jr L_09F2		;09fd
puntos_2:		; Los puntos de esta prueba del jugador 2
	res 5,(hl)		;09ff
	rst 28h			;0a01
	ld hl,0e128h		;0a02   ; las cuatro cifras
	jr nz,L_0A11		;0a05
	ld de,01adbh		;0a07   ; y su sitio en las carreras
	jr L_0A14		;0a0a
puntos_1:		; Los puntos de esta prueba del jugador 1
	res 4,(hl)		;0a0c
	ld hl,0e124h		;0a0e
L_0A11:
	ld de,01acbh		;0a11   ; fila 22, columna 11
L_0A14:
	ld c,004h		;0a14
	jr L_0A65		;0a16
puntuaciones:		; Escribe lo que pida 0xE037: puntos de la prueba, totales y SPRINT
	ld hl,0e037h		;0a18   ; 0xE037
	ld a,(hl)			;0a1b
	and a			;0a1c
	ret z			;0a1d   ; nada
	ld b,000h		;0a1e
	rla			;0a20   ; bit 7: pone a cero el crono 2
	jr c,crono_a_cero_2		;0a21
	rla			;0a23   ; bit 6: el crono 1
	jr c,crono_a_cero_1		;0a24
	rla			;0a26   ; bit 5: puntos del jugador 2
	jr c,puntos_2		;0a27
	rla			;0a29   ; bit 4: puntos del 1
	jr c,puntos_1		;0a2a
	ld c,a			;0a2c
	ld a,(0e030h)		;0a2d   ; lo demas espera a que haya sitio arriba
	bit 6,a		;0a30   ; bit 6: aun no se han vaciado las filas de arriba
	ret nz			;0a32
	ld a,c			;0a33
	rla			;0a34   ; bit 3: total del jugador 2
	jr c,total_2		;0a35
	rla			;0a37   ; bit 2: total del 1
	jr c,total_1		;0a38
	rla			;0a3a   ; bit 1: SPRINT para el atleta 2
	jr c,L_0A44		;0a3b
	res 0,(hl)		;0a3d   ; bit 0: SPRINT para el 1
	ld de,01aa6h		;0a3f   ; fila 21, columna 6
	jr L_0A49		;0a42
L_0A44:
	res 1,(hl)		;0a44
	ld de,01ab6h		;0a46   ; fila 21, columna 22
L_0A49:
	ld hl,DATA_t_sprint		;0a49
	ld c,006h		;0a4c   ; seis letras
	jr L_0A65		;0a4e
total_1:		; "1" y las seis cifras del total
	res 2,(hl)		;0a50
	ld hl,DATA_t_1		;0a52   ; el "1"
	ld de,01847h		;0a55   ; fila 2, columna 7
	ld c,002h		;0a58
	call copia_a_vram		;0a5a
	ld hl,0e2e0h		;0a5d
	ld de,01849h		;0a60   ; fila 2, columna 9
seis_a_vram:		; Seis casillas
	ld c,006h		;0a63
L_0A65:
	jp copia_a_vram		;0a65
crono_a_cero_2:		; Ultima cifra a cero y siete casillas en blanco
	res 7,(hl)		;0a68
	ld c,01ah		;0a6a   ; la cifra cero
	call ultima_cifra_2		;0a6c
	jr L_0A78		;0a6f
crono_a_cero_1:		; Lo mismo para el crono 1
	res 6,(hl)		;0a71
	ld c,01ah		;0a73   ; la cifra cero
	call ultima_cifra_1		;0a75
L_0A78:
	ld bc,00700h		;0a78   ; borra los puntos que hubiera
	jp sigue_llenando		;0a7b
total_2:		; "2" y su total. Despues vuelve a pintar el del 1
	push hl			;0a7e   ; 0xE037, para despues
	res 3,(hl)		;0a7f
	ld hl,DATA_t_2		;0a81   ; el "2"
	ld de,01852h		;0a84   ; fila 2, columna 18
	ld c,002h		;0a87
	call copia_a_vram		;0a89
	ld hl,0e2e6h		;0a8c
	ld de,01854h		;0a8f   ; fila 2, columna 20
	call seis_a_vram		;0a92
	pop hl			;0a95
	bit 0,(hl)		;0a96   ; si estaba pedido SPRINT del atleta 1
	ret z			;0a98   ; nada mas
	jr total_1		;0a99   ; vuelve a escribir el del 1
cronos_y_barras:		; Pinta lo que pida la mitad baja de 0xE038
	ld hl,0e038h		;0a9b   ; 0xE038
	ld a,(hl)			;0a9e
	and 00fh		;0a9f
	ret z			;0aa1
	ld de,cronos_y_barras		;0aa2   ; y vuelve aqui por si queda algo
	push de			;0aa5   ; hasta que no quede nada
	rra			;0aa6   ; bit 0: barra de velocidad del 1
	jr c,barra_1		;0aa7
	rra			;0aa9   ; bit 1: la del 2
	jr c,barra_2		;0aaa
	rra			;0aac   ; bit 2: crono o marca del 1
	jr c,L_0ABC		;0aad
	res 3,(hl)		;0aaf   ; bit 3: el del 2
	rst 28h			;0ab1
	ld hl,0e11dh		;0ab2   ; a la derecha en las carreras
	jr nz,L_0AC1		;0ab5
	ld de,01ad1h		;0ab7   ; en las de campo, en el sitio del 1
	jr L_0AC4		;0aba
L_0ABC:
	res 2,(hl)		;0abc
	ld hl,0e116h		;0abe   ; siete casillas
L_0AC1:
	ld de,01ac1h		;0ac1   ; fila 22, columna 1
L_0AC4:
	ld bc,00007h		;0ac4
	ld a,(0e034h)		;0ac7   ; bit 7: metros
	rla			;0aca   ; los metros van una casilla mas a la derecha
	jr nc,L_0ACE		;0acb
	inc e			;0acd   ; columna siguiente
L_0ACE:
	jr L_0AE7		;0ace
barra_2:		; La barra del jugador 2
	res 1,(hl)		;0ad0
	ld hl,0e113h		;0ad2
	ld de,(0e299h)		;0ad5   ; por donde acaba
	jr L_0AE4		;0ad9
barra_1:		; La barra del jugador 1
	res 0,(hl)		;0adb
	ld hl,0e110h		;0add   ; 0xE110
	ld de,(0e297h)		;0ae0
L_0AE4:
	ld bc,00003h		;0ae4
L_0AE7:
	jp copia_a_vram		;0ae7

; ----------------------------------------------------------------------
; ===== LAS VALLAS =====
; ----------------------------------------------------------------------
valla_cae:		; La valla se convierte en valla tumbada
	set 4,(ix+05eh)		;0aea   ; bit 4: tumbada
	ld a,(ix+05ch)		;0aee   ; filas por ocho
	add a,010h		;0af1   ; y su dibujo empieza una fila mas abajo
	ld (ix+05ch),a		;0af3
	call borra_plantilla		;0af6
	set 6,(ix+05eh)		;0af9
	ret			;0afd
borra_plantilla:		; Los doce caracteres de la valla pasan a ser cesped
	res 1,(ix+05eh)		;0afe   ; bit 1: ya esta limpia
	push ix		;0b02   ; HL = IX + 0x61, la plantilla
	pop hl			;0b04
	ld de,00061h		;0b05
	add hl,de			;0b08
	ld bc,00c9bh		;0b09   ; doce veces el 0x9B
llena_plantilla:		; B veces el byte C desde HL
	ld (hl),c			;0b0c
	inc hl			;0b0d   ; otra casilla
	djnz llena_plantilla		;0b0e
	ret			;0b10
vallas_y_objeto:		; En los lanzamientos mueve el objeto; en lo demas, las dos vallas
	rst 28h			;0b11
	bit 3,(hl)		;0b12   ; bit 3: peso, disco y jabalina
	jp nz,vuela		;0b14   ; no hay vallas: mueve el objeto
	ld ix,0e180h		;0b17   ; la del atleta 1
	call mueve_valla		;0b1b
	ld ix,0e1f0h		;0b1e   ; y la del 2
mueve_valla:		; Coloca la valla en la pantalla, con el dibujo corrido para que se mueva de dos en dos puntos
	ld a,(ix+05eh)		;0b22
	ld c,a			;0b25
	and 0c0h		;0b26
	cp 080h		;0b28   ; activa y ya dibujada la anterior
	ret nz			;0b2a   ; no toca
	ld a,c			;0b2b
	and 018h		;0b2c   ; bits 4 y 3: tocada y aun de pie
	jp po,valla_cae		;0b2e   ; la tira
	bit 4,c		;0b31
	jr z,L_0B39		;0b33   ; de pie
	set 5,(ix+05eh)		;0b35   ; bit 5: se borra como tumbada
L_0B39:
	bit 1,c		;0b39
	jr nz,borra_plantilla		;0b3b
	call x_de_la_linea		;0b3d   ; DE = X de la valla
	dec d			;0b40   ; todavia no ha entrado
	ret z			;0b41
	ld a,e			;0b42
	inc d			;0b43
	ld d,e			;0b44
	push af			;0b45   ; guarda si esta entera
	ex af,af'			;0b46
	pop af			;0b47
	jr z,L_0B53		;0b48   ; dentro de la pantalla
	cp 0dch		;0b4a   ; saliendo por la izquierda
	jr nc,L_0B6C		;0b4c
	ld (ix+05eh),000h		;0b4e   ; ya ha salido: libre
	ret			;0b52
L_0B53:
	ld (ix+05dh),e		;0b53   ; X
	ld l,(ix+05ch)		;0b56
	ld h,000h		;0b59   ; fila por cuatro
	add hl,hl			;0b5b
	add hl,hl			;0b5c
	ld bc,01800h		;0b5d   ; tabla de nombres
	add hl,bc			;0b60
	ld e,0e8h		;0b61   ; la ultima columna
	call direccion_columna		;0b63   ; HL = donde va
	ld (ix+05fh),l		;0b66   ; donde va
	ld (ix+060h),h		;0b69
L_0B6C:
	bit 4,(ix+05eh)		;0b6c
	ld e,00ah		;0b70   ; tumbada: diez caracteres por dibujo
	jr nz,L_0B76		;0b72
	ld e,00ch		;0b74   ; de pie: doce
L_0B76:
	call dibujo_corrido		;0b76   ; cual de los cuatro dibujos corridos
	exx			;0b79   ; DE = los nombres
	push ix		;0b7a   ; HL = el atleta
	pop hl			;0b7c
	bit 4,(ix+05eh)		;0b7d
	jr nz,L_0B9B		;0b81
	ld de,DATA_valla_de_pie		;0b83   ; los nombres de la valla de pie
	ld bc,00204h		;0b86
	call recorta_izquierda		;0b89
	ld bc,00063h		;0b8c   ; la plantilla esta en ix+99
	add hl,bc			;0b8f
	ld b,002h		;0b90   ; dos columnas despues de la primera
	call columnas_visibles		;0b92
	ld a,004h		;0b95   ; cuatro filas
	ld b,003h		;0b97   ; tres columnas
	jr L_0BB1		;0b99
L_0B9B:
	ld de,DATA_valla_tumbada		;0b9b   ; los de la tumbada
	ld bc,00402h		;0b9e   ; dos filas por columna
	call recorta_izquierda		;0ba1
	ld bc,00065h		;0ba4   ; ix+101
	add hl,bc			;0ba7
	ld b,004h		;0ba8   ; cuatro columnas mas
	call columnas_visibles		;0baa
	ld a,002h		;0bad   ; dos filas
	ld b,005h		;0baf   ; cinco columnas
L_0BB1:
	call monta_plantilla		;0bb1
	set 6,(ix+05eh)		;0bb4   ; lista para pintar
	ret			;0bb8
recorta_izquierda:		; Si la valla sale por la izquierda, se salta sus primeras columnas
	ex af,af'			;0bb9
	ret z			;0bba   ; esta entera
	cpl			;0bbb
	rra			;0bbc
	rra			;0bbd   ; entre ocho
	rra			;0bbe
	and 01fh		;0bbf   ; columnas que ya no se ven
	cp b			;0bc1
	jr c,L_0BC5		;0bc2   ; como mucho, todas
	ld a,b			;0bc4
L_0BC5:
	ex de,hl			;0bc5
	ld b,000h		;0bc6
L_0BC8:
	add hl,bc			;0bc8   ; una columna de nombres por cada una
	dec a			;0bc9   ; una columna menos
	jp p,L_0BC8		;0bca
	ex de,hl			;0bcd
	xor a			;0bce
	ret			;0bcf
direccion_columna:		; HL + X / 8, con X limitada a E
	ld a,d			;0bd0   ; X
	cp e			;0bd1
	jr c,L_0BD5		;0bd2   ; no pasa del tope
	ld a,e			;0bd4
L_0BD5:
	rra			;0bd5   ; entre ocho
	rra			;0bd6
	rra			;0bd7
	and 01fh		;0bd8
	add a,l			;0bda   ; en la fila
	ld l,a			;0bdb
	ret			;0bdc
dibujo_corrido:		; C = E x (X / 2 y 3): los cuatro dibujos corridos dos puntos cada vez
	ld a,d			;0bdd
	rra			;0bde   ; X entre dos
	and 003h		;0bdf
	inc a			;0be1   ; de una a cuatro sumas
	ld b,a			;0be2
	ld a,e			;0be3
	neg		;0be4   ; menos E, para empezar en cero
L_0BE6:
	add a,e			;0be6
	djnz L_0BE6		;0be7
	ld c,a			;0be9
	ret			;0bea
monta_plantilla:		; Copia los nombres de columnas a filas, sumando C a cada uno
	ld i,a		;0beb   ; I = filas, para cada columna
	ld a,c			;0bed   ; C = el desplazamiento
	ld c,b			;0bee
	ld b,000h		;0bef   ; BC = de una fila a la siguiente
	exx			;0bf1
	ld b,a			;0bf2
L_0BF3:
	exx			;0bf3
	push hl			;0bf4
	ld a,i		;0bf5   ; filas
L_0BF7:
	ex af,af'			;0bf7   ; guarda la cuenta
	ld a,(de)			;0bf8   ; el nombre
	inc de			;0bf9
	exx			;0bfa
	add a,c			;0bfb   ; el juego de dibujos
	exx			;0bfc
	ld (hl),a			;0bfd   ; a la plantilla
	add hl,bc			;0bfe   ; una fila mas abajo
	ex af,af'			;0bff
	dec a			;0c00   ; otra fila
	jr nz,L_0BF7		;0c01
	pop hl			;0c03
	inc hl			;0c04   ; la columna siguiente
	exx			;0c05
	djnz L_0BF3		;0c06   ; otra columna
	ret			;0c08
columnas_visibles:		; C = columnas que caben hasta el borde derecho
	ld c,001h		;0c09
L_0C0B:
	add a,008h		;0c0b   ; ocho puntos mas a la derecha
	ret c			;0c0d   ; se sale: hasta aqui
	dec hl			;0c0e   ; la direccion, una menos
	inc c			;0c0f   ; una columna mas
	djnz L_0C0B		;0c10
	ret			;0c12

; ----------------------------------------------------------------------
; DATOS valla_de_pie: Nombres de la valla, por columnas
;   0x0c13..0x0c1f  (12 bytes)
DATA_valla_de_pie:
	defb 098h,099h,09ah,09bh	; 0c13
	defb 09ch,09dh,09eh,09fh	; 0c17
	defb 0a0h,0a1h,0a2h,0a3h	; 0c1b

; ----------------------------------------------------------------------
; DATOS valla_borde: Cesped (0x9B) para borrar
;   0x0c1f..0x0c2b  (12 bytes)
DATA_valla_borde:
	defb 09bh,09bh,09bh,09bh	; 0c1f
	defb 09bh,09bh,09bh,09bh	; 0c23
	defb 09bh,09bh,09bh,09bh	; 0c27

; ----------------------------------------------------------------------
; DATOS valla_tumbada: Nombres de la valla tumbada, por columnas
;   0x0c2b..0x0c35  (10 bytes)
DATA_valla_tumbada:
	defb 0c8h,0c9h	; 0c2b
	defb 0cah,0cbh	; 0c2d
	defb 0cch,0cdh	; 0c2f
	defb 0ceh,0cfh	; 0c31
	defb 0d0h,0d1h	; 0c33

; ----------------------------------------------------------------------
; DATOS valla_tumbada_borde: Cesped para borrar
;   0x0c35..0x0c3f  (10 bytes)
DATA_valla_tumbada_borde:
	defb 0c8h,0c8h	; 0c35
	defb 0c8h,0c8h	; 0c37
	defb 0c8h,0c8h	; 0c39
	defb 0c8h,0c8h	; 0c3b
	defb 0c8h,0c8h	; 0c3d

; ======================================================================
; CODIGO 0x0c3f..0x0ce1  (162 bytes)
; ======================================================================


pinta_vallas:		; En los lanzamientos pinta el objeto; en lo demas, las dos vallas si han cambiado
	rst 28h			;0c3f
	bit 3,(hl)		;0c40
	jp nz,pinta_objeto		;0c42   ; el objeto lanzado
	ld hl,0e1deh		;0c45   ; la del atleta 1
	call pinta_valla		;0c48
	ld hl,0e24eh		;0c4b   ; la del 2
pinta_valla:		; Manda a la VRAM la valla de HL
	bit 6,(hl)		;0c4e   ; bit 6: ha cambiado
	ret z			;0c50   ; no ha cambiado
	res 6,(hl)		;0c51
	bit 5,(hl)		;0c53   ; bit 5: tumbada
	inc hl			;0c55   ; su direccion
	ld e,(hl)			;0c56   ; donde esta pintada
	inc hl			;0c57
	ld d,(hl)			;0c58
	inc hl			;0c59
	push de			;0c5a
	exx			;0c5b   ; la plantilla, a los registros alternativos
	pop hl			;0c5c
	ld bc,00403h		;0c5d   ; cuatro filas de tres
	jr z,L_0C65		;0c60
	ld bc,00205h		;0c62   ; o dos de cinco
L_0C65:
	push hl			;0c65
	push bc			;0c66
	call rectangulo		;0c67   ; la pinta
	ld hl,DATA_valla_borde		;0c6a   ; cesped para la columna de detras
	exx			;0c6d
	pop bc			;0c6e
columna_derecha:		; Borra la columna siguiente, si no se sale de la fila
	pop hl			;0c6f
	ld a,l			;0c70
	add a,c			;0c71   ; mas las columnas pintadas
	ld e,a			;0c72
	xor l			;0c73
	and 020h		;0c74   ; ha pasado a la fila de abajo: nada
	ret nz			;0c76
	ld l,e			;0c77
	ld c,001h		;0c78   ; una sola columna
	jp rectangulo		;0c7a

; ----------------------------------------------------------------------
; ===== EL LISTON =====
; ----------------------------------------------------------------------
liston:		; Coloca liston y postes en salto de altura y pertiga, hasta que llegan a su sitio
	call atleta_del_turno		;0c7d   ; el del turno
	bit 0,(ix+050h)		;0c80   ; bit 0: hay liston
	ret z			;0c84   ; no hay
	ld a,(0e030h)		;0c85   ; 0xE030
	bit 3,a		;0c88   ; bit 3: aun no se ha pintado el anterior
	ret nz			;0c8a
	call x_de_la_linea		;0c8b   ; donde cae la linea
	dec d			;0c8e   ; D = 1: aun mas alla de la pantalla
	ret z			;0c8f   ; fuera de la pantalla
	rst 8			;0c90   ; la prueba
	cp 004h		;0c91   ; salto de altura
	ld bc,08004h		;0c93   ; se para en la columna 0x80
	jr z,L_0C9B		;0c96
	ld bc,07002h		;0c98   ; el de la pertiga, en la 0x70
L_0C9B:
	ld a,e			;0c9b   ; la X
	ld d,a			;0c9c
	cp b			;0c9d   ; ha llegado
	push af			;0c9e   ; para despues: acarreo si ha llegado
	jr nc,L_0CAD		;0c9f
	ld a,c			;0ca1   ; el suelo se para, y como se colocan los atletas entre si
	ld (0e2c3h),a		;0ca2   ; 0xE2C3
	call para_tribuna		;0ca5   ; la tribuna se para
	ld d,b			;0ca8   ; ni un punto mas alla
	ld (ix+050h),026h		;0ca9   ; bit 5: en su sitio
L_0CAD:
	ld (ix+052h),d		;0cad
	ld e,01bh		;0cb0   ; 27 caracteres por dibujo
	call dibujo_corrido		;0cb2
	ld hl,01940h		;0cb5   ; fila 10
	ld e,0e8h		;0cb8   ; y como mucho en la ultima columna
	call direccion_columna		;0cba
	ld (0e292h),hl		;0cbd   ; donde va
	ld a,d			;0cc0
	exx			;0cc1   ; el desplazamiento del dibujo
	ld hl,0e134h		;0cc2   ; la plantilla
	ld b,002h		;0cc5   ; tres columnas a lo sumo
	call columnas_visibles		;0cc7
	ld a,009h		;0cca   ; nueve filas
	ld b,003h		;0ccc
	ld de,DATA_liston_nombres		;0cce
	call monta_plantilla		;0cd1   ; a la plantilla
	call coloca_colchoneta		;0cd4   ; y la colchoneta
	ld hl,0e030h		;0cd7   ; 0xE030
	set 3,(hl)		;0cda   ; lista para pintar
	pop af			;0cdc   ; aun se mueve
	ret nc			;0cdd
	set 5,(hl)		;0cde   ; al llegar, deja sitio para dibujar la pertiga
	ret			;0ce0

; ----------------------------------------------------------------------
; DATOS liston_nombres: Nombres del liston y los postes, por columnas
;   0x0ce1..0x0cfc  (27 bytes)
DATA_liston_nombres:
	defb 094h,095h,096h,097h,098h,099h,09ah,09bh,09ch	; 0ce1  .........
	defb 09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,0a4h,0a5h	; 0cea  .........
	defb 0a6h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh	; 0cf3  .........

; ======================================================================
; CODIGO 0x0cfc..0x0d02  (6 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL DECORADO DE CADA PRUEBA =====
; ----------------------------------------------------------------------
decorado:		; Prepara los dibujos propios de la prueba (tabla 0x0D00, la prueba 1 en 0x0D02)
	ld hl,00d00h		;0cfc
	jp salta_segun_prueba		;0cff   ; la 1 esta dos bytes mas alla de HL

; ----------------------------------------------------------------------
; DATOS tabla_decorado: 100 m, longitud, peso, altura, 400 m, vallas, disco,
;   pertiga, jabalina y 1500 m
;   0x0d02..0x0d16  (20 bytes)
DATA_tabla_decorado:
	defw 016f1h	; 0d02  -> nada
	defw 016f1h	; 0d04  -> nada
	defw 015f9h	; 0d06  -> decorado_peso
	defw 00df0h	; 0d08  -> decorado_altura
	defw 016f1h	; 0d0a  -> nada
	defw 00d16h	; 0d0c  -> decorado_vallas
	defw 015f4h	; 0d0e  -> decorado_disco
	defw 0134ah	; 0d10  -> decorado_pertiga
	defw 00d95h	; 0d12  -> decorado_jabalina
	defw 016f1h	; 0d14  -> nada

; ======================================================================
; CODIGO 0x0d16..0x0db8  (162 bytes)
; ======================================================================


decorado_vallas:		; Los dibujos de las vallas, en los dos tercios donde hay pista
	ld de,00cc0h		;0d16   ; y para el tercio de en medio
	call dibujos_valla		;0d19
	ld de,014c0h		;0d1c   ; y en el tercio de abajo
dibujos_valla:		; La valla de pie y la tumbada, cada una en cuatro posiciones
	call direccion_de		;0d1f
	call borra_b		;0d22
	ld hl,DATA_g_valla		;0d25   ; desempaqueta la de pie
	call desempaqueta_ram		;0d28
	push hl			;0d2b   ; los datos de la tumbada, para luego
	ld b,003h		;0d2c   ; las otras tres, corridas
L_0D2E:
	exx			;0d2e   ; tres veces
	call valla_a_vram		;0d2f   ; 96 bytes: 12 caracteres
	call corre_2_de_pie		;0d32   ; dos puntos a la derecha
	exx			;0d35
	djnz L_0D2E		;0d36
	exx			;0d38
	call valla_a_vram		;0d39
	call borra_b		;0d3c   ; 96 bytes a cero, por si los de ahora ocupan menos
	pop hl			;0d3f
	call desempaqueta_ram		;0d40   ; la tumbada
	ld b,003h		;0d43   ; otras tres
L_0D45:
	exx			;0d45
	call tumbada_a_vram		;0d46
	call corre_2_tumbada		;0d49
	exx			;0d4c   ; otra posicion
	djnz L_0D45		;0d4d
	exx			;0d4f
tumbada_a_vram:		; Los 80 bytes de la valla tumbada
	ld b,050h		;0d50   ; 80 bytes: 10 caracteres
	jr L_0D56		;0d52
valla_a_vram:		; Los 96 bytes de la valla de pie
	ld b,060h		;0d54
L_0D56:
	jp manda_buffer		;0d56   ; desde 0xE050
corre_2_tumbada:		; Corre la valla tumbada dos puntos a la derecha
	call corre_1_tumbada		;0d59
corre_1_tumbada:		; Un punto, a lo ancho de cinco caracteres
	ld ix,0e050h		;0d5c
	ld b,010h		;0d60   ; dos filas de caracteres
L_0D62:
	srl (ix+000h)		;0d62   ; columna 1
	rr (ix+010h)		;0d66   ; y las cuatro que siguen
	rr (ix+020h)		;0d6a
	rr (ix+030h)		;0d6e
	rr (ix+040h)		;0d72   ; el punto que sale por la derecha se pierde
	inc ix		;0d76   ; otra linea
	djnz L_0D62		;0d78
	ret			;0d7a
corre_2_de_pie:		; Corre la valla de pie dos puntos
	call corre_1_de_pie		;0d7b
corre_1_de_pie:		; Un punto, a lo ancho de tres caracteres
	ld ix,0e050h		;0d7e
	ld b,020h		;0d82   ; cuatro filas de caracteres
L_0D84:
	srl (ix+000h)		;0d84   ; columna 1
	rr (ix+020h)		;0d88   ; las dos que siguen
	rr (ix+040h)		;0d8c
	inc ix		;0d90   ; otra linea
	djnz L_0D84		;0d92
	ret			;0d94
decorado_jabalina:		; La jabalina: en la mano, con tres caracteres, y en el aire, con cinco sprites que se ponen dos veces cada uno
	ld hl,DATA_jabalina_nombres		;0d95
	ld de,0e2d3h		;0d98   ; los tres nombres
	ld c,003h		;0d9b   ; a 0xE2D3
	ldir		;0d9d
	ld hl,0e030h		;0d9f
	set 4,(hl)		;0da2   ; pide pintarla
	ld hl,DATA_g_jabalina		;0da4   ; los dibujos
	push hl			;0da7
	ld de,00bddh		;0da8   ; el mismo dibujo sirve para los caracteres
	call vram_desempaqueta		;0dab
	pop hl			;0dae
	ld de,03f60h		;0daf   ; y para los sprites
vram_desempaqueta:		; Desempaqueta HL en la direccion DE de la VRAM
	call direccion_de		;0db2   ; pone la direccion
	jp desempaqueta_vram		;0db5   ; y vuelve por el `ret` de esa rutina

; ----------------------------------------------------------------------
; DATOS jabalina_nombres: Los tres caracteres de la jabalina en la mano
;   0x0db8..0x0dbb  (3 bytes)
DATA_jabalina_nombres:
	defb 07eh,07dh,07fh	; 0db8

; ----------------------------------------------------------------------
; DATOS g_jabalina: Cinco posturas de la jabalina, empaquetadas
;   0x0dbb..0x0df0  (53 bytes)
DATA_g_jabalina:
	defb 00bh,045h,003h,00eh,038h,0e0h,080h,007h,045h,003h,00eh,038h,0e0h,080h,00eh,043h	; 0dbb  .E..8...E..8...C
	defb 00fh,0fch,0c0h,00bh,043h,00fh,0fch,0c0h,009h,081h,00fh,081h,013h,043h,0f0h,03fh	; 0dcb  ....C........C.?
	defb 003h,00fh,043h,0f0h,03fh,003h,00ah,045h,0c0h,070h,01ch,007h,001h,00fh,045h,0c0h	; 0ddb  ..C.?..E.p....E.
	defb 070h,01ch,007h,001h,000h	; 0deb

; ======================================================================
; CODIGO 0x0df0..0x0ee7  (247 bytes)
; ======================================================================


decorado_altura:		; Liston, postes y colchoneta del salto de altura, a la altura que toque
	ld hl,0e132h		;0df0   ; la plantilla: arriba, cielo
	ld bc,00c00h		;0df3   ; doce casillas del caracter 0
	call llena_plantilla		;0df6
	ld bc,00306h		;0df9   ; el borde del cesped
	call llena_plantilla		;0dfc
	ld bc,00c26h		;0dff   ; y cesped
	call llena_plantilla		;0e02
	ld hl,DATA_col_liston		;0e05   ; colores de los postes
	ld de,02ca0h		;0e08   ; y su copia de abajo
	ld bc,034a0h		;0e0b
	call colorea_dos		;0e0e
	ld de,02cc0h		;0e11   ; en el borde de arriba del cesped
	ld b,00ch		;0e14   ; doce veces
L_0E16:
	push bc			;0e16
	push de			;0e17
	ld hl,DATA_color_borde		;0e18   ; de azul a verde y rojo
	ld bc,00008h		;0e1b   ; un caracter
	call copia_a_vram		;0e1e
	pop de			;0e21
	ld hl,00048h		;0e22   ; cada 72 bytes
	add hl,de			;0e25   ; HL + 72
	ex de,hl			;0e26
	pop bc			;0e27
	djnz L_0E16		;0e28   ; doce
	call dibujos_colchoneta		;0e2a   ; la colchoneta
	ld de,00ca0h		;0e2d   ; en el tercio de en medio
	call dibujos_liston		;0e30
	ld de,014a0h		;0e33   ; y en el de abajo
dibujos_liston:		; Monta los postes y el liston y los guarda en cuatro posiciones
	call direccion_de		;0e36
	ld b,0d8h		;0e39   ; 216 bytes a cero
	call borra_b		;0e3b
	ld hl,DATA_g_postes		;0e3e   ; la base de los postes
	ld de,0e080h		;0e41   ; las tres bases, cada una en su columna
	call desempaqueta_de		;0e44   ; primera base
	ld de,0e0c8h		;0e47
	call desempaqueta_de		;0e4a   ; segunda
	ld de,0e110h		;0e4d
	call desempaqueta_de		;0e50   ; y tercera
	ld hl,039c2h		;0e53   ; el poste de atras
	ld de,0e050h		;0e56
	call sube_liston		;0e59   ; mas o menos alto segun el liston
	push de			;0e5c   ; DE = donde sigue
	ld c,00ah		;0e5d
	ldir		;0e5f   ; diez puntos de remate
	ld hl,DATA_g_palo		;0e61   ; el poste de delante
	ld de,0e0a0h		;0e64
	call sube_liston		;0e67
	push de			;0e6a   ; su sitio
	ld c,010h		;0e6b
	ldir		;0e6d
	pop hl			;0e6f
	ld c,006h		;0e70   ; seis puntos mas abajo
	add hl,bc			;0e72
	rst 8			;0e73
	cp 004h		;0e74   ; salto de altura
	jr z,L_0E7A		;0e76
	ld b,010h		;0e78   ; la pertiga lo pone 16 puntos mas arriba
L_0E7A:
	ld a,(0e2d7h)		;0e7a   ; 0xE2D7: el liston
	add a,b			;0e7d
	add a,017h		;0e7e   ; filas hasta el suelo
	push af			;0e80   ; las dos cuentas
	ld b,a			;0e81
L_0E82:
	ld a,(hl)			;0e82   ; los tres puntos de en medio
	or 01ch		;0e83   ; el palo
	ld (hl),a			;0e85   ; poste de delante
	inc hl			;0e86
	djnz L_0E82		;0e87
	pop bc			;0e89
	pop de			;0e8a
	dec de			;0e8b   ; dos lineas por encima
	dec de			;0e8c
L_0E8D:
	ld a,(de)			;0e8d   ; el otro
	or 0e0h		;0e8e
	ld (de),a			;0e90   ; y los tres de la izquierda, el de atras
	inc de			;0e91
	djnz L_0E8D		;0e92   ; hasta abajo
	ld b,003h		;0e94   ; tres copias corridas
L_0E96:
	exx			;0e96
	call liston_a_vram		;0e97   ; la posicion de ahora
	call corre_2_liston		;0e9a
	exx			;0e9d   ; otra vez
	djnz L_0E96		;0e9e
liston_a_vram:		; Los 216 bytes de 27 caracteres
	ld b,0d8h		;0ea0
	jp manda_buffer		;0ea2
corre_2_liston:		; Corre el dibujo dos puntos a la derecha
	call corre_1_liston		;0ea5   ; de punto en punto
corre_1_liston:		; Un punto
	ld b,048h		;0ea8
	ld ix,0e098h		;0eaa   ; 72 lineas
L_0EAE:
	srl (ix-048h)		;0eae   ; columna de la izquierda
	rr (ix+000h)		;0eb2   ; la de en medio
	rr (ix+048h)		;0eb6   ; y la derecha
	inc ix		;0eba
	djnz L_0EAE		;0ebc
	ret			;0ebe
sube_liston:		; Resta a DE un punto por cada altura que ya se ha pasado
	rst 8			;0ebf
	sub 008h		;0ec0   ; pertiga
	ld c,00eh		;0ec2   ; en altura, 14 puntos mas abajo
	jr nz,L_0EC7		;0ec4
	ld c,a			;0ec6   ; pertiga: cero
L_0EC7:
	ld a,(0e2d7h)		;0ec7   ; el liston
	sub 00eh		;0eca   ; 14 menos el liston, menos C
	sub c			;0ecc
	cpl			;0ecd   ; cambia el signo
	ld c,a			;0ece
	ex de,hl			;0ecf
	add hl,bc			;0ed0   ; DE + BC
	ex de,hl			;0ed1
	ret			;0ed2
colorea_dos:		; Colores en los dos tercios (DE y BC)
	push bc			;0ed3   ; el segundo tercio, para luego
	call colorea_cuatro		;0ed4
	pop de			;0ed7
colorea_cuatro:		; Cuatro veces la misma lista de colores: una por dibujo corrido
	call direccion_de		;0ed8   ; pone la direccion
	ld b,004h		;0edb
L_0EDD:
	push bc			;0edd
	push hl			;0ede
	call colorea_sigue		;0edf   ; la misma lista
	pop hl			;0ee2
	pop bc			;0ee3
	djnz L_0EDD		;0ee4
	ret			;0ee6

; ----------------------------------------------------------------------
; DATOS color_borde: Del cielo al cesped en el pie de los postes
;   0x0ee7..0x0eef  (8 bytes)
DATA_color_borde:
	defb 0ach,0ach,0ach,0ach,0ach,0ach,0afh,0afh	; 0ee7  ........

; ======================================================================
; CODIGO 0x0eef..0x0f3f  (80 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL LOGOTIPO DE LA PORTADA =====
; ----------------------------------------------------------------------
logotipo:		; En la franja de abajo alterna el logotipo de Activision y "Copyright 1983,1984", que entran y salen de linea en linea
	ld a,(0e02fh)		;0eef   ; 0xE02F
	rla			;0ef2   ; bit 7: solo en la portada
	ret nc			;0ef3   ; no es la portada
	ld hl,0e2b5h		;0ef4
	dec (hl)			;0ef7   ; 0xE2B5: cuenta atras
	ld a,(hl)			;0ef8
	jr nz,postura_logotipo		;0ef9
	ld (hl),078h		;0efb   ; y vuelve a empezar
postura_logotipo:		; Dibuja la postura que toca, cada cuatro cuadros
	ld b,a			;0efd
	and 003h		;0efe
	ret nz			;0f00   ; solo de cuatro en cuatro
	ld a,b			;0f01
	rrca			;0f02   ; entre cuatro
	rrca			;0f03
	and 01fh		;0f04
	cp 00fh		;0f06   ; quieto el resto del tiempo
	ret nc			;0f08   ; de 15 en adelante no se mueve
	cp 009h		;0f09
	jr c,L_0F0F		;0f0b   ; de la octava no pasa
	ld a,008h		;0f0d   ; ocho lineas mas abajo: ya no se ve
L_0F0F:
	ld de,011f0h		;0f0f   ; los dibujos, cada vez un byte mas abajo
	ld hl,DATA_g_logotipo		;0f12   ; 0x3B6B
	call desplaza_y_escribe		;0f15
	ld de,03ea0h		;0f18   ; el punto y la ce, igual
	ld hl,DATA_g_punto		;0f1b   ; el sprite que tapa la esquina
	call desplaza_y_escribe		;0f1e
	ld de,031f8h		;0f21   ; y los colores
	ld hl,DATA_colores_logotipo		;0f24   ; los colores de las letras
	call desplaza_y_escribe		;0f27
	call franja_logotipo		;0f2a   ; tres franjas iguales
franja_logotipo:		; Los colores de ocho caracteres
	ld hl,DATA_colores_logotipo		;0f2d
	jp desempaqueta_vram		;0f30
desplaza_y_escribe:		; Desempaqueta HL en DE + A
	push af			;0f33   ; A se usa otra vez
	add a,e			;0f34
	ld e,a			;0f35
	ld a,d			;0f36   ; suma con lo que se lleve
	adc a,000h		;0f37   ; el acarreo
	ld d,a			;0f39
	call vram_desempaqueta		;0f3a
	pop af			;0f3d
	ret			;0f3e   ; con la A de entrada

; ----------------------------------------------------------------------
; DATOS colores_logotipo: Los colores de cada linea del logotipo, empaquetados
;   0x0f3f..0x0f4d  (14 bytes)
DATA_colores_logotipo:
	defb 0c8h,0f1h,048h,011h,0f8h,0f8h,0fbh,0fbh,0f3h,0f3h,0f5h,0c8h,0f1h	; 0f3f  ..H..........
	defb 000h	; 0f4c

; ----------------------------------------------------------------------
; DATOS g_punto: Punto de las letras del logotipo
;   0x0f4d..0x0f56  (9 bytes)
DATA_g_punto:
	defb 003h,041h,010h,002h,042h,078h,0f8h,016h,000h	; 0f4d  .A..Bx...

; ======================================================================
; CODIGO 0x0f56..0x104b  (245 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PANTALLA COMUN =====
; ----------------------------------------------------------------------
mueve_tribuna:		; Manda la tribuna a la VRAM y la corre 1 o 2 puntos. A = 0xFF, o 4 si solo vale para la que iba retrasada
	ld hl,0e02fh		;0f56   ; 0xE02F
	bit 0,(hl)		;0f59   ; bit 0: la tribuna no se mueve
	ret z			;0f5b
	bit 6,(hl)		;0f5c   ; bit 6: no hay lista preparada
	ret z			;0f5e   ; ninguna
	and (hl)			;0f5f
	ret z			;0f60   ; en el cuadro corto, solo la pendiente
	set 2,(hl)		;0f61   ; bit 2: pendiente
	bit 1,(hl)		;0f63   ; el juego va con retraso: ya se hara en el cuadro corto
	ret z			;0f65
	res 2,(hl)		;0f66
	res 6,(hl)		;0f68   ; la lista ya no vale
	bit 5,(hl)		;0f6a   ; bit 5: va deprisa
	ld hl,0e2bbh		;0f6c
	jr z,L_0F72		;0f6f   ; una vez
	dec (hl)			;0f71   ; dos puntos
L_0F72:
	dec (hl)			;0f72   ; o uno
tribuna_a_vram:		; 192 nombres: las seis filas de arriba
	ld de,01800h		;0f73
	ld hl,0e050h		;0f76
	ld bc,0c098h		;0f79   ; 192 bytes por el puerto 0x98
	call direccion_de		;0f7c
	otir		;0f7f
	ret			;0f81
pantalla:		; Rotulos, cesped, calles, nombre de la prueba y puntuaciones
	ld hl,DATA_tipos		;0f82   ; que lleva cada prueba
	rst 30h			;0f85   ; el tipo de la prueba
	rst 28h			;0f86   ; HL = 0xE034
	ld (hl),a			;0f87   ; 0xE034
	call sonido_calla		;0f88   ; calla
	ld bc,04026h		;0f8b   ; una linea de 64 casillas de borde del cesped
	ld de,018c0h		;0f8e
	call llena_vram		;0f91
	ld de,01900h		;0f94   ; y 480 en blanco: las calles
	xor a			;0f97
	call repite_a		;0f98   ; 256
	ld b,0e0h		;0f9b
	call repite_a		;0f9d   ; y 224
	ld bc,0202dh		;0fa0   ; dos lineas negras
	ld de,01ae0h		;0fa3
	call llena_vram		;0fa6
	ld hl,DATA_bandas_nombres		;0fa9   ; los adornos de los extremos
	ld de,01ae2h		;0fac
	ld c,008h		;0faf
	call copia_a_vram		;0fb1
	ld hl,DATA_tapa_logotipo		;0fb4   ; el sprite negro que tapa un trozo del logotipo
	ld de,01b78h		;0fb7   ; sprite 30
	ld c,004h		;0fba
	call copia_a_vram		;0fbc
	ld hl,0e2dfh		;0fbf   ; bit 0 de 0xE2DF: el nombre ya se ha borrado al salir
	bit 0,(hl)		;0fc2
	jr nz,L_0FCF		;0fc4   ; en los intentos siguientes no hace falta
	call nombre_prueba		;0fc6   ; HL = el nombre y BC = sus letras
	ld de,01ac2h		;0fc9   ; fila 22
	call copia_a_vram		;0fcc
L_0FCF:
	ld de,019c0h		;0fcf   ; la calle de abajo
	call calle		;0fd2
	ld de,01a63h		;0fd5   ; el marcador del jugador 1
	ld bc,0011bh		;0fd8
	call marcador		;0fdb   ; fila 19, columna 3, en blanco
	ld de,03138h		;0fde   ; colores de la barra de velocidad
	ld hl,DATA_colores_barra		;0fe1
	ld b,004h		;0fe4   ; tres caracteres
	call repite_colores		;0fe6
	rst 28h			;0fe9
	ret nz			;0fea   ; las de campo tienen una sola calle
	ld de,01900h		;0feb   ; las carreras, dos
	call calle		;0fee
	ld de,01a72h		;0ff1   ; y el marcador del jugador 2
	ld bc,0011ch		;0ff4
	call un_jugador		;0ff7   ; con uno solo, el segundo marcador va en negro
	jr nz,marcador		;0ffa   ; dos jugadores
	ld c,003h		;0ffc
marcador:		; La escala de la barra de velocidad y el recuadro del crono, en el color C
	rst 8			;0ffe   ; la prueba
	and a			;0fff   ; en la portada no hay
	ret z			;1000
	push bc			;1001
	push de			;1002   ; las dos cuentas
	ld hl,DATA_marcador_nombres		;1003   ; catorce caracteres
	ld bc,0000eh		;1006
	call copia_a_vram		;1009   ; las rayas de la escala
	pop de			;100c
	ex de,hl			;100d   ; DE + 31
	ld c,01fh		;100e   ; la linea de debajo
	add hl,bc			;1010
	ex de,hl			;1011
	pop bc			;1012
	call llena_vram		;1013   ; el numero del jugador
	ld b,00eh		;1016   ; y el resto de la escala
	jp manda_bytes		;1018
calle:		; Una fila de borde, cuatro de calle y una de linea
	ld bc,02006h		;101b
	call llena_vram		;101e
	ld bc,08026h		;1021   ; 128 de pista
	call sigue_llenando		;1024
	ld bc,02002h		;1027   ; y otra de borde
	jp sigue_llenando		;102a
colores_logotipo_2:		; Ocho caracteres del final del logotipo
	ld de,02f00h		;102d
	ld b,008h		;1030
	jr colores_marcador		;1032   ; y sigue por las mismas instrucciones
colores_pertiga:		; Tres caracteres mas con los colores del marcador, para la pertiga
	ld de,02ab0h		;1034   ; caracteres 0x56 a 0x58 del tercio de en medio
	ld b,003h		;1037
colores_marcador:		; Tres caracteres con los colores del marcador
	ld hl,0104eh		;1039
repite_colores:		; B caracteres iguales, con los ocho bytes de HL cada uno
	call direccion_de		;103c
L_103F:
	push hl			;103f   ; el mismo color cada vez
	exx			;1040
	pop hl			;1041
	ld b,008h		;1042   ; ocho lineas
	call manda_bytes		;1044
	exx			;1047
	djnz L_103F		;1048   ; otro
	ret			;104a

; ----------------------------------------------------------------------
; DATOS colores_barra: Colores de los caracteres del marcador
;   0x104b..0x1056  (11 bytes)
DATA_colores_barra:
	defb 00fh,00fh,00fh	; 104b
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01fh,01fh	; 104e  ........

; ----------------------------------------------------------------------
; DATOS tapa_logotipo: Un sprite negro: Y, X, dibujo y color
;   0x1056..0x105a  (4 bytes)
DATA_tapa_logotipo:
	defb 0b7h,020h,0d4h,001h	; 1056

; ======================================================================
; CODIGO 0x105a..0x106b  (17 bytes)
; ======================================================================


nombre_prueba:		; HL = el nombre de la prueba y BC = sus letras
	ld hl,DATA_t_nombres		;105a
	rst 8			;105d   ; la prueba
	inc a			;105e
	ld b,a			;105f   ; el primero es DECATHLON
L_1060:
	ld a,(hl)			;1060   ; el bit 7 marca el principio de cada nombre
	inc hl			;1061   ; busca el siguiente byte con el bit 7
	and a			;1062
	jp p,L_1060		;1063
	djnz L_1060		;1066   ; uno por prueba
	cpl			;1068   ; el byte es la longitud, complementada
	ld c,a			;1069
	ret			;106a

; ----------------------------------------------------------------------
; DATOS t_nombres: DECATHLON y las diez pruebas. Delante de cada una, su
;   longitud complementada
;   0x106b..0x10e4  (121 bytes)
DATA_t_nombres:
	defb 0f6h,004h,005h,003h,001h,014h,008h,00ch,00fh,00eh,0f6h,01bh,01ah,01ah,018h,000h	; 106b  ................
	defb 004h,001h,013h,008h,0f6h,00ch,00fh,00eh,007h,000h,00ah,015h,00dh,010h,0f7h,013h	; 107b  ................
	defb 008h,00fh,014h,000h,010h,015h,014h,0f6h,008h,009h,007h,008h,000h,00ah,015h,00dh	; 108b  ................
	defb 010h,0f6h,01eh,01ah,01ah,018h,000h,012h,001h,003h,005h,0f3h,01bh,01bh,01ah,018h	; 109b  ................
	defb 000h,008h,015h,012h,004h,00ch,005h,013h,0f3h,004h,009h,013h,003h,015h,013h,000h	; 10ab  ................
	defb 014h,008h,012h,00fh,017h,0f5h,010h,00fh,00ch,005h,000h,016h,001h,015h,00ch,014h	; 10bb  ................
	defb 0f2h,00ah,001h,016h,005h,00ch,009h,00eh,000h,014h,008h,012h,00fh,017h,0f5h,01bh	; 10cb  ................
	defb 01fh,01ah,01ah,018h,000h,012h,001h,003h,005h	; 10db  .........

; ----------------------------------------------------------------------
; DATOS tribuna_nombres: Seis filas de siete caracteres: el dibujo de la
;   tribuna se repite cada cuatro columnas
;   0x10e4..0x110e  (42 bytes)
DATA_tribuna_nombres:
	defb 040h,046h,04ch,052h,040h,046h,04ch	; 10e4
	defb 041h,047h,04dh,053h,041h,047h,04dh	; 10eb
	defb 042h,048h,04eh,054h,042h,048h,04eh	; 10f2
	defb 043h,049h,04fh,055h,043h,049h,04fh	; 10f9
	defb 044h,04ah,050h,056h,044h,04ah,050h	; 1100
	defb 045h,04bh,051h,057h,045h,04bh,051h	; 1107

; ----------------------------------------------------------------------
; DATOS t_1: "1 "
;   0x110e..0x1110  (2 bytes)
DATA_t_1:
	defb 01bh,024h	; 110e

; ----------------------------------------------------------------------
; DATOS t_2: "2 "
;   0x1110..0x1112  (2 bytes)
DATA_t_2:
	defb 01ch,024h	; 1110

; ----------------------------------------------------------------------
; DATOS t_game_over: GAME OVER
;   0x1112..0x111b  (9 bytes)
DATA_t_game_over:
	defb 007h,001h,00dh,005h,026h,00fh,016h,005h,012h	; 1112  ....&....

; ----------------------------------------------------------------------
; DATOS t_salida: READY, SET, GO y blanco, de cinco en cinco
;   0x111b..0x112f  (20 bytes)
DATA_t_salida:
	defb 012h,005h,001h,004h,019h	; 111b
	defb 026h,013h,005h,014h,026h	; 1120
	defb 026h,026h,007h,00fh,026h	; 1125
	defb 026h,026h,026h,026h,026h	; 112a

; ----------------------------------------------------------------------
; DATOS marcador_nombres: La escala de la barra: 14 caracteres por fila
;   0x112f..0x114b  (28 bytes)
DATA_marcador_nombres:
	defb 028h,029h,029h,027h,029h,027h,029h,027h,029h,027h,029h,027h,029h,02ah	; 112f  ())')')')')')*
	defb 02bh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02ch	; 113d  +------------,

; ----------------------------------------------------------------------
; DATOS bandas_nombres: Ocho caracteres de la tira de abajo
;   0x114b..0x1153  (8 bytes)
DATA_bandas_nombres:
	defb 040h,043h,046h,049h,04ch,04fh,052h,055h	; 114b  @CFILORU

; ----------------------------------------------------------------------
; DATOS pertiga_alta: La pertiga levantada mientras corre: cuatro filas de
;   tres
;   0x1153..0x115f  (12 bytes)
DATA_pertiga_alta:
	defb 05bh,05ah,059h	; 1153
	defb 05bh,05ah,059h	; 1156
	defb 058h,057h,056h	; 1159
	defb 05eh,05dh,05ch	; 115c

; ----------------------------------------------------------------------
; DATOS pertiga_baja: La pertiga bajada: cuatro filas de tres
;   0x115f..0x116b  (12 bytes)
DATA_pertiga_baja:
	defb 056h,057h,058h	; 115f
	defb 05ch,05dh,05eh	; 1162
	defb 05ch,05dh,05eh	; 1165
	defb 05ch,05dh,05eh	; 1168

; ----------------------------------------------------------------------
; DATOS fondo_pertiga_alta: Lo que hay detras de la pertiga levantada, para
;   borrarla
;   0x116b..0x1177  (12 bytes)
DATA_fondo_pertiga_alta:
	defb 000h,000h,000h	; 116b
	defb 000h,000h,000h	; 116e
	defb 006h,006h,006h	; 1171
	defb 026h,026h,026h	; 1174

; ----------------------------------------------------------------------
; DATOS borra_pertiga: Cuatro filas en blanco
;   0x1177..0x1183  (12 bytes)
DATA_borra_pertiga:
	defb 006h,006h,006h	; 1177
	defb 026h,026h,026h	; 117a
	defb 026h,026h,026h	; 117d
	defb 026h,026h,026h	; 1180

; ----------------------------------------------------------------------
; DATOS t_attempt: "ATTEMPT "
;   0x1183..0x118b  (8 bytes)
DATA_t_attempt:
	defb 001h,014h,014h,005h,00dh,010h,014h,000h	; 1183  ........

; ----------------------------------------------------------------------
; DATOS t_scratch: SCRATCH: nulo por pisar la linea
;   0x118b..0x1192  (7 bytes)
DATA_t_scratch:
	defb 013h,003h,012h,001h,014h,003h,008h	; 118b

; ----------------------------------------------------------------------
; DATOS t_missed: " MISSED": liston al suelo
;   0x1192..0x1199  (7 bytes)
DATA_t_missed:
	defb 000h,00dh,009h,013h,013h,005h,004h	; 1192

; ----------------------------------------------------------------------
; DATOS t_players: SELECT PLAYERS / PRESS 1 OR 2
;   0x1199..0x11b5  (28 bytes)
DATA_t_players:
	defb 013h,005h,00ch,005h,003h,014h,000h,010h,00ch,001h,019h,005h,012h,013h	; 1199  ..............
	defb 000h,010h,012h,005h,013h,013h,000h,01bh,000h,00fh,012h,000h,01ch,000h	; 11a7  ..............

; ----------------------------------------------------------------------
; DATOS t_modo: SELECT GAME OR PRACTICE / PRESS RETURN OR SELECT
;   0x11b5..0x11e3  (46 bytes)
DATA_t_modo:
	defb 013h,005h,00ch,005h,003h,014h,000h,007h,001h,00dh,005h,000h,00fh,012h,000h,010h,012h,001h,003h,014h,009h,003h,005h	; 11b5  .......................
	defb 010h,012h,005h,013h,013h,000h,012h,005h,014h,015h,012h,00eh,000h,00fh,012h,000h,013h,005h,00ch,005h,003h,014h,000h	; 11cc  .......................

; ----------------------------------------------------------------------
; DATOS t_sprint: SPRINT
;   0x11e3..0x11e9  (6 bytes)
DATA_t_sprint:
	defb 013h,010h,012h,009h,00eh,014h	; 11e3

; ======================================================================
; CODIGO 0x11e9..0x1325  (316 bytes)
; ======================================================================


turno:		; Rotulo ATTEMPT con su numero y el del jugador. HL = donde se vuelve para el intento siguiente
	ld (0e2dch),hl		;11e9   ; 0xE2DC
	rst 28h			;11ec   ; 0xE034
	ret z			;11ed   ; las carreras no tienen intentos
	ld hl,0e2deh		;11ee   ; 0xE2DE: turnos gastados
	bit 0,(hl)		;11f1   ; los pares son del jugador 1
	jr nz,turno_2		;11f3
turno_1:		; Le toca al jugador 1 si sigue y aun no ha pasado esta altura
	ld b,(hl)			;11f5   ; el numero que tenia
	inc (hl)			;11f6   ; gasta el turno
	ld a,(0e02eh)		;11f7
	and 005h		;11fa   ; bits 2 y 0
	jp pe,turno_2		;11fc   ; fuera, o ya la ha pasado: al jugador 2
	ld c,01bh		;11ff   ; "1"
	jr pinta_turno		;1201   ; a escribirlo
turno_2:		; Le toca al jugador 2
	ld b,(hl)			;1203   ; el numero que tenia
	inc (hl)			;1204
	call un_jugador		;1205
	jr z,turno_1		;1208   ; con uno solo, el turno es del jugador 1
	ld a,(0e02eh)		;120a
	and 00ah		;120d   ; bits 3 y 1
	jp pe,turno_1		;120f   ; par: o fuera, o ya la ha pasado
	ld c,01ch		;1212   ; "2"
pinta_turno:		; Escribe ATTEMPT, el numero de intento y el del jugador
	push bc			;1214
	ld de,01a94h		;1215   ; fila 20, columna 20
	ld hl,DATA_t_attempt		;1218
	ld bc,00008h		;121b
	call copia_a_vram		;121e   ; ocho letras
	pop bc			;1221
	ld a,b			;1222
	srl a		;1223   ; dos turnos por intento
	add a,01bh		;1225   ; el caracter del "1"
	out (098h),a		;1227   ; 1, 2 o 3
	ld b,001h		;1229
	ld de,01a82h		;122b   ; delante de la barra de velocidad
	jp llena_vram		;122e

; ----------------------------------------------------------------------
; ===== CARTELES DE LOS METROS =====
; ----------------------------------------------------------------------
carteles:		; Mueve los carteles con los metros: dos sprites cada uno
	ld ix,0e180h		;1231   ; el atleta 1
	rst 18h			;1235
	and 014h		;1236   ; jugador 1 en marcha u objeto en el aire
	call nz,mueve_cartel		;1238
	ld ix,0e1f0h		;123b   ; el 2
	rst 18h			;123f
	and 00ch		;1240   ; lo mismo para el 2
	ret z			;1242   ; ninguno
mueve_cartel:		; Coloca los dos sprites del cartel de IX segun la linea que se acerca
	ld a,(ix+053h)		;1243
	and 0c0h		;1246
	cp 080h		;1248   ; hay cartel y el anterior ya esta pintado
	ret nz			;124a
	call x_de_la_linea		;124b   ; X de la linea
	ld hl,0ffech		;124e   ; el cartel va 20 puntos a la izquierda
	rst 8			;1251   ; la prueba
	cp 009h		;1252   ; en la jabalina, 4 a la derecha
	jr nz,L_1259		;1254
	ld hl,00004h		;1256
L_1259:
	add hl,de			;1259   ; mas esos puntos
	ex de,hl			;125a
	ld a,d			;125b
	dec a			;125c   ; aun no ha entrado por la derecha
	ret z			;125d   ; todavia lejos
	inc d			;125e
	ld a,e			;125f   ; X
	jr nz,L_126E		;1260
	add a,020h		;1262   ; sale por la izquierda: 32 puntos mas y el bit que los resta
	jr nc,cartel_fuera		;1264
	set 7,(ix+057h)		;1266
	set 7,(ix+05bh)		;126a   ; en los dos sprites
L_126E:
	ld (ix+055h),a		;126e   ; sprite de la izquierda
	add a,010h		;1271   ; el otro, 16 puntos a la derecha
	jr c,cartel_listo		;1273   ; no cabe
	ld (ix+059h),a		;1275
	ld a,(ix+054h)		;1278   ; a la misma altura
	ld (ix+058h),a		;127b   ; Y
	jr cartel_listo		;127e
cartel_fuera:		; El cartel ya ha salido: queda libre
	res 7,(ix+053h)		;1280   ; bit 7: ya no hay cartel
	ld a,0c0h		;1284   ; Y fuera de la pantalla
	ld (ix+054h),a		;1286   ; 192 lineas: debajo de la pantalla
	ld (ix+058h),a		;1289
cartel_listo:		; Lo manda a la VRAM el cuadro siguiente
	set 6,(ix+053h)		;128c
	ret			;1290

; ----------------------------------------------------------------------
; ===== COLCHONETA Y PERTIGA =====
; ----------------------------------------------------------------------
dibujos_colchoneta:		; La colchoneta de salto de altura y pertiga, en cuatro posiciones
	ld hl,0e14dh		;1291
	ld bc,01526h		;1294   ; 21 casillas de cesped
	call llena_plantilla		;1297   ; la plantilla
	ld hl,DATA_col_colchoneta		;129a   ; y sus colores
	ld de,02ba0h		;129d   ; sus colores
	ld bc,033a0h		;12a0
	call colorea_dos		;12a3
	ld de,00ba0h		;12a6   ; tercio de en medio
	call dibujos_colchoneta_de		;12a9
	ld de,013a0h		;12ac   ; y el de abajo
dibujos_colchoneta_de:		; Los dibujos de la colchoneta en DE
	call direccion_de		;12af
	ld b,0c0h		;12b2   ; 192 bytes
	call borra_b		;12b4
	ld hl,DATA_g_colchoneta		;12b7
	call desempaqueta_ram		;12ba   ; el borde de delante
	call desempaqueta_de		;12bd   ; y la parte lisa
	ld b,003h		;12c0   ; tres copias corridas
L_12C2:
	exx			;12c2
	call colchoneta_a_vram		;12c3
	call corre_2_colchoneta		;12c6
	exx			;12c9   ; otra
	djnz L_12C2		;12ca
colchoneta_a_vram:		; Los 64 bytes de ocho caracteres
	ld b,040h		;12cc   ; se manda
	jp manda_buffer		;12ce
corre_2_colchoneta:		; Corre el borde dos puntos
	call corre_1_colchoneta		;12d1   ; dos veces
corre_1_colchoneta:		; Un punto, metiendo unos por la izquierda
	ld ix,0e060h		;12d4
	ld b,018h		;12d8
L_12DA:
	ld a,(ix+000h)		;12da   ; la linea
	and a			;12dd
	jr z,L_12E9		;12de   ; las lineas vacias se quedan como estan
	scf			;12e0   ; la colchoneta es maciza
	rr (ix+000h)		;12e1   ; de la izquierda a la derecha
	rr (ix+018h)		;12e5
L_12E9:
	inc ix		;12e9   ; la que sigue
	djnz L_12DA		;12eb
	ret			;12ed
coloca_colchoneta:		; La colchoneta va detras del liston
	ld a,(0e030h)		;12ee
	bit 2,a		;12f1   ; aun no se ha pintado la anterior
	ret nz			;12f3   ; esperan a que se pinte
	ld a,(ix+052h)		;12f4   ; la X del liston
	sub 0e8h		;12f7   ; 24 puntos a la derecha del liston
	ret nc			;12f9   ; todavia no se ve
	ld d,a			;12fa   ; lo que asoma
	ld e,008h		;12fb
	call dibujo_corrido		;12fd   ; ocho caracteres por dibujo
	ld hl,01a00h		;1300   ; fila 16
	ld e,0c8h		;1303
	call direccion_columna		;1305   ; su direccion
	ld (0e290h),hl		;1308
	ld a,d			;130b
	exx			;130c
	ld hl,0e153h		;130d   ; la plantilla
	ld b,006h		;1310   ; siete columnas como mucho
	call columnas_visibles		;1312
	ld a,003h		;1315   ; tres filas
	ld b,007h		;1317
	ld de,DATA_colchoneta_plantilla		;1319   ; los nombres
	call monta_plantilla		;131c
	ld hl,0e030h		;131f   ; 0xE030
	set 2,(hl)		;1322   ; lista para pintar
	ret			;1324

; ----------------------------------------------------------------------
; DATOS colchoneta_plantilla: Nombres de la colchoneta, por columnas
;   0x1325..0x133a  (21 bytes)
DATA_colchoneta_plantilla:
	defb 074h,075h,076h	; 1325
	defb 074h,075h,076h	; 1328
	defb 074h,075h,076h	; 132b
	defb 074h,075h,076h	; 132e
	defb 074h,075h,076h	; 1331
	defb 077h,078h,076h	; 1334
	defb 07ah,07bh,079h	; 1337

; ======================================================================
; CODIGO 0x133a..0x139f  (101 bytes)
; ======================================================================


salta_segun_prueba:		; Salta a la rutina que le toca a la prueba en la tabla HL
	rst 8			;133a
salta_por_tabla:		; Salta a la entrada A de la tabla HL
	ld c,a			;133b
	ld b,000h		;133c
	add hl,bc			;133e   ; la prueba, dos veces
	add hl,bc			;133f
	ld a,(hl)			;1340   ; la direccion
	inc hl			;1341
	ld h,(hl)			;1342
	ld l,a			;1343   ; HL = la rutina
salta_a_hl:		; `jp (hl)`: un `call` aqui es un `call (hl)`
	jp (hl)			;1344
dibujos_pertiga_baja:		; Los tres caracteres de la pertiga bajada
	ld hl,DATA_g_pertiga_baja		;1345
	jr tres_franjas		;1348   ; y el resto es comun
decorado_pertiga:		; Liston, colchoneta y la pertiga levantada
	call decorado_altura		;134a
	call colores_pertiga		;134d   ; colores de la pertiga
	ld hl,0e031h		;1350
	set 7,(hl)		;1353   ; bit 7 de 0xE031: pintarla
	ld hl,DATA_col_pertiga_mano		;1355   ; colores de la pertiga sobre el cesped en los dos tercios de abajo
	push hl			;1358
	ld de,02ac8h		;1359   ; tercio de en medio, caracteres 0x59 a 0x5E
	call colorea		;135c
	pop hl			;135f
	ld de,032c8h		;1360   ; y tercio de abajo
	call colorea		;1363
	ld hl,DATA_g_pertiga_alta		;1366   ; los tres caracteres de la pertiga levantada
tres_franjas:		; Repite tres veces los cinco bytes de HL, para que la franja siga de un caracter a otro
	exx			;1369
	ld b,020h		;136a   ; 32 bytes a cero
	call borra_b		;136c
	ld de,0e050h		;136f   ; desde el principio
	exx			;1372
	ld b,003h		;1373   ; tres caracteres
L_1375:
	push hl			;1375
	exx			;1376
	pop hl			;1377
	ld bc,00005h		;1378   ; cinco bytes
	ldir		;137b
	ex de,hl			;137d
	ld c,007h		;137e   ; y siete en blanco
	add hl,bc			;1380
	ex de,hl			;1381   ; HL + 7
	exx			;1382
	djnz L_1375		;1383
	ld de,00ab0h		;1385   ; en el tercio de en medio
	call franja_triple		;1388
	ld de,012b0h		;138b   ; y en el de abajo
franja_triple:		; Tres copias seguidas: dos llamadas y la propia rutina
	call direccion_de		;138e
	call franja_a_vram		;1391   ; dos veces
	call franja_a_vram		;1394
franja_a_vram:		; Tres caracteres
	ld hl,0e054h		;1397   ; salta los cuatro primeros
	ld b,018h		;139a
	jp manda_bytes		;139c

; ----------------------------------------------------------------------
; DATOS g_pertiga_baja: Cinco lineas de una raya que baja hacia la derecha
;   0x139f..0x13a4  (5 bytes)
DATA_g_pertiga_baja:
	defb 0c0h,070h,01ch,007h,001h	; 139f

; ----------------------------------------------------------------------
; DATOS g_pertiga_alta: Las mismas al reves: sube hacia la derecha
;   0x13a4..0x13a9  (5 bytes)
DATA_g_pertiga_alta:
	defb 003h,00eh,038h,0e0h,080h	; 13a4

; ======================================================================
; CODIGO 0x13a9..0x1602  (601 bytes)
; ======================================================================


pinta_salida:		; Escribe READY, SET, GO o blanco en la fila 7
	res 2,(hl)		;13a9
	ld hl,(0e294h)		;13ab   ; 0xE294: la palabra que toca
	ld de,018eeh		;13ae   ; fila 7, columna 14
	ld bc,00005h		;13b1
	call copia_a_vram		;13b4
	ld (0e294h),hl		;13b7   ; y queda apuntada la siguiente
	ret			;13ba
quita_liston:		; El liston ha caido: borra el palo y deja los postes
	res 3,(hl)		;13bb
	ld de,00ca0h		;13bd   ; los caracteres del tercio de en medio
	call quita_liston_de		;13c0
	ld de,014a0h		;13c3   ; y los del de abajo
quita_liston_de:		; Lee 144 bytes de la VRAM, quita el palo y los vuelve a escribir
	push de			;13c6
	ld b,090h		;13c7   ; 144: los 18 caracteres del dibujo de ahora
	ld hl,0e050h		;13c9
	push hl			;13cc   ; se usa tres veces
	push hl			;13cd
	ld a,e			;13ce   ; direccion para leer
	out (099h),a		;13cf
	ld a,d			;13d1
	out (099h),a		;13d2
	ex (sp),hl			;13d4   ; da tiempo al VDP
	ex (sp),hl			;13d5
L_13D6:
	ld c,098h		;13d6   ; de la VRAM a la RAM
	ini		;13d8   ; un byte
	jr nz,L_13D6		;13da
	pop hl			;13dc
	ld b,030h		;13dd   ; 48 lineas
L_13DF:
	ld a,(hl)			;13df   ; la columna de la izquierda: solo el poste
	and 0e0h		;13e0
	ld (hl),a			;13e2
	inc hl			;13e3
	djnz L_13DF		;13e4
	ld hl,0e09ch		;13e6   ; la columna derecha
	ld b,030h		;13e9
L_13EB:
	ld a,(hl)			;13eb   ; y la de la derecha
	and 01ch		;13ec
	ld (hl),a			;13ee   ; solo el poste de delante
	inc hl			;13ef
	djnz L_13EB		;13f0
	pop hl			;13f2   ; lo devuelve
	ld c,090h		;13f3
	pop de			;13f5
copia_bc_a_vram:		; BC bytes de HL a DE en la VRAM
	jp copia_a_vram		;13f6   ; y vuelve por el `ret` de esa rutina
empieza_pertiga:		; La pertiga se clava: prepara 64 caracteres para dibujarla
	res 5,(hl)		;13f9
	ld hl,DATA_borra_pertiga		;13fb
	call cuatro_filas_2		;13fe   ; borra la pertiga bajada
	call colores_logotipo_2		;1401   ; colores
	ld hl,01946h		;1404   ; fila 10, columna 6
	ld de,00808h		;1407   ; ocho filas de ocho
	ld a,0bfh		;140a   ; desde el caracter 0xC0
	ex af,af'			;140c
	jp numera_rectangulo		;140d
pinta_pertiga_alta:		; La pertiga levantada, al empezar la carrera
	res 7,(hl)		;1410
	ld hl,DATA_pertiga_alta		;1412
cuatro_filas_1:		; Cuatro filas de tres caracteres en la columna 11
	ld de,0198bh		;1415   ; fila 12, columna 11
	ld b,004h		;1418
L_141A:
	push bc			;141a
	push de			;141b
	ld bc,00003h		;141c   ; tres casillas
	call copia_a_vram		;141f
	pop de			;1422
	ex de,hl			;1423   ; DE + 30
	ld c,01eh		;1424   ; 30: una fila mas abajo y dos columnas a la izquierda
	add hl,bc			;1426
	ex de,hl			;1427
	pop bc			;1428
	djnz L_141A		;1429
	ret			;142b
baja_pertiga:		; La pertiga baja: cambia los dibujos, borra la levantada y pinta la bajada
	res 6,(hl)		;142c
	call dibujos_pertiga_baja		;142e
	ld hl,DATA_fondo_pertiga_alta		;1431
	call cuatro_filas_1		;1434
	ld hl,DATA_pertiga_baja		;1437   ; la bajada
cuatro_filas_2:		; Cuatro filas de tres caracteres en la columna 5, cada una dos columnas mas a la derecha
	ld de,019c5h		;143a   ; fila 14, columna 5
	ld b,004h		;143d
L_143F:
	push bc			;143f
	push de			;1440
	ld bc,00003h		;1441
	call copia_a_vram		;1444
	pop de			;1447
	ex de,hl			;1448
	ld c,022h		;1449   ; 34: una fila mas abajo y dos columnas a la derecha
	add hl,bc			;144b
	ex de,hl			;144c
	pop bc			;144d
	djnz L_143F		;144e
	ret			;1450
pinta_game_over:		; GAME OVER en la fila 7
	res 4,(hl)		;1451
	ld hl,DATA_t_game_over		;1453
	ld de,018f4h		;1456   ; fila 7, columna 20
	ld bc,00009h		;1459
	jr copia_bc_a_vram		;145c
pinta_0xE031:		; Dibuja lo que pida 0xE031: pertiga, liston, salida y GAME OVER
	ld hl,0e031h		;145e
	ld a,(hl)			;1461
	and a			;1462   ; nada
	ret z			;1463
	rla			;1464   ; bit 7: la pertiga levantada
	jr c,pinta_pertiga_alta		;1465
	rla			;1467   ; bit 6: la pertiga bajada
	jr c,baja_pertiga		;1468
	rla			;146a   ; bit 5: la pertiga clavada
	jr c,empieza_pertiga		;146b
	rla			;146d   ; bit 4: GAME OVER
	jr c,pinta_game_over		;146e
	rla			;1470   ; bit 3: el liston cae
	jp c,quita_liston		;1471
	rla			;1474   ; bit 2: READY, SET, GO
	jp c,pinta_salida		;1475
	bit 1,(hl)		;1478   ; bit 1: la postura siguiente de la pertiga
	ret z			;147a
	res 1,(hl)		;147b   ; 0xE031
	ld b,045h		;147d   ; 69 bytes: el dibujo y las variables a cero
	call borra_b		;147f
traza_pertiga:		; Dibuja la pertiga punto a punto: una recta con la inclinacion de 0xE12C y 0xE12E
	ld hl,(0e090h)		;1482   ; X, en 1/256
	ld de,(0e12ch)		;1485   ; lo que avanza por punto
	add hl,de			;1489
	ld (0e090h),hl		;148a
	ld d,h			;148d   ; X entera
	ld hl,(0e092h)		;148e   ; Y
	ld bc,(0e12eh)		;1491   ; lo que avanza
	add hl,bc			;1495
	ld (0e092h),hl		;1496
	ld e,h			;1499   ; Y entera
	ld hl,0e094h		;149a
	ld a,e			;149d
	rra			;149e   ; la fila de caracteres
	rra			;149f
L_14A0:
	rra			;14a0
	and 01fh		;14a1
	cp (hl)			;14a3   ; la misma que el punto anterior
	jr z,pone_punto		;14a4
	push de			;14a6   ; guarda el punto
	call manda_fila_hl		;14a7   ; manda la que estaba a medias
	call borra_64		;14aa   ; y limpia el sitio
	pop de			;14ad
pone_punto:		; Enciende un punto en la fila de 64 puntos
	ld a,037h		;14ae   ; 55 - X: la pertiga va de derecha a izquierda
	sub d			;14b0   ; D = la columna
	ld d,a			;14b1
	and 0f8h		;14b2   ; el caracter
	ld b,a			;14b4
	ld a,e			;14b5   ; las filas, de abajo arriba
	cpl			;14b6   ; contando desde abajo
	and 007h		;14b7
	add a,b			;14b9
	ld c,a			;14ba
	ld a,d			;14bb   ; la X otra vez
	cpl			;14bc   ; el bit
	and 007h		;14bd
	inc a			;14bf
	ld b,a			;14c0   ; de 1 a 8
	xor a			;14c1
	scf			;14c2
L_14C3:
	rla			;14c3   ; el unico uno, a su sitio
	djnz L_14C3		;14c4
	ld hl,0e050h		;14c6
	add hl,bc			;14c9   ; esa linea de ese caracter
	or (hl)			;14ca   ; se suma a lo que habia
	ld (hl),a			;14cb   ; un punto mas
	ld hl,0e130h		;14cc   ; 0xE130: puntos que quedan
	dec (hl)			;14cf
	jr nz,traza_pertiga		;14d0   ; hasta el ultimo
	call manda_fila		;14d2   ; la ultima fila y una vacia
	call borra_64		;14d5
manda_fila:		; HL = la fila de caracteres que va
	ld hl,0e094h		;14d8   ; la fila que se manda
manda_fila_hl:		; Manda 64 bytes a la fila que toca, en los dos tercios
	inc (hl)			;14db
	ld a,(hl)			;14dc
	sub 009h		;14dd   ; solo hay ocho filas
	ret z			;14df   ; fuera del dibujo
	cpl			;14e0   ; de abajo arriba
	ld l,a			;14e1
	ld h,000h		;14e2
	ld b,006h		;14e4   ; por 64
L_14E6:
	add hl,hl			;14e6   ; por dos, seis veces
	djnz L_14E6		;14e7
	ex de,hl			;14e9
	ld hl,00e00h		;14ea   ; caracteres 0xC0 en adelante
	add hl,de			;14ed
	push hl			;14ee
	ld hl,01600h		;14ef   ; y el de abajo
	add hl,de			;14f2
	ex de,hl			;14f3
	call b64_a_vram		;14f4   ; una
	pop de			;14f7   ; y la otra
b64_a_vram:		; 64 bytes de 0xE050 a DE en la VRAM
	ld hl,0e050h		;14f8
	ld c,040h		;14fb   ; 64
	jp copia_a_vram		;14fd
borra_64:		; 64 bytes a cero
	ld b,040h		;1500
borra_b:		; B bytes a cero desde 0xE050
	ld hl,0e050h		;1502
	xor a			;1505   ; cero
L_1506:
	ld (hl),a			;1506
	inc hl			;1507
	djnz L_1506		;1508   ; B veces
	ret			;150a

; ----------------------------------------------------------------------
; ===== MENUS Y CAMBIOS DE PANTALLA =====
; ----------------------------------------------------------------------
va_a_repetir:		; Vuelve a empezar con la rutina de 0xE2F9: la misma prueba, o la primera desde la portada
	ld hl,(0e2f9h)		;150b
	jr va_a_hl		;150e   ; las dos acaban igual
va_a_siguiente:		; Vuelve a empezar con la rutina de 0xE2FB: la prueba siguiente
	ld hl,(0e2fbh)		;1510
va_a_hl:		; Apaga la pantalla, borra las variables y salta a HL
	ld a,(0e2f7h)		;1513
	and a			;1516   ; que modo
	ld bc,002b0h		;1517   ; competicion: borra hasta 0xE2DE
	jr z,apaga_y_salta		;151a   ; competicion
	ld c,0c2h		;151c   ; practica: tambien los totales
apaga_y_salta:		; Borra BC bytes desde 0xE02F y vuelve a la direccion HL, puesta en la pila
	ex (sp),hl			;151e   ; HL queda en la pila: a donde ira el `ret`
	call borra_variables		;151f   ; las variables
	call apaga		;1522   ; apaga la pantalla y calla
	ld de,01b00h		;1525   ; quita los 32 sprites
	ld bc,080c0h		;1528   ; 128 bytes a 192: fuera de la pantalla
	jp llena_vram		;152b   ; y al volver, salta a HL
va_a_intento:		; Intento siguiente: borra menos variables y salta a 0xE2DC
	ld hl,(0e2dch)		;152e
	ld bc,002a7h		;1531   ; deja 0xE2D7 y lo que sigue
	jr apaga_y_salta		;1534
fin_decatlon:		; GAME OVER: RETURN empieza otro decatlon y SELECT vuelve a encender el juego
	call lee_tecla		;1536
	ret nz			;1539   ; otra tecla: nada
	ld hl,(0e2fbh)		;153a   ; 0xE2FB
	ld bc,002c8h		;153d   ; borra tambien los totales y el numero de prueba
	jr c,apaga_y_salta		;1540   ; RETURN: a la prueba 1 con los mismos jugadores
	rst 0			;1542   ; SELECT: como al encender
espera_return:		; En practica, espera a RETURN para dar la salida
	call lee_tecla		;1543
	ret nz			;1546   ; no es RETURN
	ret nc			;1547
	res 2,(hl)		;1548   ; bit 2 de 0xE035
	jp ready		;154a   ; ahora si: READY
menus:		; Atiende las teclas segun 0xE035
	ld hl,0e035h		;154d
	bit 4,(hl)		;1550   ; bit 4: GAME OVER
	jr nz,fin_decatlon		;1552   ; fin del decatlon
	ld a,(0e02eh)		;1554
	rla			;1557   ; bit 7 de 0xE02E: ya hay jugadores elegidos
	jr c,pide_modo		;1558
	bit 2,(hl)		;155a   ; bit 2: practica, esperando la salida
	jr nz,espera_return		;155c
	bit 3,(hl)		;155e   ; bit 3: portada
	ret z			;1560   ; en plena prueba no hay menu
	bit 7,(hl)		;1561   ; bit 7: ya se ha pedido el numero de jugadores
	jr nz,pide_jugadores		;1563   ; ya se ha pulsado algo
	call lee_tecla		;1565   ; una tecla
	ld b,a			;1568   ; A no es cero si hay tecla
	call mando_movido		;1569   ; o el mando
	or b			;156c   ; ninguna de las dos cosas
	ret z			;156d   ; nada
	set 7,(hl)		;156e   ; SELECT PLAYERS
	inc hl			;1570
	set 1,(hl)		;1571   ; bit 1 de 0xE036
	ret			;1573
pide_jugadores:		; Espera 1 o 2
	bit 5,(hl)		;1574
	jr z,elige_jugadores		;1576   ; ya se sabe cuantos son
pide_modo:		; Espera RETURN (competicion) o SELECT (practica)
	bit 5,(hl)		;1578
	jr z,pregunta_modo		;157a
	call lee_tecla		;157c   ; aun no se ha escrito la pregunta
	ret nz			;157f   ; ninguna de las dos teclas
	jr c,va_a_repetir		;1580   ; RETURN: 0xE2F7 a cero
	ld (0e2f7h),a		;1582   ; SELECT: 0xE2F7 distinto de cero
	jr va_a_siguiente		;1585   ; a la primera prueba
elige_jugadores:		; La tecla 1 o la 2
	call lee_tecla		;1587
	cp 002h		;158a   ; la tecla 1
	ld b,001h		;158c
	jr z,guarda_jugadores		;158e   ; uno
	cp 008h		;1590   ; la tecla 2
	ret nz			;1592   ; otra tecla
	inc b			;1593   ; dos jugadores
guarda_jugadores:		; 0xE2FD: uno o dos
	ld a,b			;1594
	ld (0e2fdh),a		;1595
pregunta_modo:		; SELECT GAME OR PRACTICE
	set 5,(hl)		;1598
	inc hl			;159a
	set 0,(hl)		;159b   ; bit 0 de 0xE036
	ret			;159d
mando_movido:		; A distinto de cero si alguno de los dos mandos se mueve o pulsa
	exx			;159e
	ld hl,0e3c1h		;159f   ; los dos mandos
	ld a,(hl)			;15a2
	inc hl			;15a3
	or (hl)			;15a4
	and 03fh		;15a5   ; sentidos y botones
	exx			;15a7
	ret			;15a8
lee_tecla:		; A = la tecla. Z y sin acarreo: SELECT. Z y con acarreo: RETURN
	exx			;15a9
	ld hl,0e29fh		;15aa   ; 0xE29F: la tecla nueva
	ld a,(0e2a0h)		;15ad   ; 0xE2A0 no la escribe nadie: siempre cero
	or (hl)			;15b0
	exx			;15b1
	cp 009h		;15b2   ; SELECT
	ret z			;15b4
	cp 006h		;15b5   ; RETURN
	scf			;15b7   ; sin tocar el Z
	ret			;15b8

; ----------------------------------------------------------------------
; ===== LO QUE HACEN LOS GUIONES =====
; ----------------------------------------------------------------------
da_la_salida:		; READY, o en la practica espera a RETURN antes de darla
	ld a,(0e2f7h)		;15b9
	and a			;15bc   ; competicion
	jr z,ready		;15bd
	rst 28h			;15bf   ; en las pruebas de campo no hace falta
	jr nz,ready		;15c0   ; en las de campo, READY no se usa
	inc hl			;15c2   ; bit 2 de 0xE035: espera a RETURN
	set 2,(hl)		;15c3
	ret			;15c5
ready:		; Empieza la cuenta: READY en el cuadro siguiente
	ld a,001h		;15c6
	ld (0e044h),a		;15c8   ; 0xE044
	ld hl,DATA_t_salida		;15cb   ; "READY"
	ld (0e294h),hl		;15ce   ; 0xE294: la primera palabra
	ld hl,0e2b2h		;15d1   ; 0xE2B2
	ld (hl),003h		;15d4   ; los dos cronos a la vista
	jr enciende_cronos		;15d6
espera_salida_1:		; Prueba de campo, jugador 1: listo para salir
	ld hl,0e2b2h		;15d8
	set 0,(hl)		;15db   ; bit 0: su crono
	jr espera_mando		;15dd
espera_salida_2:		; Lo mismo para el jugador 2
	ld hl,0e2b2h		;15df
	set 1,(hl)		;15e2   ; bit 1: el suyo
espera_mando:		; Sale en cuanto mueva el mando
	ld hl,0e032h		;15e4
	set 7,(hl)		;15e7   ; bit 7 de 0xE032
enciende_cronos:		; La primera vez no: se escriben al salir
	ld hl,0e2dfh		;15e9
	bit 0,(hl)		;15ec   ; ya se habia hecho
	set 0,(hl)		;15ee   ; bit 0 de 0xE2DF: desde ahora la pantalla se monta sin el nombre de la prueba
	call nz,pinta_cronos		;15f0   ; pinta los que haya
	ret			;15f3
decorado_disco:		; El disco: un sprite
	ld hl,DATA_g_disco		;15f4
	jr sprite_lanzado		;15f7
decorado_peso:		; El peso
	ld hl,DATA_g_peso		;15f9
sprite_lanzado:		; Al sprite 0xF8, que es el que vuela
	ld de,03fc0h		;15fc   ; sprite 0xF8
	jp vram_desempaqueta		;15ff

; ----------------------------------------------------------------------
; DATOS g_disco: El disco, empaquetado
;   0x1602..0x160a  (8 bytes)
DATA_g_disco:
	defb 045h,018h,07eh,0ffh,07eh,018h,01bh,000h	; 1602  E.~.~...

; ----------------------------------------------------------------------
; DATOS g_peso: La bola del peso, empaquetada
;   0x160a..0x1612  (8 bytes)
DATA_g_peso:
	defb 045h,060h,0f0h,0f0h,0f0h,060h,01bh,000h	; 160a  E`...`..

; ======================================================================
; CODIGO 0x1612..0x179a  (392 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL OBJETO LANZADO =====
; ----------------------------------------------------------------------
vuela:		; Mueve el objeto y prepara sus sprites
	call atleta_del_turno		;1612
	bit 7,(ix+05ch)		;1615   ; bit 7: hay objeto
	ret z			;1619
	ld a,(0e2b1h)		;161a   ; cuadros de vuelo
	and a			;161d   ; ya ha caido
	ret z			;161e
	ld a,(ix+068h)		;161f
	and 0c0h		;1622   ; el cuadro anterior aun no se ha pintado
	ret nz			;1624
	ld de,0005ch		;1625
	add ix,de		;1628   ; IX = el objeto, que se mueve igual que un atleta
	ld c,000h		;162a   ; nada ha cambiado
	call mueve_cuerpo		;162c   ; gravedad, altura y avance
	dec c			;162f
	jp m,L_1674		;1630   ; no ha cambiado de punto
	call sprites_del_atleta		;1633   ; IY = los sprites
	ld l,(ix+00ah)		;1636   ; X
	ld h,(ix+006h)		;1639   ; Y
	ld a,(0e296h)		;163c   ; la postura de la jabalina
	push af			;163f   ; la postura
	add a,03bh		;1640   ; mas 0x3B
	rlca			;1642   ; por cuatro: el numero de sprite
	rlca			;1643
	ld c,a			;1644
	pop af			;1645
	sub 002h		;1646   ; menos 2, por cuatro: la segunda mitad va de 8 puntos mas arriba a 8 mas abajo
	rla			;1648
	rla			;1649
	and 0fch		;164a
	ld b,a			;164c
	ld a,002h		;164d   ; dos sprites como mucho
L_164F:
	ex af,af'			;164f
	ld (iy+00dh),h		;1650
	ld a,b			;1653   ; Y del segundo, segun la postura
	add a,h			;1654
	ld h,a			;1655
	ld (iy+00eh),l		;1656   ; X
	ld a,l			;1659
	add a,010h		;165a   ; el segundo, 16 puntos a la derecha
	ld l,a			;165c
	bit 6,(ix+000h)		;165d   ; bit 6: solo la jabalina usa los dos
	jr z,L_166A		;1661
	ld (iy+00fh),c		;1663
	ld (iy+010h),00fh		;1666   ; blanco
L_166A:
	add iy,de		;166a
	ex af,af'			;166c
	dec a			;166d
	jr nz,L_164F		;166e   ; el otro
	set 6,(ix+00ch)		;1670   ; lista para pintar
L_1674:
	set 7,(ix+00ch)		;1674   ; bit 7: colocado
	ret			;1678
mueve_cuerpo:		; La fisica de atletas y objetos, en 1/256 de punto. C = 1 si ha cambiado de punto
	ld e,(ix+001h)		;1679   ; gravedad
	ld d,(ix+002h)		;167c
	ld l,(ix+003h)		;167f   ; velocidad vertical
	ld h,(ix+004h)		;1682
	add hl,de			;1685   ; crece hacia abajo
	ld (ix+003h),l		;1686   ; nueva velocidad
	ld (ix+004h),h		;1689
	ld e,(ix+005h)		;168c   ; altura
	ld d,(ix+006h)		;168f
	add hl,de			;1692
	ld a,h			;1693   ; fila entera
	cp (ix+006h)		;1694
	call nz,ha_cambiado		;1697   ; ha cambiado de fila
	ld (ix+005h),l		;169a   ; la guarda
	ld (ix+006h),h		;169d
	ld e,(ix+007h)		;16a0   ; velocidad horizontal
	ld d,(ix+008h)		;16a3
	ld l,(ix+009h)		;16a6   ; X
	ld h,(ix+00ah)		;16a9   ; X de antes
	add hl,de			;16ac
	bit 0,(ix+000h)		;16ad   ; bit 0: puede irse por la izquierda
	jr z,L_16BF		;16b1   ; los atletas no se salen
	ld a,h			;16b3
	add a,020h		;16b4   ; a mas de 32 puntos fuera
	jp p,L_16BF		;16b6
	ld h,0e0h		;16b9   ; parado a 32 puntos de la izquierda
	set 2,(ix+000h)		;16bb   ; bit 2: fuera de la pantalla
L_16BF:
	ld (ix+009h),l		;16bf
	ld (ix+00ah),h		;16c2
	ld a,h			;16c5   ; columna entera
	cp (ix+00bh)		;16c6   ; la X con la que se pinto
	ret z			;16c9   ; la misma
	ld (ix+00bh),a		;16ca   ; para la proxima
ha_cambiado:		; bit 0 de C
	set 0,c		;16cd   ; la posicion ha cambiado
	ret			;16cf
pinta_objeto:		; Los dos sprites del objeto lanzado
	ld hl,0e1e8h		;16d0   ; 0xE1E8
	call pinta_objeto_hl		;16d3
	ld hl,0e258h		;16d6   ; 0xE258
pinta_objeto_hl:		; Ocho bytes a la tabla de atributos
	bit 7,(hl)		;16d9   ; colocado
	ret z			;16db   ; todavia no
	res 7,(hl)		;16dc
	bit 6,(hl)		;16de   ; y ha cambiado
	ret z			;16e0
	res 6,(hl)		;16e1
	inc hl			;16e3   ; los dos sprites
	ld bc,00008h		;16e4
	ld de,01b00h		;16e7   ; sprites 0 y 1
	jp copia_a_vram		;16ea

; ----------------------------------------------------------------------
; ===== CONSULTAS CORTAS =====
; ----------------------------------------------------------------------
turno_de:		; Acarreo si el turno es del jugador 1
	ld a,(0e2deh)		;16ed   ; se apunta al empezar el intento, asi que impar es el 1
	rra			;16f0
nada:		; Un `ret`: pruebas sin rutina
	ret			;16f1
un_jugador:		; Z si solo hay un jugador
	ld a,(0e2fdh)		;16f2
	dec a			;16f5   ; menos uno: Z si es uno
	ret			;16f6
bc_prueba:		; BC = la prueba en curso
	rst 8			;16f7
	ld c,a			;16f8
	ld b,000h		;16f9   ; B = 0
	ret			;16fb
sprites_del_atleta:		; IY = IX, DE = 4 y B = 12: para recorrer los sprites de un atleta
	ld de,00004h		;16fc   ; cuatro bytes por sprite
	ld b,00ch		;16ff   ; doce
	bit 6,(ix+000h)		;1701   ; y Z si es el atleta 1
	push ix		;1705
	pop iy		;1707
	ret			;1709   ; IY = IX
x_de_la_linea:		; DE = la X en la pantalla de la linea que se acerca
	ld e,(ix+016h)		;170a
	ld d,(ix+017h)		;170d
	ret			;1710

; ----------------------------------------------------------------------
; ===== DESCANSO DE LA PANTALLA Y PAUSA =====
; ----------------------------------------------------------------------
cuenta_descanso:		; Una vez por minuto. A los 60 minutos sin tocar nada apaga la pantalla
	ld a,03ch		;1711   ; otro minuto
	ld (0e04ah),a		;1713
	ld hl,0e2f8h		;1716   ; 0xE2F8: minutos que quedan
	dec (hl)			;1719   ; aun quedan
	ret nz			;171a
pausa:		; Tecla 0: apaga la pantalla y se queda aqui hasta que se mueva un mando o se vuelva a pulsar el 0
	call apaga		;171b   ; a oscuras
	ld hl,00000h		;171e   ; olvida la tecla
	ld (0e29fh),hl		;1721
pausa_espera:		; Mira los mandos y las teclas de vez en cuando
	ld hl,02000h		;1724   ; 8.192 vueltas
L_1727:
	dec hl			;1727   ; una espera corta
	ld a,h			;1728
	or l			;1729
	jr nz,L_1727		;172a
	call lee_entradas		;172c
	call mando_movido		;172f
	jr nz,enciende		;1732   ; un mando
	call lee_tecla		;1734
	cp 005h		;1737   ; el 0 otra vez
	jr nz,pausa_espera		;1739
	ld bc,001c2h		;173b   ; vuelve la imagen
	call pone_registro		;173e
pausa_suelta:		; Espera a que se suelte el 0
	call lee_entradas		;1741
	ld hl,0e3c3h		;1744   ; la tecla de ahora mismo
	ld a,(0e3c4h)		;1747
	or (hl)			;174a
	and 00fh		;174b
	cp 005h		;174d   ; sigue pulsado
	jr z,pausa_suelta		;174f
enciende:		; Enciende la pantalla
	ld bc,001e2h		;1751   ; imagen, interrupciones y sprites de 16x16
	call pone_registro		;1754
	in a,(099h)		;1757   ; borra el aviso del VDP
reinicia_descanso:		; 60 minutos por delante
	ld a,03ch		;1759
	ld (0e04ah),a		;175b   ; 60 segundos
	ld (0e2f8h),a		;175e   ; y 60 minutos
	ret			;1761
teclas_de_control:		; SELECT y RETURN en la practica, 0 pausa y STOP reinicia
	call lee_tecla		;1762
	jr z,practica		;1765   ; SELECT o RETURN
	cp 005h		;1767   ; el 0
	jr z,pausa		;1769
	cp 00fh		;176b   ; STOP
	jp z,00000h		;176d   ; ejecuta la cabecera del cartucho y vuelve a empezar
	call mando_movido		;1770   ; mover el mando tambien aplaza el descanso
	jr nz,reinicia_descanso		;1773   ; alguien juega
	ret			;1775   ; nadie toca nada
practica:		; En la practica, SELECT pasa de prueba y RETURN la repite cuando ha acabado
	ex af,af'			;1776
	ld a,(0e2f7h)		;1777   ; 0xE2F7
	and a			;177a   ; en la competicion no hacen nada
	ret z			;177b
	ex af,af'			;177c
	jp nc,va_a_siguiente		;177d   ; SELECT
	ld a,(0e035h)		;1780   ; RETURN solo con la prueba acabada
	rra			;1783   ; bit 0 de 0xE035
	ret nc			;1784
	jp va_a_repetir		;1785
pide_sonido:		; Lanza el sonido que haya en 0xE2FE
	ld hl,0e2feh		;1788
	ld a,(hl)			;178b
	and a			;178c   ; ninguno
	ret z			;178d
	ld (hl),000h		;178e   ; para no repetirlo
	dec a			;1790   ; 1 es el sonido 0
	jp sonido_pide		;1791

; ----------------------------------------------------------------------
; ===== LOS ATLETAS: COLOCARLOS =====
; ----------------------------------------------------------------------
coloca_atletas:		; Coloca los atletas con el guion de la prueba (tabla 0x1798, la prueba 1 en 0x179A)
	ld hl,01798h		;1794
	jp salta_segun_prueba		;1797

; ----------------------------------------------------------------------
; DATOS tabla_colocar: Las diez pruebas
;   0x179a..0x17ae  (20 bytes)
DATA_tabla_colocar:
	defw 01b17h	; 179a  -> coloca_carrera
	defw 01d2dh	; 179c  -> coloca_longitud
	defw 01d66h	; 179e  -> coloca_peso
	defw 01dc5h	; 17a0  -> coloca_salto_altura
	defw 01b17h	; 17a2  -> coloca_carrera
	defw 01b17h	; 17a4  -> coloca_carrera
	defw 01d5fh	; 17a6  -> coloca_disco
	defw 01dc0h	; 17a8  -> coloca_salto_pertiga
	defw 01e75h	; 17aa  -> coloca_jabalina
	defw 01b17h	; 17ac  -> coloca_carrera

; ======================================================================
; CODIGO 0x17ae..0x1a0a  (604 bytes)
; ======================================================================


atletas_portada:		; En la portada los dos corren en el sitio
	ld a,001h		;17ae   ; postura 1: correr
	call sprites_1		;17b0
	ld a,001h		;17b3
	call sprites_2		;17b5   ; tambien el 2
	ld hl,DATA_ficha_1		;17b8
	ld de,0e180h		;17bb   ; jugador 1
	ld c,00fh		;17be   ; quince bytes
	ldir		;17c0
	ld hl,DATA_ficha_2		;17c2
	ld de,0e1f0h		;17c5   ; jugador 2
	push de			;17c8
	ld c,00fh		;17c9
	ldir		;17cb
	pop hl			;17cd
	set 6,(hl)		;17ce   ; bit 6: es el atleta 2, el de la calle de arriba
	ld a,050h		;17d0
	ld (0e190h),a		;17d2   ; velocidad 80
	ld (0e200h),a		;17d5
	ret			;17d8
sprites_1:		; Pone la postura A y los doce sprites del atleta 1, del dibujo 0x30 en adelante
	ld hl,0e19bh		;17d9   ; ix+27
	ld c,030h		;17dc
	jr numera_sprites		;17de
sprites_2:		; Lo mismo para el atleta 2, del 0x90 en adelante
	ld hl,0e20bh		;17e0   ; ix+27 del 2
	ld c,090h		;17e3
numera_sprites:		; Doce sprites con sus numeros de dibujo seguidos
	ld (hl),a			;17e5   ; la postura
	xor a			;17e6
	ld b,004h		;17e7
L_17E9:
	inc hl			;17e9   ; y cuatro variables a cero
	ld (hl),a			;17ea   ; dibujo, pendiente, espera y marcas
	djnz L_17E9		;17eb
	ld b,00ch		;17ed
	ld a,c			;17ef   ; primer dibujo
L_17F0:
	inc hl			;17f0
	inc hl			;17f1
	inc hl			;17f2
	ld (hl),a			;17f3   ; el dibujo
	add a,004h		;17f4   ; un sprite de 16x16 son cuatro
	inc hl			;17f6
	djnz L_17F0		;17f7   ; los doce
	ret			;17f9

; ----------------------------------------------------------------------
; ===== LOS ATLETAS: CADA CUADRO =====
; ----------------------------------------------------------------------
atletas:		; Los dos atletas: su guion, su postura y sus sprites
	ld ix,0e180h		;17fa
	call guion		;17fe   ; el guion
	call atleta		;1801   ; el atleta 1
	ld ix,0e1f0h		;1804
	call guion		;1808
atleta:		; Postura y posicion del atleta IX
	ld c,000h		;180b   ; y el atleta 2, que acaba en esta misma rutina
	call sprites_del_atleta		;180d
	bit 7,(ix+000h)		;1810   ; bit 7: esta en escena
	ret z			;1814   ; no esta
	ld a,(ix+01fh)		;1815
	and 0c0h		;1818   ; el cuadro anterior aun no se ha pintado
	ret nz			;181a   ; espera
	call anima		;181b   ; la postura
	bit 2,(ix+000h)		;181e   ; bit 2: fuera de la pantalla
	jr nz,recoloca		;1822   ; y ya no se mueve ni se dibuja
	call mueve_cuerpo		;1824   ; salto: altura y avance
	ld a,c			;1827
	and a			;1828   ; no se ha movido
	jr z,apunta_cambios		;1829   ; no hace falta
recoloca:		; Coloca los doce sprites
	ld a,(ix+01ah)		;182b   ; 0 a 3: de la postura depende como se reparten
	rlca			;182e
	rlca			;182f
	rlca			;1830
	ld e,a			;1831
	ld d,000h		;1832   ; DE = ocho veces el reparto
	ld hl,DATA_repartos		;1834   ; 24 bytes por reparto
	add hl,de			;1837
	add hl,de			;1838
	add hl,de			;1839   ; a los registros alternativos
	exx			;183a
	ld a,(0e2d6h)		;183b   ; 0xE2D6: desplazamiento de todo el atleta
	ld c,a			;183e
	ld b,000h		;183f
	ld hl,DATA_desplazamientos		;1841   ; dos bytes por desplazamiento
	add hl,bc			;1844
	add hl,bc			;1845
	ld e,(hl)			;1846   ; en X
	inc hl			;1847
	ld d,(hl)			;1848   ; y en Y
	exx			;1849
	call sprites_del_atleta		;184a   ; IY = los sprites, DE = 4, B = 12
recoloca_sprite:		; Un sprite: X e Y del atleta, mas su sitio en el reparto, mas el desplazamiento
	ld a,(0e2aeh)		;184d   ; 32 si se usa el bit que los resta
	add a,(ix+00ah)		;1850   ; X del atleta
	add a,(hl)			;1853   ; su X en el reparto
	inc hl			;1854
	exx			;1855
	add a,e			;1856   ; y el desplazamiento
	exx			;1857
	ld (iy+021h),a		;1858   ; X del sprite
	ld a,(ix+006h)		;185b   ; Y del atleta
	add a,(hl)			;185e   ; su Y
	inc hl			;185f
	exx			;1860
	add a,d			;1861   ; y el desplazamiento
	exx			;1862
	ld (iy+020h),a		;1863   ; Y del sprite
	add iy,de		;1866   ; el siguiente
	djnz recoloca_sprite		;1868   ; doce
apunta_cambios:		; Bits 6 y 7 de ix+31: que hay que mandar a la VRAM
	bit 1,c		;186a   ; bit 1: dibujos nuevos
	jr nz,L_1876		;186c   ; bit 1
	bit 0,c		;186e
	ret z			;1870   ; no hay nada nuevo
	set 6,(ix+01fh)		;1871   ; solo la posicion
	ret			;1875
L_1876:
	set 7,(ix+01fh)		;1876   ; los dibujos tambien
	ret			;187a
anima:		; Pasa al dibujo siguiente de la postura cuando toca
	ld a,(ix+01eh)		;187b   ; cuadros que le quedan
	and a			;187e
	ret nz			;187f   ; aun no toca
	bit 1,(ix+01fh)		;1880   ; bit 1 de ix+31: dibujo fijo
	ret nz			;1884   ; no cambia
	bit 2,(ix+01fh)		;1885   ; bit 2: el atleta desaparece
	jr z,L_188F		;1889
	res 7,(ix+000h)		;188b   ; bit 7: fuera de escena
L_188F:
	bit 1,(ix+000h)		;188f   ; el paso va por tiempo
	jr nz,busca_dibujo		;1893   ; por tiempo
	ld l,(ix+012h)		;1895   ; lo recorrido
	ld e,l			;1898
	ld h,(ix+013h)		;1899
	ld d,h			;189c
	ld c,(ix+018h)		;189d   ; donde estaba al cambiar de dibujo
	ld b,(ix+019h)		;18a0
	sbc hl,bc		;18a3   ; lo que ha andado
	ld bc,00008h		;18a5   ; ocho puntos por dibujo
	sbc hl,bc		;18a8
	ret c			;18aa   ; menos de ocho
	ld (ix+018h),e		;18ab   ; de aqui en adelante
	ld (ix+019h),d		;18ae
busca_dibujo:		; Lee el dibujo que toca en la postura de ix+27
	ld e,(ix+01bh)		;18b1
	ld hl,DATA_posturas		;18b4   ; la lista de posturas
	ld d,000h		;18b7
	add hl,de			;18b9   ; dos bytes por postura
	add hl,de			;18ba
	ld a,(hl)			;18bb
	inc hl			;18bc
	ld h,(hl)			;18bd   ; HL = la lista
	ld l,a			;18be
	push hl			;18bf   ; el principio de la lista
	ld e,(ix+01ch)		;18c0   ; numero de dibujo
	add hl,de			;18c3   ; cinco bytes por dibujo
	add hl,de			;18c4
	add hl,de			;18c5
	add hl,de			;18c6
	add hl,de			;18c7
	inc e			;18c8   ; el siguiente
	ld a,(hl)			;18c9   ; cuantos cuadros dura
	bit 0,(ix+01fh)		;18ca   ; bit 0: la postura acaba de cambiar
	jr z,L_18D6		;18ce   ; no
	res 0,(ix+01fh)		;18d0
	ld a,0ffh		;18d4   ; empieza por el primero
L_18D6:
	cp 0fdh		;18d6   ; 0xFD, 0xFE y 0xFF no son duraciones
	jr c,pon_dibujo		;18d8   ; es una duracion
	jr nz,espera_otra		;18da   ; no es 0xFD
	ld b,001h		;18dc   ; 0xFD: de aqui se pasa a correr
	jr cambia_a		;18de   ; sin volver al principio
espera_otra:		; 0xFE: se queda en este dibujo hasta que pidan otra postura
	bit 5,(ix+01fh)		;18e0   ; bit 5: hay una pedida
	jr z,da_la_vuelta		;18e4   ; ninguna
	res 5,(ix+01fh)		;18e6
	ld (ix+01ch),d		;18ea   ; desde su primer dibujo
	ld b,(ix+01dh)		;18ed   ; cual
cambia_a:		; Sigue con la postura B
	ld (ix+01bh),b		;18f0
	pop hl			;18f3   ; se olvida la lista de antes
	jr busca_dibujo		;18f4
da_la_vuelta:		; 0xFF: vuelve al primer dibujo
	ld e,001h		;18f6   ; a por el segundo, que el primero sale ahora
	cp 0ffh		;18f8
	jp nz,L_19CC		;18fa   ; con 0xFE se deja como esta
	ex (sp),hl			;18fd   ; la direccion del primero
	ld a,(hl)			;18fe   ; la duracion del primero
pon_dibujo:		; Prepara el dibujo: duracion, piezas y colores
	ld (ix+01ch),e		;18ff   ; ix+28
	ld c,002h		;1902   ; C = 2: hay dibujos nuevos
	exx			;1904
	bit 1,(ix+000h)		;1905   ; el paso va por distancia: la duracion es la de la lista
	jr z,arma_atleta		;1909   ; por distancia
	ld c,a			;190b
	ld a,(ix+010h)		;190c   ; la velocidad
	rra			;190f   ; entre 16
	rra			;1910
	rra			;1911
	rra			;1912
	and 00fh		;1913   ; de 0 a 7
	ld h,a			;1915
	ld l,007h		;1916   ; siete cuadros mas
	ld a,(0e034h)		;1918   ; 0xE034
	bit 5,a		;191b   ; peso y disco: el doble, y hasta 15
	ld b,006h		;191d
	jr z,L_1924		;191f   ; no son peso ni disco
	add hl,hl			;1921
	ld b,00fh		;1922   ; si no, hasta 6
L_1924:
	ld a,c			;1924
	add a,l			;1925   ; duracion + 7 - velocidad / 16
	sub h			;1926
	cp b			;1927   ; el tope
	jr c,L_192B		;1928
	ld a,b			;192a
L_192B:
	ld (ix+01eh),a		;192b   ; cuanto mas corre, menos dura
arma_atleta:		; Las cuatro piezas del dibujo: donde estan sus sprites y de que color van
	ld de,0e2a1h		;192e   ; aqui se dejan los doce colores
	push de			;1931
	push ix		;1932
	bit 6,(ix+000h)		;1934   ; atleta 1
	ld ix,DATA_colores_1		;1938   ; las cuatro direcciones de sus piezas
	ld iy,0e280h		;193c
	ld a,003h		;1940   ; el pie que pisa suena distinto: sonido 2
	jr z,pon_pieza_a		;1942   ; A = el sonido
	ld ix,DATA_colores_2		;1944   ; atleta 2
	ld iy,0e288h		;1948
	inc a			;194c   ; sonido 3
pon_pieza_a:		; Primera pieza, cabeza y tronco: cuatro sprites
	ex af,af'			;194d
	ld hl,DATA_piezas_a		;194e
	call pieza		;1951   ; donde esta dibujada
	call colores_pieza		;1954   ; y sus cuatro colores
	exx			;1957
	ld a,(hl)			;1958   ; bits 7 y 6: 0, reparto normal
	and 0c0h		;1959
	jr z,pon_pieza_b		;195b
	ld a,001h		;195d   ; reparto 1
pon_pieza_b:		; Segunda pieza: dos sprites
	ld b,a			;195f   ; B = el reparto, de momento
	exx			;1960
	ld hl,DATA_piezas_b		;1961
	call pieza		;1964
	exx			;1967   ; el byte de la segunda pieza
	ld a,(hl)			;1968
	cp 03fh		;1969   ; 0x3F: no hay
	jr z,pon_pieza_c		;196b   ; no hay
	ld a,e			;196d   ; si la primera pieza era la 4 o la 6
	and 0fdh		;196e   ; E es la primera pieza
	cp 004h		;1970
	ld b,002h		;1972   ; reparto 2
	jr nz,pon_pieza_c		;1974   ; no es
	inc b			;1976   ; reparto 3
pon_pieza_c:		; Tercera pieza: dos sprites, o cuatro si no hay segunda
	exx			;1977
	ld hl,DATA_piezas_c		;1978
	call pieza		;197b
	call colores_pieza		;197e   ; y sus colores
	ld hl,DATA_piezas_d		;1981   ; cuarta pieza, las piernas: cuatro sprites
	call pieza		;1984
	call colores_pieza		;1987
	rst 8			;198a   ; la prueba
	and a			;198b   ; en la portada no suenan los pasos
	jr z,aplica_dibujo		;198c
	exx			;198e
	ld a,(hl)			;198f   ; el byte de las piernas
	exx			;1990
	cpl			;1991   ; para que los dos unos sean ceros
	and 0c0h		;1992   ; bits 7 y 6 de la ultima pieza: los dos a uno en los demas dibujos
	jr nz,aplica_dibujo		;1994   ; no toca
	ex af,af'			;1996   ; suena el paso
	ld (0e2feh),a		;1997   ; 0xE2FE
aplica_dibujo:		; Pone el reparto y los colores
	pop ix		;199a
	exx			;199c
	ld (ix+01ah),b		;199d   ; ix+26: el reparto
	exx			;19a0
	call sprites_del_atleta		;19a1   ; los sprites
	bit 4,(ix+01fh)		;19a4   ; bit 4: cual de las dos copias de dibujos se esta viendo
	ld c,030h		;19a8   ; el otro juego de dibujos: se escribe en el que no se ve
	jr nz,L_19AE		;19aa
	ld c,0d0h		;19ac
L_19AE:
	pop hl			;19ae
aplica_sprite:		; Un sprite: numero de dibujo y color
	ld a,(iy+022h)		;19af   ; que dibujo tenia
	add a,c			;19b2
	ld (iy+022h),a		;19b3   ; el otro
	ld a,(0e2adh)		;19b6   ; bit de los 32 puntos, si hace falta
	or (hl)			;19b9
	inc hl			;19ba   ; el siguiente color
	ld (iy+023h),a		;19bb   ; color
	add iy,de		;19be
	djnz aplica_sprite		;19c0
	exx			;19c2
	bit 7,a		;19c3   ; ha hecho falta
	jr z,L_19CC		;19c5   ; no
	ld a,020h		;19c7   ; entonces la X lleva 32 mas
	ld (0e2aeh),a		;19c9
L_19CC:
	pop hl			;19cc
	ret			;19cd
pieza:		; Busca la pieza en la tabla HL y guarda su direccion. Pieza 0x3F: ninguna
	exx			;19ce
	inc hl			;19cf   ; el byte que toca
	ld a,(hl)			;19d0   ; seis bits
	and 03fh		;19d1
	ld e,d			;19d3   ; E = el de antes, D = este
	ld d,a			;19d4
	exx			;19d5
	ld c,a			;19d6
	ld b,000h		;19d7
	add hl,bc			;19d9   ; dos bytes por pieza
	add hl,bc			;19da
	cp 03fh		;19db   ; no hay
	jr nz,L_19E2		;19dd
	ld hl,DATA_pieza_vacia		;19df   ; la palabra 0x19E5: alli hay un cero, el del `ld (iy+000h),a` de aqui debajo, que vale de dibujo vacio
L_19E2:
	ld a,(hl)			;19e2
	ld (iy+000h),a		;19e3   ; a la lista de direcciones
	inc iy		;19e6
	inc hl			;19e8
	ld a,(hl)			;19e9
	ld (iy+000h),a		;19ea   ; byte alto
	inc iy		;19ed
	ret			;19ef
colores_pieza:		; Copia los cuatro colores que dicen los bits 7 y 6 del dibujo
	ld l,(ix+000h)		;19f0   ; la lista de colores de la pieza
	ld h,(ix+001h)		;19f3
	inc ix		;19f6   ; la lista del color siguiente
	inc ix		;19f8
	exx			;19fa   ; el mismo byte
	ld a,(hl)			;19fb
	exx			;19fc
	rrca			;19fd   ; de 0 a 3, por cuatro
	rrca			;19fe
	rrca			;19ff
	rrca			;1a00
	and 00ch		;1a01
	ld c,a			;1a03   ; cual de los cuatro
	add hl,bc			;1a04
	ld c,004h		;1a05
	ldir		;1a07   ; cuatro sprites
	ret			;1a09

; ----------------------------------------------------------------------
; DATOS pieza_vacia: Apunta a 0x19E5, donde hay un cero en medio de una
;   instruccion
;   0x1a0a..0x1a0c  (2 bytes)
DATA_pieza_vacia:
	defw 019e5h	; 1a0a

; ----------------------------------------------------------------------
; DATOS colores_1: Donde estan los colores del atleta 1: primera pieza, las
;   dos de en medio y la ultima
;   0x1a0c..0x1a12  (6 bytes)
DATA_colores_1:
	defw 01a18h,01a38h,01a58h	; 1a0c  -> DATA_colores_1a DATA_colores_1b DATA_colores_1c

; ----------------------------------------------------------------------
; DATOS colores_2: Los del atleta 2
;   0x1a12..0x1a18  (6 bytes)
DATA_colores_2:
	defw 01a28h,01a48h,01a68h	; 1a12  -> DATA_colores_2a DATA_colores_2b DATA_colores_2c

; ----------------------------------------------------------------------
; DATOS colores_1a: Atleta 1, primera pieza: cuatro juegos de cuatro colores
;   0x1a18..0x1a28  (16 bytes)
DATA_colores_1a:
	defb 007h,00bh,001h,000h	; 1a18
	defb 00bh,001h,00bh,001h	; 1a1c
	defb 007h,00bh,007h,00bh	; 1a20
	defb 00bh,001h,007h,00bh	; 1a24

; ----------------------------------------------------------------------
; DATOS colores_2a: Atleta 2, primera pieza
;   0x1a28..0x1a38  (16 bytes)
DATA_colores_2a:
	defb 003h,00bh,001h,000h	; 1a28
	defb 00bh,001h,00bh,001h	; 1a2c
	defb 003h,00bh,003h,00bh	; 1a30
	defb 00bh,001h,003h,00bh	; 1a34

; ----------------------------------------------------------------------
; DATOS colores_1b: Atleta 1, segunda y tercera
;   0x1a38..0x1a48  (16 bytes)
DATA_colores_1b:
	defb 007h,00bh,007h,00bh	; 1a38
	defb 007h,00bh,00bh,001h	; 1a3c
	defb 00bh,001h,007h,00bh	; 1a40
	defb 00bh,00bh,007h,007h	; 1a44

; ----------------------------------------------------------------------
; DATOS colores_2b: Atleta 2, segunda y tercera
;   0x1a48..0x1a58  (16 bytes)
DATA_colores_2b:
	defb 003h,00bh,003h,00bh	; 1a48
	defb 003h,00bh,00bh,001h	; 1a4c
	defb 00bh,001h,003h,00bh	; 1a50
	defb 00bh,00bh,003h,003h	; 1a54

; ----------------------------------------------------------------------
; DATOS colores_1c: Atleta 1, cuarta pieza
;   0x1a58..0x1a68  (16 bytes)
DATA_colores_1c:
	defb 007h,00bh,007h,00bh	; 1a58
	defb 007h,00bh,00bh,001h	; 1a5c
	defb 00bh,001h,007h,00bh	; 1a60
	defb 007h,00bh,007h,00bh	; 1a64

; ----------------------------------------------------------------------
; DATOS colores_2c: Atleta 2, cuarta pieza
;   0x1a68..0x1a78  (16 bytes)
DATA_colores_2c:
	defb 003h,00bh,003h,00bh	; 1a68
	defb 003h,00bh,00bh,001h	; 1a6c
	defb 00bh,001h,003h,00bh	; 1a70
	defb 003h,00bh,003h,00bh	; 1a74

; ----------------------------------------------------------------------
; DATOS repartos: Cuatro repartos de doce sprites: X e Y de cada uno respecto
;   al atleta
;   0x1a78..0x1ad8  (96 bytes)
DATA_repartos:
	defb 008h,000h,008h,000h,008h,000h,000h,000h	; 1a78  ........
	defb 000h,010h,000h,010h,010h,010h,010h,010h	; 1a80  ........
	defb 000h,020h,000h,020h,010h,020h,010h,020h	; 1a88  . . . . 
	defb 000h,000h,000h,000h,010h,000h,010h,000h	; 1a90  ........
	defb 000h,010h,000h,010h,010h,010h,010h,010h	; 1a98  ........
	defb 000h,020h,000h,020h,010h,020h,010h,020h	; 1aa0  . . . . 
	defb 008h,000h,008h,000h,008h,000h,000h,000h	; 1aa8  ........
	defb 000h,010h,010h,010h,000h,010h,010h,010h	; 1ab0  ........
	defb 000h,020h,000h,020h,010h,020h,010h,020h	; 1ab8  . . . . 
	defb 000h,000h,000h,000h,010h,000h,010h,000h	; 1ac0  ........
	defb 000h,010h,010h,010h,000h,010h,010h,010h	; 1ac8  ........
	defb 000h,020h,000h,020h,010h,020h,010h,020h	; 1ad0  . . . . 

; ----------------------------------------------------------------------
; DATOS desplazamientos: Seis desplazamientos del atleta entero (0xE2D6), en X
;   e Y
;   0x1ad8..0x1ae4  (12 bytes)
DATA_desplazamientos:
	defb 000h,000h	; 1ad8
	defb 000h,0f8h	; 1ada
	defb 000h,003h	; 1adc
	defb 006h,001h	; 1ade
	defb 000h,0f6h	; 1ae0
	defb 000h,008h	; 1ae2

; ----------------------------------------------------------------------
; DATOS ficha_lanzador: Peso y disco: como la ficha 1, con la primera linea 64
;   puntos mas alla
;   0x1ae4..0x1af3  (15 bytes)
DATA_ficha_lanzador:
	defb 0a2h,000h,000h,000h,000h,000h,061h,000h,000h,000h,01eh,000h,016h,01bh,040h	; 1ae4  ......a.......@

; ----------------------------------------------------------------------
; DATOS ficha_1: Atleta 1: estado, gravedad, velocidad y altura (Y 0x61),
;   avance y X (0x1E), guion y distancia a la primera linea
;   0x1af3..0x1b02  (15 bytes)
DATA_ficha_1:
	defb 0a2h,000h,000h,000h,000h,000h,061h,000h,000h,000h,01eh,000h,016h,01bh,000h	; 1af3  ......a........

; ----------------------------------------------------------------------
; DATOS ficha_2: Atleta 2 en las carreras: igual, con la Y a 0x2F
;   0x1b02..0x1b11  (15 bytes)
DATA_ficha_2:
	defb 0a2h,000h,000h,000h,000h,000h,02fh,000h,000h,000h,01eh,000h,016h,01bh,000h	; 1b02  ....../........

; ----------------------------------------------------------------------
; DATOS ficha_marca_2: La raya del suelo de la calle de arriba, la del atleta
;   2: activa y a que altura
;   0x1b11..0x1b13  (2 bytes)
DATA_ficha_marca_2:
	defb 080h,048h	; 1b11

; ----------------------------------------------------------------------
; DATOS ficha_marca_1: La de la calle de abajo, la del atleta 1
;   0x1b13..0x1b15  (2 bytes)
DATA_ficha_marca_1:
	defb 080h,078h	; 1b13

; ----------------------------------------------------------------------
; DATOS ficha_liston: En altura y pertiga, el liston en lugar de la marca. El
;   tercer byte que se copia es la rutina de al lado
;   0x1b15..0x1b17  (2 bytes)
DATA_ficha_liston:
	defb 001h,000h	; 1b15

; ======================================================================
; CODIGO 0x1b17..0x1b40  (41 bytes)
; ======================================================================


coloca_carrera:		; 100, 400, 110 vallas y 1500 metros: los dos atletas y sus marcas
	ld de,DATA_guion_carrera_1		;1b17   ; el atleta 1
	call corredor_1		;1b1a   ; el guion y la ficha
	ld hl,0e046h		;1b1d   ; en 1500 metros
	call fondo_1500		;1b20
	call pon_marca_1		;1b23   ; la primera marca del suelo
	ld de,DATA_guion_carrera_2		;1b26   ; y su guion
	call corredor_2		;1b29   ; y el atleta 2
	ld hl,0e047h		;1b2c
	call fondo_1500		;1b2f   ; lo mismo
	jp pon_marca_2		;1b32
fondo_1500:		; En los 1500 metros se cansan menos
	rst 8			;1b35
	cp 00ah		;1b36
	ret nz			;1b38   ; en las demas nada
	set 4,(ix+000h)		;1b39   ; bit 4: se pierde velocidad siete veces mas despacio
	ld (hl),001h		;1b3d   ; la carrera empieza en el cuadro siguiente
	ret			;1b3f

; ----------------------------------------------------------------------
; DATOS guion_carrera_1: da_la_salida / esperar / postura 2 / fin_1 / se acabo
;   0x1b40..0x1b4a  (10 bytes)
DATA_guion_carrera_1:
	defb 003h	; 1b40
	defw 015b9h	; 1b41  -> da_la_salida
	defb 001h	; 1b43
	defb 002h,002h	; 1b44
	defb 003h	; 1b46
	defw 02775h	; 1b47  -> meta_1
	defb 000h	; 1b49

; ----------------------------------------------------------------------
; DATOS guion_carrera_2: esperar / postura 2 / fin_2 / se acabo
;   0x1b4a..0x1b51  (7 bytes)
DATA_guion_carrera_2:
	defb 001h	; 1b4a
	defb 002h,002h	; 1b4b
	defb 003h	; 1b4d
	defw 0278eh	; 1b4e  -> meta_2
	defb 000h	; 1b50

; ======================================================================
; CODIGO 0x1b51..0x1b56  (5 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LO QUE PASA CADA DIEZ METROS =====
; ----------------------------------------------------------------------
marca_1:		; El atleta 1 ha pasado una linea: prepara la siguiente
	ld hl,marca_1_sigue		;1b51   ; se le suman dos bytes por prueba
marca_1_sigue:		; La tabla empieza en la prueba 1; estos dos bytes son el `jr` que salta por encima
	jr $+85		;1b54

; ----------------------------------------------------------------------
; DATOS tabla_marca_1: Las diez pruebas, atleta 1
;   0x1b56..0x1b6a  (20 bytes)
DATA_tabla_marca_1:
	defw 01b77h	; 1b56  -> marca_100_1
	defw 01b93h	; 1b58  -> marca_jabalina_1
	defw 01b8eh	; 1b5a  -> marca_tiro_1
	defw 01bc5h	; 1b5c  -> marca_salto_1
	defw 01b7fh	; 1b5e  -> marca_400_1
	defw 01b6ah	; 1b60  -> marca_vallas_1
	defw 01b8eh	; 1b62  -> marca_tiro_1
	defw 01bc5h	; 1b64  -> marca_salto_1
	defw 01b93h	; 1b66  -> marca_jabalina_1
	defw 01b7bh	; 1b68  -> marca_1500_1

; ======================================================================
; CODIGO 0x1b6a..0x1bb1  (71 bytes)
; ======================================================================


marca_vallas_1:		; Vallas: la decima es la ultima
	call suma_valla_1		;1b6a   ; una mas
	jr z,pon_marca_1		;1b6d   ; ha sido la ultima
	ld de,0e1dch		;1b6f   ; otra valla
	ld hl,DATA_valla_1_ini		;1b72   ; la siguiente valla
	jr $+104		;1b75
marca_100_1:		; 100 metros
	ld c,001h		;1b77   ; 1 = 100
	jr L_1B7D		;1b79
marca_1500_1:		; 1500 metros
	ld c,015h		;1b7b
L_1B7D:
	jr marca_metros_1		;1b7d   ; y salta a lo comun
marca_400_1:		; 400 metros
	ld c,004h		;1b7f
marca_metros_1:		; Suma diez metros y pone cartel, salvo en la meta
	call suma_metros_1		;1b81
	jr z,pon_marca_1		;1b84   ; la meta no lleva cartel
pon_cartel_1:		; Pone el cartel de los metros
	ld hl,DATA_cartel_1_ini		;1b86
	ld de,0e1d3h		;1b89   ; el cartel
	jr $+111		;1b8c
marca_tiro_1:		; Peso y disco: de diez en diez desde cero
	call suma_metros_1		;1b8e
	jr pon_cartel_1		;1b91   ; siempre lleva cartel: aqui no hay meta
marca_jabalina_1:		; Longitud y jabalina: antes de saltar cuenta hacia atras
	rst 20h			;1b93
	bit 4,a		;1b94   ; bit 4: ya ha saltado o lanzado
	jr nz,marca_tiro_1		;1b96
	call resta_metros_1		;1b98   ; lo que falta para la linea
	jr nz,pon_cartel_1		;1b9b
pon_marca_1:		; Pone la raya del suelo y la prepara
	ld hl,DATA_ficha_marca_1		;1b9d
	call copia_marca_1		;1ba0
	jp raya_1		;1ba3   ; prepara la raya
marca_2:		; El atleta 2 ha pasado una linea
	ld hl,01bafh		;1ba6
marca_comun:		; 48 cuadros despues el boton vuelve a valer (reloj 0xE045)
	ld a,030h		;1ba9
	ld (0e045h),a		;1bab
	jp salta_segun_prueba		;1bae   ; con la prueba como indice

; ----------------------------------------------------------------------
; DATOS tabla_marca_2: Las diez pruebas, atleta 2
;   0x1bb1..0x1bc5  (20 bytes)
DATA_tabla_marca_2:
	defw 01be1h	; 1bb1  -> marca_100_2
	defw 01c04h	; 1bb3  -> marca_jabalina_2
	defw 01bffh	; 1bb5  -> marca_tiro_2
	defw 01c1ch	; 1bb7  -> marca_salto_2
	defw 01be9h	; 1bb9  -> marca_400_2
	defw 01bd2h	; 1bbb  -> marca_vallas_2
	defw 01bffh	; 1bbd  -> marca_tiro_2
	defw 01c1ch	; 1bbf  -> marca_salto_2
	defw 01c04h	; 1bc1  -> marca_jabalina_2
	defw 01be5h	; 1bc3  -> marca_1500_2

; ======================================================================
; CODIGO 0x1bc5..0x1ca9  (228 bytes)
; ======================================================================


marca_salto_1:		; Altura y pertiga: los metros que faltan; en cero, el liston
	call resta_metros_1		;1bc5
	jr nz,$-66		;1bc8
	ld hl,DATA_ficha_liston		;1bca   ; el liston en vez de la raya
copia_marca_1:		; A la ficha del atleta 1
	ld de,0e1d0h		;1bcd
	jr copia_3		;1bd0
marca_vallas_2:		; Las vallas del atleta 2
	call suma_valla_2		;1bd2
	jr z,pon_marca_2		;1bd5   ; la decima
	ld de,0e24ch		;1bd7
	ld hl,DATA_valla_2_ini		;1bda   ; la siguiente
copia_valla:		; Cuatro bytes
	ld c,004h		;1bdd
	jr copia_c		;1bdf
marca_100_2:		; 100 metros
	ld c,001h		;1be1   ; 1 = 100
	jr L_1BE7		;1be3
marca_1500_2:		; 1500 metros
	ld c,015h		;1be5   ; 1500
L_1BE7:
	jr marca_metros_2		;1be7
marca_400_2:		; 400 metros
	ld c,004h		;1be9   ; 400
marca_metros_2:		; Suma diez metros y pone cartel, salvo en la meta
	call suma_metros_2		;1beb
	jr z,pon_marca_2		;1bee   ; la meta
	ld hl,DATA_cartel_2_ini		;1bf0
	jr copia_cartel_2		;1bf3
pon_cartel_2:		; El cartel del atleta 2 en las pruebas de campo
	ld hl,DATA_cartel_2_campo		;1bf5
copia_cartel_2:		; A la ficha del atleta 2
	ld de,0e243h		;1bf8   ; ix+83 del 2
copia_9:		; Nueve bytes
	ld c,009h		;1bfb
	jr copia_c		;1bfd
marca_tiro_2:		; Peso y disco, atleta 2
	call suma_metros_2		;1bff
	jr pon_cartel_2		;1c02   ; siempre con cartel
marca_jabalina_2:		; Longitud y jabalina, atleta 2
	rst 20h			;1c04
	bit 4,a		;1c05
	jr nz,marca_tiro_2		;1c07
	call resta_metros_2		;1c09
	jr nz,pon_cartel_2		;1c0c   ; aun faltan
pon_marca_campo_2:		; En las de campo, en la misma calle que el 1
	ld hl,DATA_ficha_marca_1		;1c0e
	jr pon_marca_2_hl		;1c11
pon_marca_2:		; En las carreras, en la calle de arriba
	ld hl,DATA_ficha_marca_2		;1c13
pon_marca_2_hl:		; Copia la marca y la prepara
	call copia_marca_2		;1c16
	jp raya_2		;1c19   ; prepara la raya
marca_salto_2:		; Altura y pertiga, atleta 2
	call resta_metros_2		;1c1c
	jr nz,pon_cartel_2		;1c1f   ; aun faltan
	ld hl,DATA_ficha_liston		;1c21
copia_marca_2:		; A la ficha del atleta 2
	ld de,0e240h		;1c24
copia_3:		; Tres bytes
	ld c,003h		;1c27   ; los tres bytes
copia_c:		; C bytes de HL a DE
	ldir		;1c29
	ret			;1c2b
resta_metros_1:		; Diez metros menos. Z al llegar a la linea
	ld hl,0e2beh		;1c2c
	ld a,(hl)			;1c2f
	sub 010h		;1c30   ; BCD: 30, 20, 10, 0
	ld (hl),a			;1c32
	ret z			;1c33   ; en cero
	jr cartel_nuevo_1		;1c34
suma_valla_1:		; Una valla mas. Z tras la decima
	ld hl,0e2beh		;1c36
	inc (hl)			;1c39   ; 0xE2BE
	ld a,(hl)			;1c3a
	cp 00bh		;1c3b
	ret z			;1c3d   ; once: no hay mas
	jr cartel_nuevo_1		;1c3e
suma_metros_1:		; Diez metros mas. Z si son los de la meta (C, en centenas)
	ld hl,(0e2beh)		;1c40
	call mas_diez		;1c43
	ld (0e2beh),hl		;1c46   ; la cuenta nueva
	ld a,h			;1c49
	cp 013h		;1c4a   ; 1300: empieza el sprint
	ld hl,0e180h		;1c4c
	call z,sprint		;1c4f   ; se acaba la parte tranquila
	cp c			;1c52   ; 100, 400 o 1500
	ret z			;1c53   ; la meta
cartel_nuevo_1:		; Pide dibujar las cifras del cartel 1
	ld hl,0e036h		;1c54
	set 6,(hl)		;1c57   ; 0xE036, bit 6
	ret			;1c59
resta_metros_2:		; Lo mismo para el atleta 2
	ld hl,0e2c0h		;1c5a   ; 0xE2C0
	ld a,(hl)			;1c5d
	sub 010h		;1c5e   ; BCD: diez menos
	ld (hl),a			;1c60
	ret z			;1c61   ; en cero
	jr cartel_nuevo_2		;1c62
suma_valla_2:		; Una valla mas, atleta 2
	ld hl,0e2c0h		;1c64
	inc (hl)			;1c67   ; una mas
	ld a,(hl)			;1c68
	cp 00bh		;1c69
	ret z			;1c6b   ; no hay mas
	jr cartel_nuevo_2		;1c6c
suma_metros_2:		; Diez metros mas, atleta 2
	ld hl,(0e2c0h)		;1c6e
	call mas_diez		;1c71
	ld (0e2c0h),hl		;1c74
	ld a,h			;1c77
	cp 013h		;1c78   ; 1300
	ld hl,0e1f0h		;1c7a
	call z,sprint		;1c7d
	cp c			;1c80   ; 100, 400 o 1500
	ret z			;1c81   ; la meta
cartel_nuevo_2:		; Pide dibujar las cifras del cartel 2
	ld hl,0e036h		;1c82
	set 7,(hl)		;1c85   ; 0xE036, bit 7
	ret			;1c87
sprint:		; Ultimos 200 metros de los 1500: vuelve a cansarse como en las demas y sale SPRINT
	res 4,(hl)		;1c88
	bit 6,(hl)		;1c8a   ; atleta 1 o 2
	ld hl,0e037h		;1c8c
	jr nz,sprint_2		;1c8f
	set 0,(hl)		;1c91   ; 0xE037, bit 0
	ret			;1c93
sprint_2:		; El del atleta 2
	set 1,(hl)		;1c94   ; 0xE037, bit 1
	ret			;1c96
mas_diez:		; HL + 10 en BCD. A los 1300 el suelo pasa mas deprisa
	ld a,l			;1c97
	add a,010h		;1c98   ; en decimal
	daa			;1c9a
	ld l,a			;1c9b
	ld a,h			;1c9c
	adc a,b			;1c9d   ; lo que se lleve
	daa			;1c9e
	ld h,a			;1c9f
	cp 013h		;1ca0   ; 1300
	ret nz			;1ca2   ; aun no
	ld a,02fh		;1ca3   ; divisor 47 en vez de 69
	ld (0e2c2h),a		;1ca5
	ret			;1ca8

; ----------------------------------------------------------------------
; DATOS cartel_1_ini: Cartel del atleta 1: activo, y dos sprites (Y, X, dibujo
;   y color)
;   0x1ca9..0x1cb2  (9 bytes)
DATA_cartel_1_ini:
	defb 080h	; 1ca9
	defb 088h,000h,0c4h,00fh	; 1caa
	defb 0c0h,000h,0c0h,00fh	; 1cae

; ----------------------------------------------------------------------
; DATOS cartel_2_ini: Cartel del atleta 2 en las carreras
;   0x1cb2..0x1cbb  (9 bytes)
DATA_cartel_2_ini:
	defb 080h	; 1cb2
	defb 057h,000h,0cch,00fh	; 1cb3
	defb 0c0h,000h,0c8h,00fh	; 1cb7

; ----------------------------------------------------------------------
; DATOS cartel_2_campo: Cartel del atleta 2 en las de campo
;   0x1cbb..0x1cc4  (9 bytes)
DATA_cartel_2_campo:
	defb 080h	; 1cbb
	defb 088h,000h,0cch,00fh	; 1cbc
	defb 0c0h,000h,0c8h,00fh	; 1cc0

; ----------------------------------------------------------------------
; DATOS valla_1_ini: Valla de la calle de abajo: fila, X y estado
;   0x1cc4..0x1cc7  (3 bytes)
DATA_valla_1_ini:
	defb 078h,000h,082h	; 1cc4

; ----------------------------------------------------------------------
; DATOS valla_2_ini: Valla de la calle de arriba. El cuarto byte que se copia
;   es de lo que viene detras
;   0x1cc7..0x1cca  (3 bytes)
DATA_valla_2_ini:
	defb 048h,000h,082h	; 1cc7

; ======================================================================
; CODIGO 0x1cca..0x1d05  (59 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== COLOCAR A CADA ATLETA =====
; ----------------------------------------------------------------------
lanzador_1:		; Atleta 1 en peso y disco
	ld hl,DATA_ficha_lanzador		;1cca
	jr atleta_y_marca_1		;1ccd   ; y como los demas
saltador_1:		; Atleta 1 en las demas pruebas de campo
	ld hl,DATA_ficha_1		;1ccf
atleta_y_marca_1:		; Coloca al atleta y los metros del primer cartel
	call ficha_atleta_1		;1cd2
	jr primeros_metros		;1cd5   ; los metros del cartel
corredor_1:		; Atleta 1 en las carreras, sin postura
	ld a,000h		;1cd7   ; quieto hasta que haya guion
	ld hl,DATA_ficha_1		;1cd9
ficha_atleta_1:		; Copia la ficha HL, con el guion DE y la postura A
	push af			;1cdc   ; la postura
	push de			;1cdd   ; el guion
	ld de,0e180h		;1cde
	call copia_ficha		;1ce1   ; IX = el atleta
	pop hl			;1ce4
	ld (0e18ch),hl		;1ce5   ; el guion, en ix+12
	pop af			;1ce8
	jp sprites_1		;1ce9   ; postura y sprites
lanzador_2:		; Atleta 2 en peso y disco
	ld hl,DATA_ficha_lanzador		;1cec
	jr atleta_y_marca_2		;1cef   ; y como los demas
saltador_2:		; Atleta 2 en las demas de campo
	ld hl,DATA_ficha_1		;1cf1
atleta_y_marca_2:		; Coloca al atleta 2
	call ficha_atleta_2		;1cf4
primeros_metros:		; Los metros que faltan para la linea: 30 en longitud, 20 en altura, pertiga y jabalina, 0 en peso y disco
	ld hl,023ffh		;1cf7   ; la misma tabla que da la velocidad al rival en las carreras
	rst 30h			;1cfa
	ld l,a			;1cfb   ; sin centenas
	ld h,000h		;1cfc
	ld (0e2beh),hl		;1cfe   ; los del atleta 1
	ld (0e2c0h),hl		;1d01   ; y los del 2
	ret			;1d04

; ----------------------------------------------------------------------
; DATOS sin_uso_1D05: `ld hl,ficha_1 / jr 1D0D`: otra entrada a la rutina de
;   abajo que nadie llama ni apunta
;   0x1d05..0x1d0a  (5 bytes)
DATA_sin_uso_1D05:
	defb 021h,0f3h,01ah,018h,003h	; 1d05

; ======================================================================
; CODIGO 0x1d0a..0x1d42  (56 bytes)
; ======================================================================


corredor_2:		; Atleta 2 en las carreras
	ld hl,DATA_ficha_2		;1d0a
	ld a,000h		;1d0d
ficha_atleta_2:		; Copia la ficha HL en el atleta 2
	push af			;1d0f   ; la postura
	push de			;1d10   ; el guion
	ld de,0e1f0h		;1d11   ; ficha del atleta 2
	call copia_ficha		;1d14
	set 6,(ix+000h)		;1d17   ; bit 6: es el 2
	pop hl			;1d1b
	ld (0e1fch),hl		;1d1c   ; ix+12
	pop af			;1d1f
	jp sprites_2		;1d20   ; postura y sprites
copia_ficha:		; Quince bytes y la distancia a la primera linea
	push de			;1d23   ; la ficha
	ld c,00fh		;1d24
	ldir		;1d26   ; quince bytes
	pop ix		;1d28
	jp x_de_la_raya		;1d2a   ; y la primera raya
coloca_longitud:		; Salto de longitud: el atleta del turno
	call turno_de		;1d2d
	jr nc,L_1D3A		;1d30   ; es el turno del 2
	ld a,000h		;1d32   ; postura 0
	ld de,DATA_guion_longitud_1		;1d34
	jp saltador_1		;1d37
L_1D3A:
	ld a,000h		;1d3a   ; postura 0
	ld de,DATA_guion_longitud_2		;1d3c
	jp saltador_2		;1d3f

; ----------------------------------------------------------------------
; DATOS guion_longitud_1: espera_salida_1 / llama a guion_salto / fin_1 / se
;   acabo
;   0x1d42..0x1d4c  (10 bytes)
DATA_guion_longitud_1:
	defb 003h	; 1d42
	defw 015d8h	; 1d43  -> espera_salida_1
	defb 007h	; 1d45
	defw 01d56h	; 1d46  -> DATA_guion_salto
	defb 003h	; 1d48
	defw 0276dh	; 1d49  -> fin_1
	defb 000h	; 1d4b

; ----------------------------------------------------------------------
; DATOS guion_longitud_2: espera_salida_2 / llama a guion_salto / fin_2 / se
;   acabo
;   0x1d4c..0x1d56  (10 bytes)
DATA_guion_longitud_2:
	defb 003h	; 1d4c
	defw 015dfh	; 1d4d  -> espera_salida_2
	defb 007h	; 1d4f
	defw 01d56h	; 1d50  -> DATA_guion_salto
	defb 003h	; 1d52
	defw 02786h	; 1d53  -> fin_2
	defb 000h	; 1d55

; ----------------------------------------------------------------------
; DATOS guion_salto: esperar / si aun no ha saltado, a guion_pasado / esperar
;   / volver
;   0x1d56..0x1d5c  (6 bytes)
DATA_guion_salto:
	defb 001h	; 1d56
	defb 004h	; 1d57
	defw 01d5ch	; 1d58  -> DATA_guion_pasado
	defb 001h,008h	; 1d5a

; ----------------------------------------------------------------------
; DATOS guion_pasado: postura 2 / volver
;   0x1d5c..0x1d5f  (3 bytes)
DATA_guion_pasado:
	defb 002h,002h	; 1d5c
	defb 008h	; 1d5e

; ======================================================================
; CODIGO 0x1d5f..0x1d9e  (63 bytes)
; ======================================================================


coloca_disco:		; Disco: gira una vuelta mas larga
	ld a,001h		;1d5f
	ld (0e2b4h),a		;1d61   ; 0xE2B4 = 1
	jr coloca_tiro		;1d64   ; lo demas es comun
coloca_peso:		; Peso
	ld a,005h		;1d66
	ld (0e2d6h),a		;1d68   ; desplazamiento 5: ocho puntos mas abajo
coloca_tiro:		; Peso y disco: el atleta del turno
	call turno_de		;1d6b
	jr nc,coloca_tiro_2		;1d6e   ; es el turno del 2
	call postura_tiro		;1d70   ; 14 o 15
	ld de,DATA_guion_tiro_1		;1d73
	call lanzador_1		;1d76
	ld hl,001f8h		;1d79   ; dibujo 0xF8 en negro para el objeto que se lanza
	ld (0e1ebh),hl		;1d7c
	jp pon_marca_1		;1d7f   ; y la raya
postura_tiro:		; A = 14 en el peso y 15 en el disco
	ld a,(0e2b4h)		;1d82
	and a			;1d85
	ld a,00eh		;1d86
	ret z			;1d88   ; peso
	ld a,00fh		;1d89
	ret			;1d8b
coloca_tiro_2:		; El atleta 2
	call postura_tiro		;1d8c
	ld de,DATA_guion_tiro_2		;1d8f   ; su guion
	call lanzador_2		;1d92
	ld hl,001f8h		;1d95   ; dibujo 0xF8, negro
	ld (0e25bh),hl		;1d98   ; lo mismo en su ficha
	jp pon_marca_campo_2		;1d9b   ; la raya, en la misma calle

; ----------------------------------------------------------------------
; DATOS guion_tiro_1: espera_salida_1 / llama a guion_lanza / fin_1 / se acabo
;   0x1d9e..0x1da8  (10 bytes)
DATA_guion_tiro_1:
	defb 003h	; 1d9e
	defw 015d8h	; 1d9f  -> espera_salida_1
	defb 007h	; 1da1
	defw 01db2h	; 1da2  -> DATA_guion_lanza
	defb 003h	; 1da4
	defw 0276dh	; 1da5  -> fin_1
	defb 000h	; 1da7

; ----------------------------------------------------------------------
; DATOS guion_tiro_2: espera_salida_2 / llama a guion_lanza / fin_2 / se acabo
;   0x1da8..0x1db2  (10 bytes)
DATA_guion_tiro_2:
	defb 003h	; 1da8
	defw 015dfh	; 1da9  -> espera_salida_2
	defb 007h	; 1dab
	defw 01db2h	; 1dac  -> DATA_guion_lanza
	defb 003h	; 1dae
	defw 02786h	; 1daf  -> fin_2
	defb 000h	; 1db1

; ----------------------------------------------------------------------
; DATOS guion_lanza: esperar / si aun no ha lanzado, a guion_tiro_nulo /
;   esperar / volver
;   0x1db2..0x1db8  (6 bytes)
DATA_guion_lanza:
	defb 001h	; 1db2
	defb 004h	; 1db3
	defw 01db8h	; 1db4  -> DATA_guion_tiro_nulo
	defb 001h,008h	; 1db6

; ----------------------------------------------------------------------
; DATOS guion_tiro_nulo: postura 14 / si es el peso, al final / postura 15 /
;   volver
;   0x1db8..0x1dc0  (8 bytes)
DATA_guion_tiro_nulo:
	defb 002h,00eh	; 1db8
	defb 006h	; 1dba
	defw 01dbfh	; 1dbb
	defb 002h,00fh	; 1dbd
	defb 008h	; 1dbf

; ======================================================================
; CODIGO 0x1dc0..0x1dee  (46 bytes)
; ======================================================================


coloca_salto_pertiga:		; Pertiga: como la altura, con 0xE2B4 a 1
	ld a,001h		;1dc0
	ld (0e2b4h),a		;1dc2
coloca_salto_altura:		; Altura y pertiga: el atleta del turno
	ld a,001h		;1dc5   ; bit 0 de 0xE2C3: los dos atletas llevan la misma cuenta de suelo
	ld (0e2c3h),a		;1dc7
	call pon_altura		;1dca   ; altura del liston y sus puntos
	call turno_de		;1dcd
	jr nc,coloca_altura_2		;1dd0   ; es el turno del 2
	call postura_altura		;1dd2
	ld de,DATA_guion_altura_1		;1dd5
	jp saltador_1		;1dd8
postura_altura:		; A = 0 en altura y 21, con la pertiga, en la otra
	ld a,(0e2b4h)		;1ddb   ; 0xE2B4: 1 en la pertiga
	and a			;1dde
	ld a,000h		;1ddf
	ret z			;1de1
	ld a,015h		;1de2   ; postura 21
	ret			;1de4
coloca_altura_2:		; El atleta 2
	call postura_altura		;1de5
	ld de,DATA_guion_altura_2		;1de8
	jp saltador_2		;1deb

; ----------------------------------------------------------------------
; DATOS guion_altura_1: espera_salida_1 / esperar / si aun no ha saltado, dos
;   ordenes mas alla / esperar / pasa_1 / fin_1 / se acabo
;   0x1dee..0x1dfd  (15 bytes)
DATA_guion_altura_1:
	defb 003h	; 1dee
	defw 015d8h	; 1def  -> espera_salida_1
	defb 001h	; 1df1
	defb 004h	; 1df2
	defw 01df6h	; 1df3
	defb 001h	; 1df5
	defb 003h	; 1df6
	defw 01e3bh	; 1df7  -> pasa_1
	defb 003h	; 1df9
	defw 0276dh	; 1dfa  -> fin_1
	defb 000h	; 1dfc

; ----------------------------------------------------------------------
; DATOS guion_altura_2: Lo mismo con las rutinas del atleta 2
;   0x1dfd..0x1e0c  (15 bytes)
DATA_guion_altura_2:
	defb 003h	; 1dfd
	defw 015dfh	; 1dfe  -> espera_salida_2
	defb 001h	; 1e00
	defb 004h	; 1e01
	defw 01e05h	; 1e02
	defb 001h	; 1e04
	defb 003h	; 1e05
	defw 01e45h	; 1e06  -> pasa_2
	defb 003h	; 1e08
	defw 02786h	; 1e09  -> fin_2
	defb 000h	; 1e0b

; ======================================================================
; CODIGO 0x1e0c..0x1e4f  (67 bytes)
; ======================================================================


pon_altura:		; Altura del liston para el rotulo (0xE2CC) y puntos que vale (0xE2CA)
	rst 8			;1e0c
	cp 004h		;1e0d   ; salto de altura
	ld de,DATA_puntos_altura		;1e0f   ; sus puntos
	ld h,010h		;1e12   ; 10 y de dos en dos: 1,20 la primera
	jr z,L_1E1B		;1e14   ; es la altura
	ld de,DATA_puntos_pertiga		;1e16   ; pertiga
	ld h,028h		;1e19   ; 28 y de dos en dos: 3,00 la primera
L_1E1B:
	ld a,(0e2d7h)		;1e1b   ; 0xE2D7: por que altura va
	ld c,a			;1e1e
	inc a			;1e1f   ; una vez mas que alturas pasadas
	ld b,a			;1e20
	ld a,h			;1e21
suma_20_cm:		; 20 cm por altura, en BCD
	add a,002h		;1e22   ; dos decimetros
	daa			;1e24
	djnz suma_20_cm		;1e25
	ld l,a			;1e27   ; L = decimetros
	ld h,b			;1e28
	add hl,hl			;1e29   ; una cifra a la izquierda: centimetros a cero
	add hl,hl			;1e2a
	add hl,hl			;1e2b
	add hl,hl			;1e2c
	ld (0e2cch),hl		;1e2d   ; minuto y segundos para el crono; aqui, metros y centimetros
	ex de,hl			;1e30   ; HL = la tabla
	add hl,bc			;1e31   ; los puntos de esa altura
	add hl,bc			;1e32
	ld e,(hl)			;1e33   ; cuatro cifras BCD
	inc hl			;1e34
	ld d,(hl)			;1e35
	ld (0e2cah),de		;1e36
	ret			;1e3a
pasa_1:		; Si el salto vale, el atleta 1 ha pasado la altura
	rst 20h			;1e3b
	bit 3,a		;1e3c   ; bit 3
	ret z			;1e3e   ; no la ha pasado
	ld hl,0e02eh		;1e3f
	set 0,(hl)		;1e42   ; bit 0 de 0xE02E
	ret			;1e44
pasa_2:		; Lo mismo para el atleta 2
	rst 20h			;1e45
	bit 3,a		;1e46
	ret z			;1e48   ; no la ha pasado
	ld hl,0e02eh		;1e49
	set 1,(hl)		;1e4c   ; bit 1
	ret			;1e4e

; ----------------------------------------------------------------------
; DATOS puntos_altura: Puntos de cada altura, de 1,20 a 2,40 m, en BCD
;   0x1e4f..0x1e5d  (14 bytes)
DATA_puntos_altura:
	defw 00079h,00293h,00493h,00680h,00857h,01025h,01186h	; 1e4f

; ----------------------------------------------------------------------
; DATOS puntos_pertiga: Puntos de cada altura, de 3,00 a 5,20 m, en BCD
;   0x1e5d..0x1e75  (24 bytes)
DATA_puntos_pertiga:
	defw 00528h,00587h,00644h,00700h,00754h,00807h	; 1e5d
	defw 00859h,00909h,00957h,01005h,01052h,01098h	; 1e69

; ======================================================================
; CODIGO 0x1e75..0x1e8a  (21 bytes)
; ======================================================================


coloca_jabalina:		; Jabalina: el atleta del turno, postura 18
	call turno_de		;1e75
	jr nc,coloca_jabalina_2		;1e78   ; es el turno del 2
	ld a,012h		;1e7a   ; postura 18
	ld de,DATA_guion_jabalina_1		;1e7c
	jp saltador_1		;1e7f
coloca_jabalina_2:		; El atleta 2
	ld a,012h		;1e82   ; postura 18
	ld de,DATA_guion_jabalina_2		;1e84
	jp saltador_2		;1e87

; ----------------------------------------------------------------------
; DATOS guion_jabalina_1: espera_salida_1 / llama a guion_tira / fin_1 / se
;   acabo
;   0x1e8a..0x1e94  (10 bytes)
DATA_guion_jabalina_1:
	defb 003h	; 1e8a
	defw 015d8h	; 1e8b  -> espera_salida_1
	defb 007h	; 1e8d
	defw 01e9eh	; 1e8e  -> DATA_guion_tira
	defb 003h	; 1e90
	defw 0276dh	; 1e91  -> fin_1
	defb 000h	; 1e93

; ----------------------------------------------------------------------
; DATOS guion_jabalina_2: espera_salida_2 / llama a guion_tira / fin_2 / se
;   acabo
;   0x1e94..0x1e9e  (10 bytes)
DATA_guion_jabalina_2:
	defb 003h	; 1e94
	defw 015dfh	; 1e95  -> espera_salida_2
	defb 007h	; 1e97
	defw 01e9eh	; 1e98  -> DATA_guion_tira
	defb 003h	; 1e9a
	defw 02786h	; 1e9b  -> fin_2
	defb 000h	; 1e9d

; ----------------------------------------------------------------------
; DATOS guion_tira: esperar / si aun no ha lanzado, a guion_tira_nulo /
;   esperar / volver
;   0x1e9e..0x1ea4  (6 bytes)
DATA_guion_tira:
	defb 001h	; 1e9e
	defb 004h	; 1e9f
	defw 01ea4h	; 1ea0  -> DATA_guion_tira_nulo
	defb 001h	; 1ea2
	defb 008h	; 1ea3

; ----------------------------------------------------------------------
; DATOS guion_tira_nulo: postura 18 / volver
;   0x1ea4..0x1ea7  (3 bytes)
DATA_guion_tira_nulo:
	defb 002h,012h	; 1ea4
	defb 008h	; 1ea6

; ======================================================================
; CODIGO 0x1ea7..0x1f23  (124 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS GUIONES DE LOS ATLETAS =====
; ----------------------------------------------------------------------
guion:		; Sigue el guion del atleta IX si no esta esperando
	ld a,(ix+000h)		;1ea7
	and 0a0h		;1eaa   ; bit 7, en escena, y bit 5, el guion puede seguir
	cp 0a0h		;1eac
	ret nz			;1eae   ; duerme o no esta
guion_sigue:		; DE = por donde va
	ld e,(ix+00ch)		;1eaf
	ld d,(ix+00dh)		;1eb2   ; ix+12 e ix+13
guion_orden:		; Lee la orden y salta a su rutina (tabla 0x1F23)
	ld a,(de)			;1eb5
	inc de			;1eb6
	ld hl,DATA_tabla_guion		;1eb7
	jp salta_por_tabla		;1eba   ; salta a la orden; HL es la tabla
orden_llama:		; Orden 3: llama a una rutina del juego y sigue
	call palabra_guion		;1ebd
orden_llama_hl:		; HL = la rutina
	call guarda_guion		;1ec0   ; guarda por donde va
	call salta_a_hl		;1ec3   ; `call (hl)`
	jr guion_sigue		;1ec6   ; y otra
orden_postura:		; Orden 2: pone la postura del byte siguiente
	res 3,(ix+01fh)		;1ec8
	ld a,(de)			;1ecc
	inc de			;1ecd
	ld (ix+01bh),a		;1ece   ; la de ahora
	ld (ix+01ch),b		;1ed1   ; desde el primer dibujo
	ld (ix+01dh),a		;1ed4   ; y la pedida
orden_acaba:		; Guarda por donde va y pasa a la orden siguiente
	call guarda_guion		;1ed7
	jr guion_orden		;1eda   ; la siguiente
orden_guion:		; Orden 7: llama a otro guion
	call palabra_guion		;1edc
	ld (ix+014h),e		;1edf   ; aqui se vuelve
	ld (ix+015h),d		;1ee2
	ex de,hl			;1ee5
	jr guion_orden		;1ee6   ; la primera del otro guion
orden_vuelve:		; Orden 8: vuelve del guion llamado
	ld e,(ix+014h)		;1ee8
	ld d,(ix+015h)		;1eeb
	jr guion_orden		;1eee   ; la que sigue al llamarlo
orden_si_no_ha_saltado:		; Orden 4: salta a otro punto del guion si aun no se ha saltado o lanzado
	call palabra_guion		;1ef0
	ld a,(0e033h)		;1ef3   ; bit 4 de 0xE033
	bit 4,a		;1ef6
elige_salto:		; NZ: sigue. Z: salta a HL
	jr nz,L_1EFB		;1ef8   ; DE sigue en su sitio
	ex de,hl			;1efa   ; DE = el destino
L_1EFB:
	jr orden_acaba		;1efb
orden_llama_si:		; Orden 5: llama a la rutina solo si 0xE2B4 no es cero. Ningun guion la usa
	call palabra_guion		;1efd
	ld a,(0e2b4h)		;1f00
	and a			;1f03
	jr z,orden_acaba		;1f04   ; no la llama
	jr orden_llama_hl		;1f06   ; la llama
orden_si_cero:		; Orden 6: salta si 0xE2B4 es cero (peso, no disco)
	call palabra_guion		;1f08
	ld a,(0e2b4h)		;1f0b
	and a			;1f0e
	jr elige_salto		;1f0f   ; lo mismo que la orden 4
palabra_guion:		; HL = la palabra que sigue en el guion
	ld a,(de)			;1f11   ; primero el byte bajo
	inc de			;1f12
	ld l,a			;1f13
	ld a,(de)			;1f14   ; y el alto
	inc de			;1f15
	ld h,a			;1f16   ; HL = la palabra
	ret			;1f17
orden_espera:		; Orden 1: el guion se para hasta que otra rutina ponga el bit 5
	res 5,(ix+000h)		;1f18
guarda_guion:		; Guarda por donde va el guion
	ld (ix+00ch),e		;1f1c   ; ix+12
	ld (ix+00dh),d		;1f1f
orden_fin:		; Orden 0: el guion ha terminado (un `ret`)
	ret			;1f22

; ----------------------------------------------------------------------
; DATOS tabla_guion: Las nueve ordenes
;   0x1f23..0x1f35  (18 bytes)
DATA_tabla_guion:
	defw 01f22h	; 1f23  -> orden_fin
	defw 01f18h	; 1f25  -> orden_espera
	defw 01ec8h	; 1f27  -> orden_postura
	defw 01ebdh	; 1f29  -> orden_llama
	defw 01ef0h	; 1f2b  -> orden_si_no_ha_saltado
	defw 01efdh	; 1f2d  -> orden_llama_si
	defw 01f08h	; 1f2f  -> orden_si_cero
	defw 01edch	; 1f31  -> orden_guion
	defw 01ee8h	; 1f33  -> orden_vuelve

; ======================================================================
; CODIGO 0x1f35..0x2024  (239 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS ATLETAS A LA VRAM =====
; ----------------------------------------------------------------------
atleta_1_a_vram:		; Cartel, dibujos y sprites del atleta 1
	ld hl,0e1d3h		;1f35   ; los dos sprites del cartel
	ld de,01b70h		;1f38   ; sprites 28 y 29
	call ocho_si_cambian		;1f3b
	ld hl,0e19eh		;1f3e   ; un cuadro menos para el dibujo siguiente
	ld a,(hl)			;1f41
	and a			;1f42
	jr z,L_1F46		;1f43   ; ya esta a cero
	dec (hl)			;1f45
L_1F46:
	inc hl			;1f46   ; ix+31
	bit 7,(hl)		;1f47   ; bit 7: dibujos nuevos
	jr z,L_1F61		;1f49   ; no ha cambiado de dibujo
	bit 4,(hl)		;1f4b   ; bit 4: en cual de los dos sitios van
	ld de,03800h		;1f4d   ; sprites 0x00 a 0x2F
	jr z,L_1F55		;1f50
	ld de,03980h		;1f52   ; sprites 0x30 a 0x5F
L_1F55:
	ld a,(hl)			;1f55   ; cambia al otro y quita el bit 7
	xor 0d0h		;1f56   ; 0xD0: bits 7, 6 y 4
	ld (hl),a			;1f58
	push hl			;1f59
	ld hl,0e280h		;1f5a   ; las cuatro piezas
	call piezas_a_vram		;1f5d
	pop hl			;1f60
L_1F61:
	ld de,01b40h		;1f61   ; y sus doce sprites
	jr sprites_si_cambian		;1f64
atleta_2_a_vram:		; Lo mismo para el atleta 2
	ld hl,0e243h		;1f66
	ld de,01b38h		;1f69   ; sprites 14 y 15
	call ocho_si_cambian		;1f6c
	ld hl,0e20eh		;1f6f   ; ix+30 del 2
	ld a,(hl)			;1f72
	and a			;1f73
	jr z,L_1F77		;1f74
	dec (hl)			;1f76
L_1F77:
	inc hl			;1f77
	bit 7,(hl)		;1f78
	jr z,L_1F92		;1f7a
	bit 4,(hl)		;1f7c   ; bit 4: en cual de los dos sitios van
	ld de,03b00h		;1f7e   ; sprites 0x60 a 0x8F
	jr z,L_1F86		;1f81
	ld de,03c80h		;1f83   ; sprites 0x90 a 0xBF
L_1F86:
	ld a,(hl)			;1f86
	xor 0d0h		;1f87   ; cambia al otro y quita el bit 7
	ld (hl),a			;1f89
	push hl			;1f8a
	ld hl,0e288h		;1f8b   ; las piezas del 2
	call piezas_a_vram		;1f8e
	pop hl			;1f91
L_1F92:
	ld de,01b08h		;1f92   ; sprites 2 a 13
sprites_si_cambian:		; 48 bytes a la tabla de atributos si el bit 6 lo pide
	bit 6,(hl)		;1f95
	ret z			;1f97   ; no ha cambiado
	res 6,(hl)		;1f98   ; atendido
	ld bc,00030h		;1f9a
bytes_siguientes:		; Los BC bytes que siguen a HL
	inc hl			;1f9d   ; detras de las marcas
	jp copia_a_vram		;1f9e
piezas_a_vram:		; Desempaqueta las cuatro piezas seguidas: 384 bytes, doce sprites
	call direccion_de		;1fa1
	ex de,hl			;1fa4   ; DE = la lista
	call pieza_a_vram		;1fa5   ; una a una, y la cuarta cae en la rutina de abajo
	call pieza_a_vram		;1fa8
	call pieza_a_vram		;1fab
pieza_a_vram:		; Una pieza: su direccion esta en la lista
	ex de,hl			;1fae   ; HL = la lista
	ld e,(hl)			;1faf
	inc hl			;1fb0
	ld d,(hl)			;1fb1
	inc hl			;1fb2
	ex de,hl			;1fb3   ; HL = la pieza, DE = la lista
desempaqueta_vram:		; Desempaqueta HL en la VRAM. 0n: n ceros. 4n: n bytes tal cual. 8n: n unos. Cn v: n veces v. 00: fin
	ld a,(hl)			;1fb4   ; seis bits de cuenta
	and 03fh		;1fb5   ; cuantos
	ld b,a			;1fb7
	ld a,(hl)			;1fb8
	inc hl			;1fb9
	ret z			;1fba   ; fin
	and 0c0h		;1fbb   ; los dos bits altos
	jr z,repite_vram		;1fbd   ; ceros
	jp po,tal_cual		;1fbf   ; 8n
	ld a,(hl)			;1fc2   ; Cn: el valor
	inc hl			;1fc3
	jr repite_vram		;1fc4   ; A veces N
tal_cual:		; 4n: los bytes que siguen
	jp m,unos		;1fc6
	ld c,098h		;1fc9   ; el puerto de datos
L_1FCB:
	nop			;1fcb   ; da tiempo al VDP
	outi		;1fcc
	jp nz,L_1FCB		;1fce
	jr desempaqueta_vram		;1fd1   ; otra orden
unos:		; 8n: 0xFF
	ld a,0ffh		;1fd3
repite_vram:		; El mismo valor N veces
	nop			;1fd5   ; da tiempo al VDP
	out (098h),a		;1fd6
	djnz repite_vram		;1fd8
	jr desempaqueta_vram		;1fda   ; otra orden
ocho_si_cambian:		; Ocho bytes a la tabla de atributos si el bit 6 lo pide
	bit 6,(hl)		;1fdc
	ret z			;1fde   ; nada que mandar
	res 6,(hl)		;1fdf
	ld bc,00008h		;1fe1
	jr bytes_siguientes		;1fe4

; ----------------------------------------------------------------------
; ===== AVANZAR POR LA PISTA =====
; ----------------------------------------------------------------------
avanza:		; Avanzan los dos atletas con la velocidad que llevan
	rst 18h			;1fe6
	and 054h		;1fe7   ; el 1 corre, sigue en la prueba o hay algo en el aire
	cp 005h		;1fe9
	jr c,L_2002		;1feb   ; menos de dos encendidos
	ld ix,0e180h		;1fed
	call avanza_atleta		;1ff1
	ld a,(0e2c3h)		;1ff4   ; bit 0: la cuenta de suelo del 2 es la misma
	rra			;1ff7
	jr nc,L_2002		;1ff8   ; no
	exx			;1ffa   ; lo recorrido
	ld (0e201h),hl		;1ffb   ; lo recorrido por el 2
	ld a,b			;1ffe
	ld (0e203h),a		;1fff
L_2002:
	rst 18h			;2002
	and 02ch		;2003   ; lo mismo para el 2
	cp 005h		;2005
	jr c,L_201E		;2007   ; menos de dos encendidos
	ld ix,0e1f0h		;2009
	call avanza_atleta		;200d
	ld a,(0e2c3h)		;2010   ; y al reves
	rra			;2013
	jr nc,L_201E		;2014   ; no
	exx			;2016
	ld (0e191h),hl		;2017   ; lo recorrido por el 1
	ld a,b			;201a
	ld (0e193h),a		;201b
L_201E:
	ld hl,DATA_tabla_separa		;201e   ; separa a los atletas en la pantalla, segun la prueba
	jp salta_segun_prueba		;2021

; ----------------------------------------------------------------------
; DATOS tabla_separa: Tabla por pruebas, desde la portada: nada en longitud,
;   peso, disco y jabalina
;   0x2024..0x203a  (22 bytes)
DATA_tabla_separa:
	defw 0211ch	; 2024  -> juntos
	defw 0211dh	; 2026  -> separa_atletas
	defw 0211ch	; 2028  -> juntos
	defw 0211ch	; 202a  -> juntos
	defw 0211dh	; 202c  -> separa_atletas
	defw 0211dh	; 202e  -> separa_atletas
	defw 0211dh	; 2030  -> separa_atletas
	defw 0211ch	; 2032  -> juntos
	defw 0211dh	; 2034  -> separa_atletas
	defw 0211ch	; 2036  -> juntos
	defw 0211dh	; 2038  -> separa_atletas

; ======================================================================
; CODIGO 0x203a..0x23d2  (920 bytes)
; ======================================================================


avanza_atleta:		; Lo que avanza el atleta IX en un cuadro: velocidad x 512 / divisor de la prueba, en 1/256 de punto
	ld a,(0e2c3h)		;203a
	and 008h		;203d   ; bit 3: el suelo esta parado
	ret nz			;203f   ; no se avanza
	ld a,(ix+010h)		;2040   ; ix+16
	and a			;2043
	ret z			;2044   ; parado del todo
	ld l,a			;2045
	ld h,000h		;2046   ; velocidad por 16
	ld b,004h		;2048
L_204A:
	add hl,hl			;204a   ; por dos, cuatro veces
	djnz L_204A		;204b
	ld a,(0e2c2h)		;204d   ; entre el divisor de 0xE2C2
	ex de,hl			;2050   ; DE = el dividendo
	ld c,a			;2051
	ld hl,00000h		;2052
	ld b,h			;2055   ; BC = el divisor
	ld a,010h		;2056   ; division de 16 bits a mano
L_2058:
	ex de,hl			;2058   ; un bit del dividendo
	add hl,hl			;2059
	ex de,hl			;205a
	adc hl,hl		;205b   ; el resto
	push hl			;205d
	and a			;205e
	sbc hl,bc		;205f   ; cabe
	jr c,L_2065		;2061   ; no cabe
	ex (sp),hl			;2063
	inc de			;2064   ; un uno al cociente
L_2065:
	pop hl			;2065   ; el resto bueno
	dec a			;2066
	jr nz,L_2058		;2067   ; dieciseis vueltas
	ex de,hl			;2069   ; HL = el cociente
	ld b,005h		;206a   ; por 32
L_206C:
	add hl,hl			;206c   ; por dos, cinco veces
	djnz L_206C		;206d
	ex de,hl			;206f
	ld hl,0ff00h		;2070   ; y como poco un punto entero
	add hl,de			;2073
	ex de,hl			;2074
	jr c,L_207A		;2075   ; llega a un punto
	ld hl,00100h		;2077   ; 256
L_207A:
	ld (0e2d1h),hl		;207a   ; 0xE2D1: lo que se avanza
	ld a,(0e034h)		;207d
	bit 5,a		;2080   ; bit 5: peso y disco
	jr z,suma_recorrido		;2082   ; a su paso
	ld b,005h		;2084   ; un octavo: en el circulo se mueven despacio
L_2086:
	add hl,hl			;2086   ; por dos, cinco veces
	djnz L_2086		;2087
	ld l,h			;2089   ; y fuera los ocho bits bajos
	ld h,b			;208a
suma_recorrido:		; Suma HL a lo recorrido (24 bits, con la fraccion en ix+17)
	ld a,(ix+011h)		;208b   ; la fraccion
	add a,l			;208e
	ld (ix+011h),a		;208f
	ld l,a			;2092   ; el acarreo de la fraccion
	ld a,(ix+012h)		;2093
	adc a,h			;2096
	ld (ix+012h),a		;2097
	ld h,a			;209a
	ld a,(ix+013h)		;209b   ; y el del byte bajo
	adc a,000h		;209e
	ld (ix+013h),a		;20a0   ; B y HL en los registros alternativos, para copiarlos al otro
	ld b,a			;20a3
	exx			;20a4
	ld a,(0e039h)		;20a5
	bit 1,a		;20a8   ; bit 1: ya se ha acabado la carrera
	ret nz			;20aa   ; no se mira la meta
	rst 18h			;20ab
	and 01ch		;20ac   ; solo corriendo o volando
	ret z			;20ae   ; no
	bit 5,(ix+000h)		;20af
	ret nz			;20b3   ; el guion ya esta en marcha
	ld hl,02422h		;20b4   ; la meta, o la raya de nulo
	call pasa_de		;20b7
	ret c			;20ba   ; aun no
	ld a,(ix+000h)		;20bb
	or 026h		;20be   ; bits 5, 2 y 1: el guion sigue, el atleta desaparece y el paso va por tiempo
	ld (ix+000h),a		;20c0   ; ix+0
	ld (ix+011h),000h		;20c3   ; sin fraccion
	ret			;20c7
marcas:		; Si a alguno le ha pasado la raya que se acercaba, prepara la siguiente
	ld ix,0e180h		;20c8
	call mira_marca		;20cc
	call m,marca_1		;20cf   ; el acarreo no: mira el signo
	ld ix,0e1f0h		;20d2
	call mira_marca		;20d6
	call m,marca_2		;20d9   ; atleta 2
	ret			;20dc
mira_marca:		; Calcula donde cae la raya siguiente. M si acaba de pasar
	ld a,(ix+000h)		;20dd
	and 080h		;20e0
	ret z			;20e2   ; no esta
	call x_de_la_raya		;20e3   ; HL = la X de la raya
	ld b,h			;20e6   ; BC = la X
	ld c,l			;20e7
	ld hl,00030h		;20e8   ; con 48 puntos de margen
	adc hl,bc		;20eb
	ret p			;20ed   ; sigue por delante
	ld hl,00140h		;20ee   ; la siguiente, 320 puntos mas alla: diez metros
	add hl,de			;20f1   ; mas lo que habia de distancia
	ld (ix+00eh),l		;20f2   ; ix+14 e ix+15
	ld (ix+00fh),h		;20f5
x_de_la_raya:		; X de la raya = X del atleta + su distancia - lo recorrido
	ex af,af'			;20f8   ; los indicadores de quien llama
	ld c,(ix+012h)		;20f9
	ld b,(ix+013h)		;20fc
	rst 20h			;20ff
	bit 7,a		;2100   ; bit 7: se sigue al objeto lanzado
	ld l,(ix+00ah)		;2102   ; X del atleta
	jr z,L_210A		;2105   ; no se sigue al objeto
	ld l,(ix+066h)		;2107   ; su X
L_210A:
	xor a			;210a
	ld h,a			;210b
	sbc hl,bc		;210c   ; X - lo recorrido
	ld e,(ix+00eh)		;210e
	ld d,(ix+00fh)		;2111
	add hl,de			;2114   ; mas la distancia a la raya
	ld (ix+016h),l		;2115   ; en ix+22
	ld (ix+017h),h		;2118
	ex af,af'			;211b
juntos:		; Las pruebas de uno en uno no separan a nadie
	ret			;211c
separa_atletas:		; Dos atletas en la misma pantalla: el que va por detras se dibuja mas a la izquierda
	ld ix,0e180h		;211d
	ld iy,0e1f0h		;2121   ; IY = el 2
	call calcula_separacion		;2125
	ld (ix+00ah),b		;2128   ; X del atleta 1
	ld (iy+00ah),c		;212b   ; X del atleta 2
	ret			;212e
calcula_separacion:		; B y C = las X de los dos, entre los topes D y E
	ld a,(ix+011h)		;212f   ; lo que le saca el 1 al 2
	sub (iy+011h)		;2132
	ld l,(ix+012h)		;2135   ; los puntos enteros
	ld h,(ix+013h)		;2138   ; con lo que se lleve de la fraccion
	ld e,(iy+012h)		;213b
	ld d,(iy+013h)		;213e
	sbc hl,de		;2141   ; en puntos
	ld b,(ix+00ah)		;2143
	ld c,(iy+00ah)		;2146   ; las X de ahora
	ret z			;2149   ; iguales: se quedan como estan
	ld de,07010h		;214a   ; de 16 a 112
	ld a,(0e2c3h)		;214d
	bit 1,a		;2150   ; bit 1: no se tocan
	ret nz			;2152
	bit 2,a		;2153   ; bit 2: parado ante el liston, de 30 a 255
	jr z,L_215A		;2155
	ld de,0ff1eh		;2157
L_215A:
	jr c,delante_2		;215a   ; va por delante el 2
	ld a,h			;215c
	and a			;215d
	ret nz			;215e   ; mas de una pantalla
	ld a,d			;215f   ; el ancho que se puede usar
	sub e			;2160
	cp l			;2161
	ret c			;2162   ; no caben los dos
	ld a,l			;2163   ; el de detras se queda y el de delante avanza
	add a,c			;2164
	cp d			;2165
	jr nc,tope_1		;2166
	ld a,b			;2168   ; salvo que no quepa: entonces retrocede el de detras
	sub l			;2169
	ld c,a			;216a
	cp e			;216b
	ret nc			;216c   ; aun cabe
	ld a,e			;216d
	jr tope_c		;216e   ; el de detras, al tope de la izquierda
tope_1:		; El primero, al tope
	ld a,d			;2170
tope_b:		; B al tope y C por detras
	ld b,a			;2171
	sub l			;2172   ; el de detras, donde le toque
	ld c,a			;2173
	ret			;2174
delante_2:		; Lo mismo con el atleta 2 por delante
	ld a,h			;2175
	inc a			;2176
	ret nz			;2177   ; mas de 255 puntos
	ld a,l			;2178
	neg		;2179   ; la diferencia, en positivo
	ret z			;217b
	ld h,a			;217c   ; H = la diferencia
	ld a,d			;217d
	sub e			;217e
	cp h			;217f
	ret c			;2180   ; no caben
	ld a,h			;2181   ; X del 1 mas la diferencia
	add a,b			;2182
	cp d			;2183
	jr nc,tope_2		;2184
	ld a,c			;2186   ; X del 2 menos la diferencia
	add a,l			;2187
	ld b,a			;2188   ; la del 1
	cp e			;2189
	ret nc			;218a   ; aun cabe
	ld a,e			;218b   ; el tope de la izquierda
	jr tope_b		;218c
tope_2:		; El segundo, al tope
	ld a,d			;218e
tope_c:		; C al tope y B por delante
	ld c,a			;218f
	add a,l			;2190   ; el de delante
	ld b,a			;2191
	ret			;2192

; ----------------------------------------------------------------------
; ===== LAS RAYAS DEL SUELO =====
; ----------------------------------------------------------------------
rayas:		; Prepara las rayas del suelo, cuatro filas en diagonal
	rst 18h			;2193
	bit 1,a		;2194   ; bit 1: hay rayas
	ret z			;2196
	call raya_1		;2197
raya_2:		; La del atleta 2
	ld ix,0e1f0h		;219a
	bit 7,(ix+050h)		;219e   ; bit 7: tiene raya
	ret z			;21a2   ; no
	rst 28h			;21a3
	jr nz,raya_1_ix		;21a4   ; en las de campo comparten la del 1
	ld hl,0e030h		;21a6   ; 0xE030
	bit 1,(hl)		;21a9   ; bit 1 de 0xE030: aun no se ha pintado la anterior
	ret nz			;21ab   ; la anterior, sin pintar
	push hl			;21ac
	ld iy,0e14ah		;21ad   ; el sitio de la raya del 2
	call monta_raya		;21b1
	pop hl			;21b4
	ret nc			;21b5
	set 1,(hl)		;21b6   ; lista
	ret			;21b8
raya_1:		; La del atleta 1
	ld ix,0e180h		;21b9
	bit 7,(ix+050h)		;21bd   ; bit 7: tiene raya
	ret z			;21c1   ; no
raya_1_ix:		; La raya de IX en el sitio del atleta 1
	ld hl,0e030h		;21c2   ; 0xE030
	bit 0,(hl)		;21c5
	ret nz			;21c7   ; la anterior, sin pintar
	push hl			;21c8
	ld iy,0e132h		;21c9   ; el sitio de la raya del 1
	call monta_raya		;21cd
	pop hl			;21d0
	ret nc			;21d1
	set 0,(hl)		;21d2   ; que se pinte
	ret			;21d4
quita_raya:		; La raya ya ha salido
	res 7,(ix+050h)		;21d5   ; bit 7
no_hay_raya:		; Sin acarreo: nada que pintar
	xor a			;21d9   ; acarreo a cero
	ret			;21da
monta_raya:		; IY = cuatro filas de seis bytes: direccion y cuatro caracteres
	call x_de_la_linea		;21db   ; la X de la linea
	ld hl,0000ch		;21de   ; doce puntos a la derecha de la linea
	add hl,de			;21e1   ; mas 12
	ex de,hl			;21e2
	rst 18h			;21e3
	bit 2,a		;21e4   ; bit 2: hay un objeto en el aire
	jr z,L_21EF		;21e6   ; no
	ld a,(0e2d0h)		;21e8   ; el ajuste para que caiga donde lo hace el objeto
	add a,e			;21eb   ; la X, corregida
	ld (ix+00ah),a		;21ec
L_21EF:
	dec d			;21ef   ; aun no ha entrado por la derecha
	jr z,no_hay_raya		;21f0   ; fuera por la derecha
	inc d			;21f2
	jr z,L_21FF		;21f3   ; dentro
	ld a,e			;21f5   ; X
	cp 0e8h		;21f6
	jr nc,L_21FF		;21f8   ; saliendo por la izquierda
	ld e,0e8h		;21fa   ; la ultima vez, ya fuera
	call quita_raya		;21fc
L_21FF:
	exx			;21ff
raya_filas:		; D = la fila, por ocho
	ld d,(ix+051h)		;2200   ; ix+81
	ld bc,01800h		;2203   ; tabla de nombres
	exx			;2206   ; DE = la tabla, HL = la X
	ex de,hl			;2207
	ld b,004h		;2208   ; cuatro filas
L_220A:
	ld a,026h		;220a   ; I = cesped, para el cuarto caracter
	ld i,a		;220c
	push hl			;220e
	exx			;220f
	pop hl			;2210   ; X
	ld a,h			;2211
	ld e,l			;2212
	and a			;2213
	jr z,raya_dentro		;2214   ; dentro de la pantalla
	dec a			;2216
	jr z,raya_a_la_derecha		;2217   ; aun a la derecha de la pantalla
	xor a			;2219
	call direccion_casilla		;221a   ; columna 0
	call pareja_raya		;221d   ; los dos caracteres con la raya
	cp 0f8h		;2220   ; en la ultima posicion solo se ve uno
	ld a,l			;2222   ; A = el de la derecha
	ld l,026h		;2223   ; lo demas, cesped
	ld h,l			;2225
	jr c,L_2229		;2226
	ld h,a			;2228
L_2229:
	jr L_225A		;2229
raya_dentro:		; La raya cabe entera
	ld a,e			;222b
	cp 0e0h		;222c   ; las cuatro casillas tienen que caber en la fila
	jr c,raya_columna		;222e
	ld a,0e0h		;2230
raya_columna:		; Direccion de la casilla
	call direccion_casilla		;2232
	jr raya_dos		;2235
raya_a_la_derecha:		; Aun no ha entrado por la derecha: cuatro de cesped en la columna 28
	ld a,0e0h		;2237   ; columna 28
	call direccion_casilla		;2239
	ld a,026h		;223c   ; cesped
	ld h,a			;223e
	ld l,a			;223f
	jr raya_guarda		;2240
raya_dos:		; Los dos caracteres de la raya y dos de cesped
	ld a,026h		;2242
	ex af,af'			;2244   ; se guarda en A alternativo
	call pareja_raya		;2245
	cp 0e8h		;2248   ; en el borde derecho se descartan los que no caben
	call nc,corre_caracteres		;224a   ; fila 29: se sale uno
	cp 0f0h		;224d
	call nc,corre_caracteres		;224f   ; fila 30: otro
	cp 0f8h		;2252
	call nc,corre_caracteres		;2254   ; y otro
	ex af,af'			;2257
	jr raya_guarda		;2258
L_225A:
	ld a,026h		;225a   ; cesped
raya_guarda:		; Guarda los cuatro caracteres
	ld (iy+002h),h		;225c   ; primero
	ld (iy+003h),l		;225f
	ld (iy+004h),a		;2262   ; cuarto
	ld a,i		;2265
	ld (iy+005h),a		;2267
	ld a,d			;226a
	add a,008h		;226b   ; la fila siguiente
	ld d,a			;226d   ; a los registros de la X
	exx			;226e
	ld de,00004h		;226f   ; cuatro puntos a la derecha: asi sale inclinada
	add hl,de			;2272   ; mas a la derecha
	ld e,006h		;2273   ; seis bytes por fila
	add iy,de		;2275
	djnz L_220A		;2277
	scf			;2279   ; acarreo: hay raya
	ret			;227a
direccion_casilla:		; Direccion de la casilla: fila D y columna A / 8, sobre BC
	ld l,d			;227b   ; la fila, por ocho
	ld h,000h		;227c
	add hl,hl			;227e   ; por 32
	add hl,hl			;227f
	rrca			;2280   ; la X entre ocho
	rrca			;2281
	rrca			;2282
	and 01fh		;2283   ; la columna
	or l			;2285   ; mas la fila
	ld l,a			;2286
	add hl,bc			;2287   ; mas la base
	ld (iy+000h),l		;2288
	ld (iy+001h),h		;228b
	ret			;228e
pareja_raya:		; H y L = los dos caracteres de la raya segun los tres bits bajos de la X
	ld a,e			;228f
	and 007h		;2290   ; de 0 a 7
	add a,a			;2292   ; dos caracteres por posicion
	add a,0f0h		;2293   ; desde el 0xF0
	ld h,a			;2295
	inc a			;2296   ; el que le sigue
	ld l,a			;2297
	ld a,e			;2298
	ret			;2299
corre_caracteres:		; Se sale uno por la derecha: los demas se corren un sitio
	ex af,af'			;229a
	ld i,a		;229b   ; el cuarto es el tercero
	ld a,l			;229d   ; el tercero, el segundo
	ld l,h			;229e   ; el segundo, el primero
	ld h,026h		;229f   ; y el primero, cesped
	ex af,af'			;22a1
	ret			;22a2

; ----------------------------------------------------------------------
; ===== GRAFICOS COMUNES =====
; ----------------------------------------------------------------------
graficos:		; Carga en la VRAM letras, tribuna, rayas y colores
	ld hl,DATA_registros_vdp		;22a3   ; los otros tres registros del VDP
	call tres_registros		;22a6
	ld de,01008h		;22a9   ; las letras, en el tercio de abajo
	call letras		;22ac
	ld de,00808h		;22af   ; en el de en medio
	call letras		;22b2
	ld de,00008h		;22b5   ; y en el de arriba
	call letras		;22b8
	ld hl,DATA_g_vacio		;22bb   ; y detras, solo en el de arriba, el caracter 0x26 vacio: es cielo
	call desempaqueta_vram		;22be   ; cero, fin: la VRAM sigue donde estaba
	ld bc,002a7h		;22c1   ; borra 679 bytes desde 0xE02F
	call borra_variables		;22c4
	ld hl,DATA_g_raya		;22c7   ; la raya del suelo
	ld de,0e050h		;22ca   ; el original y siete copias
	push de			;22cd
	ld c,008h		;22ce
	push bc			;22d0   ; ocho lineas
	ldir		;22d1
	pop de			;22d3
	pop ix		;22d4
	ld c,007h		;22d6
L_22D8:
	ld b,008h		;22d8   ; las otras siete posiciones, un punto mas a la derecha cada una
L_22DA:
	ld a,(ix+000h)		;22da   ; media raya
	srl a		;22dd
	ld (ix+010h),a		;22df   ; la mitad izquierda
	ld a,(ix+008h)		;22e2
	rra			;22e5
	ld (ix+018h),a		;22e6   ; y la derecha
	inc ix		;22e9   ; otra linea
	djnz L_22DA		;22eb
	add ix,de		;22ed   ; ocho mas
	dec c			;22ef
	jr nz,L_22D8		;22f0
	ld de,00f80h		;22f2   ; dieciseis caracteres con la raya del suelo en ocho posiciones
	call rayas_a_vram		;22f5
	ld de,01780h		;22f8   ; y en el tercio de abajo
	call rayas_a_vram		;22fb
	ld de,01138h		;22fe   ; la barra de velocidad y sus adornos
	ld hl,DATA_g_marcador		;2301   ; siete caracteres
	call vram_desempaqueta		;2304
	push hl			;2307   ; la tribuna viene detras
	call dibuja_barras		;2308   ; los ocho caracteres a medias de la barra
	pop hl			;230b
	call desempaqueta_ram		;230c   ; la tribuna, a la RAM
	ld de,00200h		;230f   ; ocho veces 24 caracteres en el tercio de arriba
	call direccion_de		;2312   ; desde el caracter 0x40
	ld d,008h		;2315   ; ocho veces
tribuna_corrida:		; Manda la tribuna y la corre un punto: ocho juegos de dibujos
	ld b,0c0h		;2317   ; 192 bytes
	call manda_buffer		;2319   ; 0xE050
	ld ix,0e0b0h		;231c
	ld b,030h		;2320   ; 48 lineas de cuatro caracteres
L_2322:
	srl (ix-060h)		;2322   ; un punto a la derecha
	rr (ix-030h)		;2326   ; columna 2
	rr (ix+000h)		;232a   ; columna 3
	rr (ix+030h)		;232e   ; columna 4
	jr nc,L_2338		;2332   ; lo que sale por la derecha
	set 7,(ix-060h)		;2334   ; vuelve a entrar por la izquierda
L_2338:
	inc ix		;2338   ; otra linea
	djnz L_2322		;233a
	dec d			;233c   ; otro juego
	jr nz,tribuna_corrida		;233d
	ld de,02200h		;233f   ; los colores de la tribuna
	call direccion_de		;2342
	ld b,020h		;2345   ; B = 32
colores_tribuna:		; 32 veces la misma lista: una linea azul y cinco amarillas
	push bc			;2347
	ld hl,DATA_col_tribuna		;2348
	call colorea_sigue		;234b
	pop bc			;234e
	djnz colores_tribuna		;234f   ; la siguiente
	ld de,02000h		;2351   ; colores de las letras de arriba
	call colorea		;2354   ; HL sigue en la lista de al lado
	ld de,02800h		;2357   ; los del tercio de en medio
	call colorea		;235a
	ld de,03000h		;235d   ; y los del de abajo
	call colorea		;2360
	ld de,02c00h		;2363   ; el cesped detras de vallas y liston
	ld bc,03400h		;2366   ; y los mismos en el tercio de abajo
	jp colorea_dos		;2369
colorea:		; Colores desde HL en la direccion DE de la VRAM
	call direccion_de		;236c   ; pone la direccion
colorea_sigue:		; Parejas: cuantos caracteres y de que color. Un cero acaba
	ld a,(hl)			;236f
	and a			;2370
	inc hl			;2371   ; cero: fin
	ret z			;2372
	ld e,a			;2373   ; E = cuantos
	ld a,(hl)			;2374
	inc hl			;2375
colorea_caracter:		; Ocho bytes del mismo color
	ld b,008h		;2376   ; un caracter son ocho lineas
	call repite_a		;2378
	dec e			;237b
	jr nz,colorea_caracter		;237c
	jr colorea_sigue		;237e   ; la pareja siguiente
desempaqueta_ram:		; Desempaqueta HL en 0xE050, con el mismo formato que desempaqueta_vram
	ld de,0e050h		;2380   ; 0xE050
desempaqueta_de:		; Lo mismo en la direccion DE
	ld a,(hl)			;2383
	and 03fh		;2384   ; seis bits de cuenta
	ld c,a			;2386
	ld a,(hl)			;2387
	inc hl			;2388
	ret z			;2389   ; fin
	and 0c0h		;238a
	jr z,repite_ram		;238c   ; ceros
	jp po,L_2395		;238e   ; 8n
	ld a,(hl)			;2391   ; Cn
	inc hl			;2392
	jr repite_ram		;2393
L_2395:
	jp m,unos_ram		;2395
	ldir		;2398   ; 4n
	jr desempaqueta_de		;239a   ; otra orden
unos_ram:		; 0xFF
	ld a,0ffh		;239c
repite_ram:		; El mismo valor
	ld (de),a			;239e
	inc de			;239f   ; la siguiente
	dec c			;23a0
	jr nz,repite_ram		;23a1
	jr desempaqueta_de		;23a3
letras:		; Las 37 letras y signos, desde el caracter 1
	call direccion_de		;23a5   ; pone la direccion
	ld hl,DATA_g_letras		;23a8   ; 0x3BD8
	jp desempaqueta_vram		;23ab
rayas_a_vram:		; 128 bytes de 0xE050
	ld hl,0e050h		;23ae
	ld c,080h		;23b1   ; 128 bytes
	jp copia_a_vram		;23b3
dibuja_barras:		; Siete caracteres con una barra cada vez mas ancha, y el entero
	ld hl,0e050h		;23b6
	ld a,080h		;23b9   ; el primer punto
L_23BB:
	ld (hl),000h		;23bb   ; dos lineas en blanco y seis de barra
	inc hl			;23bd
	ld b,006h		;23be
L_23C0:
	ld (hl),a			;23c0   ; las seis de barra
	inc hl			;23c1
	djnz L_23C0		;23c2
	ld (hl),b			;23c4   ; ultima linea
	inc hl			;23c5
	sra a		;23c6   ; un punto mas ancha
	jr nc,L_23BB		;23c8   ; hasta llenarlo entero
	call barras_a_vram		;23ca   ; el caracter lleno, dos veces
barras_a_vram:		; Dos veces 64 bytes
	ld b,040h		;23cd
	jp manda_buffer		;23cf

; ----------------------------------------------------------------------
; DATOS registros_vdp: Registros 0, 3 y 4: SCREEN 2
;   0x23d2..0x23d8  (6 bytes)
DATA_registros_vdp:
	defb 002h,000h	; 23d2
	defb 0ffh,003h	; 23d4
	defb 003h,004h	; 23d6

; ----------------------------------------------------------------------
; DATOS g_vacio: Ocho ceros, empaquetados
;   0x23d8..0x23da  (2 bytes)
DATA_g_vacio:
	defb 008h,000h	; 23d8

; ======================================================================
; CODIGO 0x23da..0x2400  (38 bytes)
; ======================================================================


velocidad_tribuna:		; A partir de velocidad 64 la tribuna pasa el doble de rapido
	rst 18h			;23da
	and 07ch		;23db   ; nadie en marcha
	ret z			;23dd
	rla			;23de   ; bit 7: aun no ha salido
	jr c,mira_vel_turno		;23df
	call un_jugador		;23e1   ; con un jugador manda el 1
	jr z,mira_vel_1		;23e4
mira_vel_2:		; La del atleta 2
	ld a,(0e200h)		;23e6
	jr pon_vel_tribuna		;23e9   ; y la mira
mira_vel_turno:		; En las de campo, la del que tiene el turno
	call turno_de		;23eb
	jr nc,mira_vel_2		;23ee
mira_vel_1:		; La del atleta 1
	ld a,(0e190h)		;23f0
pon_vel_tribuna:		; Bit 5 de 0xE02F: dos puntos cada vez
	ld hl,0e02fh		;23f3
	cp 040h		;23f6   ; 64
	jr c,L_23FD		;23f8
	set 5,(hl)		;23fa   ; deprisa
	ret			;23fc
L_23FD:
	res 5,(hl)		;23fd   ; despacio
	ret			;23ff

; ----------------------------------------------------------------------
; DATOS velocidad_o_metros: En las carreras, la velocidad del rival (0x62,
;   0x60, 0x60 y 0x71); en las de campo, los metros que faltan para la linea
;   0x2400..0x240a  (10 bytes)
DATA_velocidad_o_metros:
	defb 062h,030h,000h,020h,060h,060h,000h,020h,020h,071h	; 2400  b0. ``.  q

; ----------------------------------------------------------------------
; DATOS boton_desde: Desde que punto del suelo vale el boton, de la longitud a
;   la jabalina
;   0x240a..0x241a  (16 bytes)
DATA_boton_desde:
	defw 00320h,00004h,00240h,00000h,00000h,00004h,00000h,001e0h	; 240a

; ----------------------------------------------------------------------
; DATOS divisores: Divisor de la velocidad en cada prueba: cuanto mas alto,
;   mas cuesta avanzar
;   0x241a..0x2424  (10 bytes)
DATA_divisores:
	defb 026h,02ch,029h,03ch,02bh,02eh,024h,03ch,02ch,045h	; 241a  &,)<+.$<,E

; ----------------------------------------------------------------------
; DATOS metas: La meta, o la linea desde la que se mide, en puntos: 32 por
;   metro
;   0x2424..0x2438  (20 bytes)
DATA_metas:
	defw 00c7eh,003beh,00042h,00270h,031feh,00dbeh,0003eh,00233h,0027eh,0bb7eh	; 2424

; ----------------------------------------------------------------------
; DATOS tipos: Bits de cada prueba, de la portada a los 1500 m (0xE034)
;   0x2438..0x2443  (11 bytes)
DATA_tipos:
	defb 000h,040h,0c0h,0feh,0c1h,040h,050h,0feh,0d1h,0c8h,040h	; 2438  .@...@P...@

; ----------------------------------------------------------------------
; DATOS puntos_base: Carreras: puntos con el crono a cero, en BCD. Campo: lo
;   que se suma, con signo
;   0x2443..0x2457  (20 bytes)
DATA_puntos_base:
	defw 03783h,0fdcch,0ffcfh,00000h,03339h,02651h,00017h,00000h,0006dh,03116h	; 2443

; ----------------------------------------------------------------------
; DATOS puntos_por: Carreras: puntos que se pierden por cuadro, en BCD con dos
;   decimales. Campo: puntos por metro y si se divide entre dos
;   0x2457..0x246b  (20 bytes)
DATA_puntos_por:
	defw 00452h,0c600h,06d01h,00000h,00084h,00201h,01100h,00000h,00b00h,00016h	; 2457

; ======================================================================
; CODIGO 0x246b..0x257c  (273 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PUNTOS Y MEDIDAS =====
; ----------------------------------------------------------------------
descuenta_puntos:		; Una vez por cada cuadro pendiente: baja los puntos en las carreras o mide la distancia en las demas
	rst 28h			;246b   ; bit 0 de 0xE034
	bit 0,(hl)		;246c   ; altura y pertiga: los puntos los da el liston
	ret nz			;246e
	ld hl,0e2afh		;246f   ; 0xE2AF: cuadros sin atender
	ld a,(hl)			;2472
	and a			;2473
	ret z			;2474   ; al dia
	dec (hl)			;2475
	ld hl,descuenta_puntos		;2476   ; vuelve aqui hasta ponerse al dia
	push hl			;2479
	rst 28h			;247a   ; carreras
	jr z,baja_puntos		;247b
	call atleta_del_turno		;247d   ; IX = el del turno
	bit 5,(ix+000h)		;2480   ; ya ha caido: la marca no cambia
	ret nz			;2484   ; ya no se mide
	ld hl,02422h		;2485   ; la linea desde la que se mide
	rst 10h			;2488
	ex de,hl			;2489   ; DE = la linea
	call distancia		;248a   ; distancia en metros y centimetros
	ld (0e2b6h),de		;248d   ; 0xE2B6: la distancia en 1/256 de metro, para los puntos
	bit 6,(ix+000h)		;2491   ; el rotulo del jugador 2
	jp z,numero_1		;2495   ; el 1
	jp numero_2		;2498   ; o el del 1
baja_puntos:		; Carreras: puntos (0xE2CA, con dos decimales en 0xE2C9) menos los de la prueba, en BCD
	ld de,(0e2bch)		;249b   ; 0xE2BC
	ld hl,0e2c9h		;249f   ; los decimales
	ld a,(hl)			;24a2   ; decimales
	sub e			;24a3
	daa			;24a4
	ld (hl),a			;24a5
	inc hl			;24a6
	ld a,(hl)			;24a7   ; unidades y decenas
	sbc a,d			;24a8
	daa			;24a9
	ld (hl),a			;24aa
	inc hl			;24ab
	ld a,(hl)			;24ac   ; centenas y miles
	sbc a,000h		;24ad
	daa			;24af
	ld (hl),a			;24b0
	ret nc			;24b1   ; aun quedan
	ld hl,00000h		;24b2   ; cero y no baja mas
	ld (0e2cah),hl		;24b5
	ld (0e2bch),hl		;24b8
	ret			;24bb   ; cero puntos para siempre

; ----------------------------------------------------------------------
; ===== LA PERTIGA EN MARCHA =====
; ----------------------------------------------------------------------
pertiga_sin_fuerza:		; Se ha quedado sin velocidad y vuelve al suelo: nulo
	ld (0e042h),a		;24bc   ; para el reloj 0xE042
	rst 20h			;24bf   ; 0xE033
	bit 5,a		;24c0   ; ya la habia soltado
	ret nz			;24c2   ; entonces es un vuelo, no una caida
	call ha_saltado		;24c3   ; da el intento por hecho
	res 4,(hl)		;24c6   ; el salto no vale
	jp nulo		;24c8   ; pide MISSED
pertiga_del_todo:		; Doce pasos sin soltarla: sale volando y derriba el liston
	call suelta_pertiga		;24cb
	jp derriba		;24ce   ; y tira el liston
suelta_pertiga:		; El atleta suelta la pertiga: vuela con la velocidad que le quede
	ld hl,DATA_vuelo_pertiga		;24d1   ; los datos de este vuelo
	ld bc,00068h		;24d4
	call arranca_salto		;24d7   ; y la pertiga desaparece del dibujo
	ld l,(ix+010h)		;24da   ; la velocidad, por cinco
	ld h,000h		;24dd
	push hl			;24df   ; v
	add hl,hl			;24e0
	add hl,hl			;24e1   ; cuatro veces v
	pop de			;24e2
	add hl,de			;24e3   ; cinco
	ld (ix+007h),l		;24e4   ; avance, en 1/256 de punto
	ld (ix+008h),h		;24e7
	jp ha_saltado		;24ea   ; ya ha saltado
pertiga_paso:		; Un paso de la pertiga: sube si queda velocidad y baja si no. Lo llama el reloj 0xE042
	ld a,(0e031h)		;24ed   ; 0xE031
	bit 0,a		;24f0   ; ya ha caido
	ret nz			;24f2
	bit 1,a		;24f3   ; bit 1: la anterior aun no se ha dibujado
	jr z,L_24FD		;24f5   ; no: a dibujar
	ld a,001h		;24f7   ; el cuadro que viene
	ld (0e042h),a		;24f9
	ret			;24fc
L_24FD:
	call atleta_del_turno		;24fd   ; IX = el del turno
	ld de,0e2bah		;2500   ; 0xE2BA: el paso, de 1 a 12
	ld a,(de)			;2503
	cp 00ch		;2504   ; ha llegado al final sin soltar
	jr z,pertiga_del_todo		;2506
	rst 20h			;2508
	bit 5,a		;2509   ; bit 5: el jugador la ha soltado
	jr z,pertiga_gasta		;250b
	bit 6,a		;250d   ; aun colgado
	push de			;250f
	call nz,suelta_pertiga		;2510   ; empieza el vuelo
	pop de			;2513
	jr pertiga_cae		;2514
pertiga_gasta:		; Cada paso gasta 4 de velocidad
	ld a,(ix+010h)		;2516   ; ix+16
	sub 004h		;2519
	ld b,001h		;251b   ; hacia arriba
	jr nc,pertiga_reloj		;251d   ; queda velocidad
pertiga_cae:		; Sin velocidad: hacia abajo
	ld b,0ffh		;251f
	ld a,003h		;2521   ; velocidad 3
pertiga_reloj:		; Cuadros hasta el paso siguiente: 8 menos la velocidad entre 16
	ld (ix+010h),a		;2523
	rra			;2526   ; entre 16
	rra			;2527
	rra			;2528
	rra			;2529
	and 007h		;252a   ; de 0 a 7
	sub 009h		;252c   ; de 0 a 7, al reves
	cpl			;252e
	ld (0e042h),a		;252f
	ld a,(de)			;2532
	add a,b			;2533   ; el paso que toca
	jr z,pertiga_sin_fuerza		;2534   ; de vuelta en el suelo
	ld (de),a			;2536   ; lo apunta
	rlca			;2537   ; ocho bytes por paso
	rlca			;2538
	rlca			;2539
	ld c,a			;253a
	ld b,000h		;253b
	ld hl,02574h		;253d   ; HL = los datos del paso
	add hl,bc			;2540   ; HL = 0x2574 + 8 veces el paso
	ld e,(hl)			;2541
	inc hl			;2542
	ld d,(hl)			;2543
	ld (0e12ch),de		;2544   ; inclinacion en X
	inc hl			;2548
	ld e,(hl)			;2549
	inc hl			;254a
	ld d,(hl)			;254b
	ld (0e12eh),de		;254c   ; y en Y
	inc hl			;2550
	ld a,(hl)			;2551
	ld (0e130h),a		;2552   ; puntos que mide
	inc hl			;2555   ; X e Y del atleta
	ld e,(hl)			;2556
	inc hl			;2557
	ld d,(hl)			;2558
	inc hl			;2559
	ld b,(hl)			;255a   ; y su postura
	ld hl,0e031h		;255b
	set 1,(hl)		;255e   ; bit 1 de 0xE031: dibujarla
	rst 20h			;2560   ; 0xE033
	bit 5,a		;2561
	ret nz			;2563   ; suelto: el atleta ya no cuelga
	ld (ix+00ah),e		;2564   ; X
	ld (ix+006h),d		;2567   ; Y
	ld a,b			;256a
	ld (0e296h),a		;256b
	call cambia_postura		;256e   ; cambia de postura
	ld a,b			;2571   ; la postura, con su bit 7
	and 080h		;2572   ; bit 7: reparto de sprites distinto
L_2574:
	jr z,pertiga_ajuste		;2574   ; no
	ld a,003h		;2576   ; desplazamiento 3
pertiga_ajuste:		; 0xE2D6: seis puntos a la derecha
	ld (0e2d6h),a		;2578
	ret			;257b

; ----------------------------------------------------------------------
; DATOS pasos_pertiga: Doce pasos: avance por punto en X y en Y (1/256),
;   puntos que mide, X e Y del atleta y postura
;   0x257c..0x25dc  (96 bytes)
DATA_pasos_pertiga:
	defw 00100h,00094h	; 257c
	defb 037h,01eh,05fh,018h	; 2580
	defb 000h,001h,0bah,000h	; 2584
	defb 034h,022h,05ch,018h	; 2588
	defb 000h,001h,0e7h,000h	; 258c
	defb 030h,029h,058h,018h	; 2590
	defb 0e7h,000h,000h,001h	; 2594
	defb 030h,02eh,055h,018h	; 2598
	defb 0bah,000h,000h,001h	; 259c
	defb 034h,032h,052h,018h	; 25a0
	defb 094h,000h,000h,001h	; 25a4
	defb 037h,038h,050h,018h	; 25a8
	defb 072h,000h,000h,001h	; 25ac
	defb 03ah,041h,036h,019h	; 25b0
	defb 053h,000h,000h,001h	; 25b4
	defb 03dh,047h,033h,019h	; 25b8
	defb 036h,000h,000h,001h	; 25bc
	defb 03fh,04bh,032h,019h	; 25c0
	defb 01bh,000h,000h,001h	; 25c4
	defb 040h,050h,032h,019h	; 25c8
	defb 000h,000h,000h,001h	; 25cc
	defb 040h,054h,031h,019h	; 25d0
	defb 0e5h,0ffh,000h,001h	; 25d4
	defb 040h,059h,032h,019h	; 25d8

; ----------------------------------------------------------------------
; DATOS vuelo_pertiga: El vuelo tras soltarla: ritmo, gravedad, cuadros, sin
;   256 mas, velocidad vertical y posturas
;   0x25dc..0x25e4  (8 bytes)
DATA_vuelo_pertiga:
	defb 050h,00dh,033h,000h	; 25dc
	defw 0ffbbh,025e4h	; 25e0  -> 0xffbb DATA_posturas_vuelo

; ----------------------------------------------------------------------
; DATOS posturas_vuelo: Tres posturas
;   0x25e4..0x25e9  (5 bytes)
DATA_posturas_vuelo:
	defb 003h	; 25e4
	defw 025e9h,025ech	; 25e5  -> DATA_posturas_vuelo_n DATA_posturas_vuelo_t

; ----------------------------------------------------------------------
; DATOS posturas_vuelo_n: Que postura; el bit 7 dice que mueve los sprites
;   0x25e9..0x25ec  (3 bytes)
DATA_posturas_vuelo_n:
	defb 08ah,01ah,089h	; 25e9

; ----------------------------------------------------------------------
; DATOS posturas_vuelo_t: En que cuadro
;   0x25ec..0x25ef  (3 bytes)
DATA_posturas_vuelo_t:
	defb 032h,01ah,008h	; 25ec

; ======================================================================
; CODIGO 0x25ef..0x2958  (873 bytes)
; ======================================================================


distancia_cero:		; Antes de la linea no hay distancia
	ld hl,00000h		;25ef
	ret			;25f2
distancia:		; Metros en H y centimetros en L (BCD) desde la linea DE. Sale DE = la distancia en 1/256 de metro
	ld l,(ix+012h)		;25f3   ; lo recorrido
	ld h,(ix+013h)		;25f6
	xor a			;25f9
	sbc hl,de		;25fa   ; HL = puntos pasados de la linea
	jr c,distancia_cero		;25fc   ; antes de la linea
	ld b,003h		;25fe
	ld a,(ix+011h)		;2600   ; con la fraccion
L_2603:
	rla			;2603   ; por ocho: de 32 a 256 por metro
	adc hl,hl		;2604
	djnz L_2603		;2606   ; HL por ocho, con los bits que entran de la fraccion
	push hl			;2608   ; la distancia sin convertir
	ld a,h			;2609   ; metros
	call a_bcd		;260a
	ld c,a			;260d   ; C = metros
	call por_diez		;260e   ; la parte que falta, por diez
	ld a,h			;2611   ; los decimetros
	rlca			;2612   ; la cifra, a la mitad alta
	rlca			;2613
	rlca			;2614
	rlca			;2615
	call por_diez		;2616   ; y otra vez: los centimetros
	or h			;2619   ; H = decimetro y L = centimetro
	ld l,a			;261a
	ld h,c			;261b   ; H = metros
	pop de			;261c   ; DE = la distancia sin convertir
	ret			;261d
por_diez:		; HL = L x 10
	ld h,000h		;261e
	ld d,h			;2620
	ld e,l			;2621
	add hl,hl			;2622   ; por cuatro
	add hl,hl			;2623
	add hl,de			;2624
	add hl,hl			;2625   ; por cinco y por dos
	ret			;2626
a_bcd:		; A en BCD: una cifra en cada mitad
	ld c,0ffh		;2627
L_2629:
	inc c			;2629   ; decenas
	sub 00ah		;262a
	jr nc,L_2629		;262c   ; otra decena
	add a,00ah		;262e   ; lo que ha sobrado
	sla c		;2630   ; a la mitad alta
	sla c		;2632
	sla c		;2634
	sla c		;2636
	or c			;2638   ; las dos cifras juntas
	ret			;2639
cero_puntos:		; Nulo: cero puntos
	ld de,00000h		;263a   ; DE = 0
	ret			;263d
calcula_puntos:		; DE = los puntos de la prueba, en BCD
	rst 28h			;263e   ; HL = 0xE034
	ld de,(0e2cah)		;263f   ; en las carreras y con liston ya estan
	ret z			;2643
	ld a,(0e033h)		;2644   ; carreras
	bit 3,a		;2647   ; bit 3: el salto vale
	jr z,cero_puntos		;2649   ; nulo
	bit 0,(hl)		;264b   ; altura y pertiga
	ret nz			;264d   ; ya valen los de 0xE2CA
	rst 8			;264e   ; salto de longitud
	cp 002h		;264f
	jr nz,L_265F		;2651   ; no es longitud
	ld e,(ix+012h)		;2653   ; a menos de 1024 puntos del principio
	ld d,(ix+013h)		;2656
	ld hl,0fc00h		;2659   ; no llega a dos metros: cero puntos
	add hl,de			;265c
	jr nc,cero_puntos		;265d   ; cero
L_265F:
	ld hl,02441h		;265f   ; lo que se suma, con signo
	rst 10h			;2662   ; la constante
	push hl			;2663
	ld hl,02455h		;2664   ; B = puntos por metro, C = 1 si hay que dividir entre dos
	rst 10h			;2667   ; el factor
	ld b,h			;2668
	ld c,l			;2669
	pop hl			;266a
	ld de,(0e2b6h)		;266b   ; la distancia en 1/256 de metro
	push hl			;266f   ; guarda la constante
	xor a			;2670   ; 24 bits
	ld h,a			;2671
	ld l,a			;2672
L_2673:
	add hl,de			;2673   ; distancia x puntos por metro
	adc a,000h		;2674
	djnz L_2673		;2676   ; B veces
	ld l,h			;2678   ; fuera la fraccion
	ld h,a			;2679
	pop de			;267a
	adc hl,de		;267b   ; mas la constante
	jp m,cero_puntos		;267d   ; si sale negativo, cero
	dec c			;2680   ; solo el peso
	jr nz,L_2687		;2681   ; C no era 1
	sra h		;2683   ; entre dos
	rr l		;2685
L_2687:
	ld de,00064h		;2687   ; a cuatro cifras BCD: primero las centenas
	xor a			;268a
	dec a			;268b   ; de cien en cien
L_268C:
	inc a			;268c
	sbc hl,de		;268d
	jr nc,L_268C		;268f   ; otra centena
	add hl,de			;2691   ; lo que ha sobrado
	call a_bcd		;2692   ; en D
	ld d,a			;2695
	ld a,l			;2696
	call a_bcd		;2697   ; y el resto en E
	ld e,a			;269a
	ret			;269b

; ----------------------------------------------------------------------
; ===== EL CRONO =====
; ----------------------------------------------------------------------
mas_una_decima:		; Suma una decima al crono. Lo llama el reloj 0xE043 cada seis cuadros
	rst 18h			;269c
	and 018h		;269d   ; nadie corriendo
	ret z			;269f
	xor a			;26a0
	ld (0e2cfh),a		;26a1   ; las centesimas vuelven a cero
	ld hl,(0e2cch)		;26a4   ; 0xE2CC: minutos, segundos (2) y decimas, en BCD
	ld a,l			;26a7
	add a,001h		;26a8
	daa			;26aa
	ld l,a			;26ab   ; con lo que se lleve
	ld a,h			;26ac
	adc a,000h		;26ad   ; segundos
	daa			;26af
	ld h,a			;26b0
	and 00fh		;26b1   ; las decenas de segundo
	cp 006h		;26b3   ; menos de sesenta
	jr c,guarda_crono		;26b5
	ld a,h			;26b7
	add a,00ah		;26b8   ; un minuto
	ld h,a			;26ba   ; A + 10: 60 segundos pasan a 100
	daa			;26bb
	jr nc,guarda_crono		;26bc   ; nueve minutos y 59,9 segundos: el crono se para
	ld hl,0e038h		;26be
	res 7,(hl)		;26c1   ; bits 7 y 6 de 0xE038: cronos parados
	res 6,(hl)		;26c3
	ret			;26c5
guarda_crono:		; Guarda el crono y pide pintar los que corren
	ld (0e2cch),hl		;26c6
	ld a,006h		;26c9
	ld (0e043h),a		;26cb   ; otras seis
	ld a,(0e038h)		;26ce
	bit 6,a		;26d1   ; bit 6
	call nz,crono_1		;26d3
	ld a,(0e038h)		;26d6
	bit 7,a		;26d9   ; bit 7
	ret z			;26db
marca_2_a_texto:		; El crono, para el atleta 2
	ld hl,(0e2cch)		;26dc
numero_2:		; Pasa HL a las siete casillas de la derecha
	ld de,0e11dh		;26df   ; siete casillas
	ld b,01ah		;26e2   ; 0x1A: el caracter del cero
	exx			;26e4
	ld de,02524h		;26e5   ; ":" y "."
	call numero_a_texto		;26e8
	ld hl,0e038h		;26eb   ; 0xE038
	set 3,(hl)		;26ee   ; bit 3 de 0xE038
	ret			;26f0
crono_final_2:		; Fin del crono 2: la ultima cifra, a cero
	ld hl,0e037h		;26f1   ; 0xE037
	set 7,(hl)		;26f4
	jr marca_2_a_texto		;26f6
crono_final_1:		; Fin del crono 1
	ld hl,0e037h		;26f8   ; 0xE037
	set 6,(hl)		;26fb
crono_1:		; El crono, para el atleta 1
	ld hl,(0e2cch)		;26fd
numero_1:		; Pasa HL a las siete casillas de la izquierda
	ld de,0e116h		;2700   ; siete casillas
	ld b,01ah		;2703   ; 0x1A
	exx			;2705
	ld de,02524h		;2706
	call numero_a_texto		;2709
	ld hl,0e038h		;270c   ; 0xE038
	set 2,(hl)		;270f   ; bit 2 de 0xE038
	ret			;2711
numero_a_texto:		; Escribe HL en BCD: como tiempo (1:23.4) o como metros (12.34)
	exx			;2712
	xor a			;2713   ; una casilla en blanco
	ld (de),a			;2714   ; la primera, siempre
	inc de			;2715
	ld c,000h		;2716   ; aun no ha salido ninguna cifra
	ld a,(0e034h)		;2718   ; en las de campo, metros
	rla			;271b
	jr c,metros_a_texto		;271c   ; son metros
	ld a,h			;271e   ; minutos
	call cifra_alta		;271f   ; los minutos
	xor a			;2722
	bit 0,c		;2723   ; si hay minutos, los dos puntos
	jr z,L_272A		;2725
	exx			;2727
	ld a,e			;2728   ; ":"
	exx			;2729
L_272A:
	ld (de),a			;272a   ; o nada
	inc de			;272b
	ld a,h			;272c   ; segundos
	call cifra		;272d   ; decenas de segundo
	ld c,001h		;2730   ; desde aqui salen todos los ceros
	ld a,l			;2732   ; las decimas
	call cifra_alta		;2733   ; unidades de segundo
	exx			;2736   ; el punto
	ld a,d			;2737   ; "."
	exx			;2738
	ld (de),a			;2739
	inc de			;273a
	ld a,l			;273b   ; decimas; la que falta la pone el cuadro
	jr cifra		;273c
metros_a_texto:		; Metros, punto y centimetros
	xor a			;273e
	ld (de),a			;273f   ; la casilla de delante
	inc de			;2740
	ld a,h			;2741
	call cifra_alta		;2742   ; decenas de metro
	ld c,001h		;2745
	ld a,h			;2747
	call cifra		;2748   ; unidades, aunque sean cero
	exx			;274b
	ld a,d			;274c   ; "."
	exx			;274d
	ld (de),a			;274e
	inc de			;274f
	ld a,l			;2750
	call cifra_alta		;2751   ; decimetros
	ld a,l			;2754
	jr cifra		;2755   ; centimetros
cifra_alta:		; La cifra de la mitad alta
	rrca			;2757   ; a la mitad baja
	rrca			;2758
	rrca			;2759
	rrca			;275a
cifra:		; Una cifra, sin ceros a la izquierda
	and 00fh		;275b
	jr nz,cifra_escribe		;275d   ; no es cero
	bit 0,c		;275f   ; C = 1: ya ha salido alguna
	jr nz,cifra_escribe		;2761   ; ya ha salido alguna: se escribe
	xor a			;2763   ; casilla en blanco
	ld (de),a			;2764
	inc de			;2765
	ret			;2766
cifra_escribe:		; B es el caracter del 0
	ld c,001h		;2767   ; ya ha salido alguna
	add a,b			;2769   ; el caracter
	ld (de),a			;276a
	inc de			;276b
	ret			;276c

; ----------------------------------------------------------------------
; ===== FIN DEL INTENTO =====
; ----------------------------------------------------------------------
fin_1:		; Atleta 1 en las de campo: si no ha saltado antes de la raya es nulo
	rst 20h			;276d
	bit 4,a		;276e   ; bit 4
	ld b,004h		;2770
	call z,pide_nulo		;2772   ; ha llegado a la raya sin saltar
meta_1:		; El atleta 1 ha acabado: para, calcula sus puntos y los guarda
	rst 18h			;2775   ; 0xE032
	res 6,(hl)		;2776   ; bits 6 y 4 de 0xE032: ya no corre
	res 4,(hl)		;2778
	ld hl,0e038h		;277a   ; 0xE038: bits 6 y 4
	res 4,(hl)		;277d   ; ni su crono ni su barra
	res 6,(hl)		;277f
	call puntua_1		;2781
	jr desaparece		;2784   ; lo comun
fin_2:		; Lo mismo para el atleta 2
	rst 20h			;2786
	bit 4,a		;2787
	ld b,008h		;2789
	call z,pide_nulo		;278b   ; ha llegado a la raya sin saltar
meta_2:		; El atleta 2 ha acabado
	rst 18h			;278e   ; 0xE032
	res 5,(hl)		;278f
	res 3,(hl)		;2791
	ld hl,0e038h		;2793   ; 0xE038: bits 7 y 5
	res 7,(hl)		;2796   ; su crono y su barra
	res 5,(hl)		;2798
	call puntua_2		;279a
desaparece:		; Bit 2 de ix+31: el atleta sale de la escena
	set 2,(ix+01fh)		;279d
para_tribuna:		; La tribuna deja de moverse
	ld hl,0e02fh		;27a1   ; 0xE02F, bit 0
	res 0,(hl)		;27a4
	ret			;27a6
pide_nulo:		; Pide SCRATCH, o MISSED en altura y pertiga. B = 4 el jugador 1 y 8 el 2
	rst 28h			;27a7
	bit 0,(hl)		;27a8
	inc hl			;27aa   ; 0xE036
	inc hl			;27ab
	ld a,b			;27ac
	jr z,L_27B1		;27ad   ; SCRATCH
	rlca			;27af   ; los bits de MISSED, dos mas a la izquierda
	rlca			;27b0
L_27B1:
	or (hl)			;27b1   ; junto a lo que hubiera
	ld (hl),a			;27b2
	ret			;27b3
puntua_1:		; Puntos del jugador 1: los escribe, guarda los mejores y suma el total
	call calcula_puntos		;27b4   ; los puntos
	push de			;27b7
	ld hl,0e124h		;27b8   ; cuatro cifras
	call puntos_a_texto		;27bb
	ld a,03ch		;27be   ; un segundo despues salen (reloj 0xE048)
	ld (0e048h),a		;27c0   ; 0xE048
	pop de			;27c3
	ld hl,(0e2d8h)		;27c4   ; los mejores de sus tres intentos
	call compara_puntos		;27c7
	jr nc,L_27CD		;27ca   ; los de ahora no son mas
	ex de,hl			;27cc   ; si
L_27CD:
	ld (0e2d8h),hl		;27cd
	ld de,0e2eeh		;27d0   ; 0xE2EE: el total, por la cifra baja
	ld bc,00105h		;27d3   ; bit 0 y turno 5
	jr suma_total		;27d6   ; lo comun
puntua_2:		; Lo mismo para el jugador 2
	call calcula_puntos		;27d8   ; los puntos
	push de			;27db
	ld hl,0e128h		;27dc
	call puntos_a_texto		;27df
	ld a,03ch		;27e2
	ld (0e049h),a		;27e4   ; 0xE049
	pop de			;27e7
	ld hl,(0e2dah)		;27e8
	call compara_puntos		;27eb
	jr nc,L_27F1		;27ee
	ex de,hl			;27f0   ; si
L_27F1:
	ld (0e2dah),hl		;27f1
	ld de,0e2f1h		;27f4
	ld bc,00206h		;27f7   ; bit 1 y turno 6
suma_total:		; Suma los mejores puntos al total de tres bytes BCD, si toca
	call toca_sumar		;27fa
	ret nz			;27fd   ; todavia no
	ld a,(de)			;27fe   ; unidades y decenas
	add a,l			;27ff
	daa			;2800   ; en decimal
	ld (de),a			;2801
	dec de			;2802
	ld a,(de)			;2803
	adc a,h			;2804   ; centenas y miles
	daa			;2805
	ld (de),a			;2806   ; a su sitio
	dec de			;2807
	ld a,(de)			;2808
	adc a,000h		;2809   ; y la que se lleve
	daa			;280b
	ld (de),a			;280c
	ret			;280d
compara_puntos:		; Compara HL y DE
	ld a,h			;280e   ; primero los altos
	cp d			;280f   ; centenas y miles
	ret nz			;2810
	ld a,l			;2811
	cp e			;2812   ; decenas y unidades
	ret			;2813
puntos_a_texto:		; DE en cuatro cifras. Bit 4 del atleta: 1000 puntos o mas
	ld c,000h		;2814   ; aun no ha salido ninguna cifra
	ld a,d			;2816
	cp 010h		;2817   ; de 1000 en adelante hay aplauso
	push af			;2819   ; el resultado, para el final
	call cifra_alta_de_a		;281a   ; miles
	ld a,d			;281d
	call cifra_total		;281e   ; centenas
	ld a,e			;2821
	call cifra_alta_de_a		;2822   ; decenas
	ld c,001h		;2825   ; las unidades salen siempre
	ld a,e			;2827
	call cifra_total		;2828   ; unidades
	pop af			;282b
	res 4,(ix+000h)		;282c   ; menos de 1000
	ret c			;2830   ; menos de 1000
	set 4,(ix+000h)		;2831
	ret			;2835
toca_sumar:		; Z si hay que sumar: carreras, siempre; campo, al acabar el tercer intento
	ld a,(0e02eh)		;2836   ; 0xE02E, bits 0 y 1
	and b			;2839   ; acaba de pasar el liston: aun sigue
	ret nz			;283a
	ld a,(0e034h)		;283b   ; carreras
	bit 7,a		;283e   ; bit 7
	ret z			;2840   ; carrera: se suma ya
	ld a,(0e2deh)		;2841   ; el ultimo turno del jugador
	cp c			;2844
	ret			;2845
totales:		; Escribe los totales cuando la prueba ha acabado
	ld hl,0e035h		;2846   ; 0xE035
	bit 0,(hl)		;2849
	ret z			;284b   ; aun no
	bit 4,(hl)		;284c   ; bit 4: fin del decatlon
	jr z,L_2859		;284e   ; no es el final
	ld hl,0e031h		;2850   ; 0xE031
	set 4,(hl)		;2853   ; GAME OVER
	dec hl			;2855
	dec hl			;2856
	set 7,(hl)		;2857   ; 0xE02F, bit 7: la franja de abajo vuelve a alternar logotipo y copyright
L_2859:
	ld hl,0e030h		;2859   ; 0xE030
	set 6,(hl)		;285c   ; hace sitio arriba
	ld de,0e2ech		;285e
	ld hl,0e2e0h		;2861   ; el del jugador 1
	call total_a_texto		;2864
	ld hl,0e037h		;2867   ; 0xE037, bit 2
	set 2,(hl)		;286a
	call un_jugador		;286c
	ret z			;286f   ; un jugador
	ld de,0e2efh		;2870
	ld hl,0e2e6h		;2873   ; el del 2
	call total_a_texto		;2876
	ld hl,0e037h		;2879
	set 3,(hl)		;287c   ; 0xE037, bit 3
	ret			;287e
total_a_texto:		; Los tres bytes BCD de DE en seis caracteres
	ld c,000h		;287f
	call cifra_alta_total		;2881   ; centenas de millar
	call cifra_baja		;2884   ; decenas de millar
	call cifra_alta_total		;2887   ; millares
	call cifra_baja		;288a   ; centenas
	call cifra_alta_total		;288d   ; decenas
	ld c,001h		;2890   ; la ultima cifra sale aunque sea cero
cifra_baja:		; La mitad baja y avanza
	ld a,(de)			;2892
	inc de			;2893
	jr cifra_total		;2894   ; y a escribirla
cifra_alta_total:		; La mitad alta
	ld a,(de)			;2896
cifra_alta_de_a:		; La mitad alta de A
	rrca			;2897   ; a la mitad baja
	rrca			;2898
	rrca			;2899
	rrca			;289a
cifra_total:		; Una cifra sin ceros delante
	and 00fh		;289b
	jr nz,cifra_total_escribe		;289d   ; no es cero
	bit 0,c		;289f
	jr nz,cifra_total_escribe		;28a1   ; ya ha salido alguna
	ld (hl),000h		;28a3   ; en blanco
	inc hl			;28a5
	ret			;28a6
cifra_total_escribe:		; El caracter 0x1A es el cero
	ld c,001h		;28a7
	add a,01ah		;28a9   ; 0x1A
	ld (hl),a			;28ab
	inc hl			;28ac
	ret			;28ad

; ----------------------------------------------------------------------
; ===== EL BOTON DE SALTAR Y LANZAR =====
; ----------------------------------------------------------------------
ha_saltado:		; Marca el intento como valido y hecho, y deja seguir al guion
	set 5,(ix+000h)		;28ae   ; bit 5 del atleta
marca_hecho:		; Vale, ya ha saltado y el boton deja de contar
	rst 20h			;28b2   ; 0xE033
	set 3,(hl)		;28b3   ; vale
	set 4,(hl)		;28b5   ; ya ha saltado
	res 6,(hl)		;28b7   ; el boton ya no cuenta
	ret			;28b9
boton_y_para:		; A distinto de cero si el del turno pulsa el boton pudiendo. Deja de correr
	call turno_de		;28ba
	jr nc,L_28C7		;28bd   ; le toca al 2
	call boton_1		;28bf
	ret z			;28c2   ; no
	res 4,(hl)		;28c3   ; bit 4 de 0xE032: el 1 ya no corre
	jr sin_mando		;28c5
L_28C7:
	call boton_2		;28c7
	ret z			;28ca   ; no
	res 3,(hl)		;28cb   ; bit 3: el 2
sin_mando:		; El mando ya no cuenta para la velocidad
	ld hl,0e038h		;28cd   ; 0xE038
	res 4,(hl)		;28d0
	res 5,(hl)		;28d2
	ret			;28d4
boton_1:		; Boton del jugador 1: distinto de cero si vale y lleva velocidad
	rst 20h			;28d5
	bit 6,a		;28d6   ; aun no vale
	ret z			;28d8
	rst 18h			;28d9
	bit 4,(hl)		;28da   ; el 1 no corre
	ret z			;28dc   ; no
	ld a,(0e3c1h)		;28dd   ; su mando
	and 030h		;28e0   ; cualquiera de los dos
	ret z			;28e2   ; no
	ld ix,0e180h		;28e3
	call desde_donde		;28e7
	jr c,no_vale		;28ea   ; aun no ha llegado a donde se puede
	ld a,(ix+010h)		;28ec   ; y la velocidad no es cero
	and a			;28ef   ; velocidad
	ret			;28f0
no_vale:		; A = 0
	xor a			;28f1   ; y Z
	ret			;28f2
boton_2:		; Boton del jugador 2
	rst 20h			;28f3
	bit 6,a		;28f4
	ret z			;28f6   ; aun no vale
	rst 18h			;28f7
	bit 3,(hl)		;28f8
	ret z			;28fa   ; no corre
	ld a,(0e3c2h)		;28fb   ; su mando
	and 030h		;28fe
	ret z			;2900   ; no
	ld ix,0e1f0h		;2901
	call desde_donde		;2905
	jr c,no_vale		;2908   ; aun no ha llegado
	ld a,(ix+010h)		;290a
	and a			;290d
	ret			;290e
desde_donde:		; Acarreo si aun no ha llegado al punto desde el que vale el boton
	push hl			;290f
	ld hl,02406h		;2910   ; la tabla de donde empieza a valer
	call pasa_de		;2913
	pop hl			;2916
	ret			;2917

; ----------------------------------------------------------------------
; ===== TECLADO Y MANDOS =====
; ----------------------------------------------------------------------
lee_entradas:		; Lee las teclas de menu y los dos mandos
	call lee_menu		;2918   ; las teclas de menu
	ld (0e3c3h),a		;291b
	ld hl,0e2f4h		;291e   ; la tecla de la vez anterior
	ld de,0e3c3h		;2921
	ld bc,0e29fh		;2924   ; solo cuenta al cambiar
	call tecla_nueva		;2927   ; compara y apunta
	ld b,000h		;292a   ; primer puerto
	call lee_mando		;292c
	ld (0e3c1h),a		;292f   ; el del jugador 1
	call un_jugador		;2932
	ret z			;2935   ; un jugador: no hace falta mas
	ld b,040h		;2936   ; segundo puerto
	call lee_mando		;2938
	ld (0e3c2h),a		;293b   ; el del 2
	ret			;293e
lee_menu:		; A = 5 si se pulsa el 0, 2 el 1, 8 el 2, 6 RETURN, 9 SELECT y 15 STOP
	ld hl,DATA_teclas_menu		;293f
	ld b,006h		;2942   ; seis teclas
L_2944:
	in a,(0aah)		;2944   ; elige la fila
	and 0f0h		;2946   ; sin tocar la mitad alta del puerto
	or (hl)			;2948
	inc hl			;2949
	out (0aah),a		;294a   ; fila elegida
	in a,(0a9h)		;294c   ; lo que hay en ella
	cpl			;294e   ; uno lo pulsado
	and (hl)			;294f   ; esa tecla
	inc hl			;2950
	ld a,(hl)			;2951   ; su numero
	inc hl			;2952
	ret nz			;2953   ; esta es
	djnz L_2944		;2954
	xor a			;2956   ; ninguna
	ret			;2957

; ----------------------------------------------------------------------
; DATOS teclas_menu: Fila del teclado, bit y numero que se le da
;   0x2958..0x296a  (18 bytes)
DATA_teclas_menu:
	defb 000h,001h,005h	; 2958
	defb 000h,002h,002h	; 295b
	defb 000h,004h,008h	; 295e
	defb 007h,080h,006h	; 2961
	defb 007h,040h,009h	; 2964
	defb 007h,010h,00fh	; 2967

; ======================================================================
; CODIGO 0x296a..0x2af3  (393 bytes)
; ======================================================================


lee_mando:		; A = mando del puerto B (0 o 0x40): bit 2 izquierda, 3 derecha y 4 boton. Si no se mueve, vale el teclado
	ld a,00fh		;296a   ; registro 15 del PSG: elige puerto
	out (0a0h),a		;296c
	in a,(0a2h)		;296e
	and 08fh		;2970
	or b			;2972   ; y el resto de los bits como estan
	out (0a1h),a		;2973
	ld a,00eh		;2975   ; registro 14: el mando
	out (0a0h),a		;2977
	in a,(0a2h)		;2979   ; uno lo pulsado
	cpl			;297b
	and 03fh		;297c   ; a uno lo pulsado
	ld hl,0e02eh		;297e
	jr z,lee_teclado		;2981   ; sin tocar
	set 4,(hl)		;2983   ; bit 4 de 0xE02E: se ha usado un mando
	ret			;2985   ; A = el mando
lee_teclado:		; Sin mandos: cursores y barra espaciadora
	bit 4,(hl)		;2986   ; si se ha usado un mando, el teclado ya no cuenta
	ret nz			;2988   ; nada
	in a,(0aah)		;2989   ; fila 8 del teclado
	and 0f0h		;298b
	or 008h		;298d
	out (0aah),a		;298f
	in a,(0a9h)		;2991
	cpl			;2993   ; uno lo pulsado
	rrca			;2994   ; los bits, donde los tiene un mando
	rrca			;2995
	ld b,a			;2996   ; B = la fila, girada
	rrca			;2997
	rrca			;2998
	and 018h		;2999   ; derecha y espacio
	ld c,a			;299b   ; C = derecha y espacio
	ld a,b			;299c
	and 004h		;299d   ; izquierda
	or c			;299f   ; todo junto
	ret			;29a0
tecla_nueva:		; Guarda la tecla en BC solo si ha cambiado
	ld a,(de)			;29a1   ; la de ahora
	and 00fh		;29a2
	cp (hl)			;29a4   ; la de antes
	ld (hl),a			;29a5
	ret z			;29a6   ; sigue igual
	ld (bc),a			;29a7
	ret			;29a8

; ----------------------------------------------------------------------
; ===== RELOJES =====
; ----------------------------------------------------------------------
atleta_del_turno:		; IX = el atleta que tiene el turno
	call turno_de		;29a9
	ld ix,0e180h		;29ac
	ret c			;29b0   ; el 1
	ld ix,0e1f0h		;29b1   ; el 2
	ret			;29b5
boton_vale:		; Reloj 0xE045: el boton ya vale
	ld hl,0e033h		;29b6   ; 0xE033, bit 6
	set 6,(hl)		;29b9
reloj_vacio:		; Relojes 0xE046 y 0xE047: al acabar no hacen nada
	ret			;29bb
puntos_1_listos:		; Reloj 0xE048: escribe los puntos del jugador 1
	ld a,(0e180h)		;29bc
	bit 5,a		;29bf   ; aun corre
	ret z			;29c1   ; aun no se ha apartado
	ld hl,0e037h		;29c2
	set 4,(hl)		;29c5   ; bit 4 de 0xE037
	jr aplauso		;29c7
puntos_2_listos:		; Reloj 0xE049: los del jugador 2
	ld a,(0e1f0h)		;29c9
	bit 5,a		;29cc   ; el guion del 2 ya ha acabado
	ret z			;29ce
	ld hl,0e037h		;29cf
	set 5,(hl)		;29d2   ; bit 5
aplauso:		; Con 1000 puntos o mas, sonido 1
	bit 4,a		;29d4
	jr z,y_totales		;29d6   ; no llega a 1000
	ld a,002h		;29d8
	ld (0e2feh),a		;29da
y_totales:		; Y los totales, si la prueba ha acabado
	jp totales		;29dd
atiende_relojes:		; Hace lo que toque por cada reloj que haya llegado a cero
	ld hl,0e041h		;29e0   ; los de segundos (0xE041)
	ld a,(hl)			;29e3
	and a			;29e4
	jr z,L_29F9		;29e5   ; ninguno
	ld (hl),000h		;29e7   ; atendidos
	rra			;29e9
	push af			;29ea
	call c,va_a_intento		;29eb   ; 0xE04C: intento siguiente
	pop af			;29ee
	rra			;29ef
	push af			;29f0
	call c,va_a_siguiente		;29f1   ; 0xE04B: prueba siguiente
	pop af			;29f4
	rra			;29f5
	call c,cuenta_descanso		;29f6   ; 0xE04A: otro minuto sin tocar nada
L_29F9:
	ld hl,0e040h		;29f9   ; y los de cuadros (0xE040)
	ld a,(hl)			;29fc
	and a			;29fd
	jr z,L_2A30		;29fe   ; ninguno
	ld (hl),000h		;2a00   ; atendidos
	rra			;2a02
	push af			;2a03
	call c,puntos_2_listos		;2a04   ; 0xE049: puntos del 2
	pop af			;2a07
	rra			;2a08
	push af			;2a09
	call c,puntos_1_listos		;2a0a   ; 0xE048: puntos del 1
	pop af			;2a0d
	rra			;2a0e
	push af			;2a0f
	call c,reloj_vacio		;2a10   ; 0xE047
	pop af			;2a13
	rra			;2a14
	push af			;2a15
	call c,reloj_vacio		;2a16   ; 0xE046
	pop af			;2a19
	rra			;2a1a
	push af			;2a1b
	call c,boton_vale		;2a1c   ; 0xE045: vale el boton
	pop af			;2a1f
	rra			;2a20
	push af			;2a21
	call c,cuenta_atras		;2a22   ; 0xE044: READY, SET, GO
	pop af			;2a25
	rra			;2a26
	push af			;2a27
	call c,mas_una_decima		;2a28   ; 0xE043: una decima
	pop af			;2a2b
	rra			;2a2c
	call c,pertiga_paso		;2a2d   ; 0xE042: la pertiga
L_2A30:
	ret			;2a30
descuenta_relojes:		; Un cuadro menos en los ocho relojes de 0xE042 y, cada 60, un segundo menos en los tres de 0xE04A
	ld de,0e040h		;2a31   ; 0xE040
	ld hl,0e042h		;2a34
	ld a,(de)			;2a37
	and a			;2a38   ; el bucle principal aun no ha atendido los anteriores
	ld b,008h		;2a39
	call z,baja_relojes		;2a3b   ; bits en C
	inc de			;2a3e   ; 0xE041
	ld a,(de)			;2a3f
	and a			;2a40
	ret nz			;2a41   ; lo mismo con los de segundos
	ld hl,0e3c0h		;2a42
	dec (hl)			;2a45   ; 0xE3C0: cuadros que faltan para el segundo
	ret nz			;2a46   ; aun no
	ld (hl),03ch		;2a47   ; 60
	ld hl,0e04ah		;2a49   ; 0xE04A, 0xE04B y 0xE04C
	ld b,003h		;2a4c
baja_relojes:		; B relojes: un bit de C por cada uno que llega a cero
	ld a,(hl)			;2a4e
	and a			;2a4f   ; parado
	jr z,L_2A56		;2a50
	dec (hl)			;2a52
	jr nz,L_2A56		;2a53   ; aun le queda
	scf			;2a55   ; acarreo: ha llegado
L_2A56:
	rl c		;2a56   ; el bit entra por la derecha
	inc hl			;2a58
	djnz baja_relojes		;2a59
	ld a,c			;2a5b
	ld (de),a			;2a5c   ; 0xE040 o 0xE041
	ret			;2a5d

; ----------------------------------------------------------------------
; ===== ESCRIBIR EN LA VRAM =====
; ----------------------------------------------------------------------
llena_vram:		; B veces el byte C desde DE
	call direccion_de		;2a5e
	jr sigue_llenando		;2a61
sigue_llenando:		; Lo mismo donde estaba
	ld a,c			;2a63   ; A = el byte
repite_a:		; B veces el byte A
	nop			;2a64   ; da tiempo al VDP
	out (098h),a		;2a65
	djnz repite_a		;2a67   ; hasta B veces
	ret			;2a69
borra_rectangulo:		; Rectangulo de D filas y E columnas con el byte A
	ld c,020h		;2a6a   ; 32 casillas por fila
L_2A6C:
	ex af,af'			;2a6c
	call direccion_hl		;2a6d   ; la direccion de la fila
	ex af,af'			;2a70
	ld b,e			;2a71   ; E casillas
	call repite_a		;2a72
	add hl,bc			;2a75   ; la fila siguiente
	dec d			;2a76
	jr nz,L_2A6C		;2a77
	ret			;2a79
copia_a_vram:		; BC bytes de HL a DE en la VRAM
	call direccion_de		;2a7a
	ld d,b			;2a7d   ; las tandas de 256
	ld b,c			;2a7e   ; la primera tanda, lo que sobre de 256
L_2A7F:
	call manda_bytes		;2a7f
	dec d			;2a82   ; las demas, enteras
	jp p,L_2A7F		;2a83
	ret			;2a86
rectangulo:		; Rectangulo de B filas y C columnas en HL. Los nombres, en HL alternativo
	ld de,00020h		;2a87
L_2A8A:
	call direccion_hl		;2a8a   ; la direccion de la fila
	add hl,de			;2a8d   ; HL + 32
	ld a,c			;2a8e
	exx			;2a8f   ; los registros de los nombres
	ld c,098h		;2a90   ; el puerto de datos
	ld b,a			;2a92
	call manda_bytes		;2a93   ; una fila
	exx			;2a96
	djnz L_2A8A		;2a97   ; otra
	ret			;2a99
direccion_hl:		; Direccion HL para escribir
	ld a,l			;2a9a   ; byte bajo
	out (099h),a		;2a9b
	ld a,h			;2a9d
	or 040h		;2a9e   ; bit 6: para escribir
	out (099h),a		;2aa0
	ret			;2aa2
numera_rectangulo:		; D filas de E casillas con caracteres seguidos, desde A' + 1
	ld c,020h		;2aa3
L_2AA5:
	call direccion_hl		;2aa5   ; la direccion de la fila
	ld b,e			;2aa8
	ex af,af'			;2aa9
L_2AAA:
	inc a			;2aaa   ; el caracter siguiente
	out (098h),a		;2aab
	djnz L_2AAA		;2aad
	ex af,af'			;2aaf
	add hl,bc			;2ab0   ; HL + 32
	dec d			;2ab1
	jr nz,L_2AA5		;2ab2
	ret			;2ab4
apaga:		; Apaga la pantalla y calla
	ld bc,00182h		;2ab5
	call pone_registro		;2ab8   ; registro 1 con la pantalla apagada
	jp sonido_calla		;2abb
direccion_de:		; Direccion DE para escribir
	ld a,e			;2abe   ; byte bajo
	out (099h),a		;2abf
	ld a,d			;2ac1
	or 040h		;2ac2   ; bit 6: para escribir
	out (099h),a		;2ac4
	ret			;2ac6
manda_buffer:		; B bytes de 0xE050
	ld hl,0e050h		;2ac7
manda_bytes:		; B bytes de HL al puerto de datos
	ld c,098h		;2aca
	outi		;2acc   ; el `outi` ya descuenta B
	jp nz,manda_bytes		;2ace
	ret			;2ad1
pone_registro:		; Registro B del VDP con el valor C
	ld a,c			;2ad2   ; el valor
	out (099h),a		;2ad3
	ld a,b			;2ad5
	or 080h		;2ad6   ; bit 7: es un registro
	out (099h),a		;2ad8
	ret			;2ada
tres_registros:		; Tres parejas valor y registro de HL
	ld d,003h		;2adb
L_2ADD:
	ld c,(hl)			;2add   ; el valor
	inc hl			;2ade
	ld b,(hl)			;2adf   ; el registro
	inc hl			;2ae0
	call pone_registro		;2ae1
	dec d			;2ae4   ; tres
	jr nz,L_2ADD		;2ae5
	ret			;2ae7
borra_variables:		; BC + 1 bytes a cero desde 0xE02F
	ld hl,0e02fh		;2ae8
	ld de,0e030h		;2aeb   ; 0xE030
	ld (hl),000h		;2aee   ; el primero, y el `ldir` lo repite
	ldir		;2af0   ; BC mas
	ret			;2af2

; ----------------------------------------------------------------------
; DATOS resto_de_la_bios: 31 bytes que son los de la BIOS del MSX en esta
;   misma direccion: el programa se monto encima de una copia suya
;   0x2af3..0x2b12  (31 bytes)
DATA_resto_de_la_bios:
	defb 0cdh,0dch,02ch,0cdh,09ah,026h,021h,03bh,02dh,0c3h,03bh,02ch,0cdh,071h,02eh,0c8h	; 2af3  ..,..&!;-.;,.q..
	defb 0fah,05ah,047h,0cdh,04dh,02ch,03ah,0f6h,0f7h,0b7h,01fh,0ceh,020h,032h,047h	; 2b03  .ZG.M,:..... 2G

; ----------------------------------------------------------------------
; DATOS piezas_b: Donde esta cada dibujo de la segunda pieza (dos sprites), 0
;   a 14
;   0x2b12..0x2b30  (30 bytes)
DATA_piezas_b:
	defw 02bc4h,02bdch,02bfeh,02c1ah,02c3dh	; 2b12
	defw 02c63h,036c3h,036e7h,03624h,03613h	; 2b1c
	defw 02c7eh,02c92h,036a2h,03635h,03649h	; 2b26

; ----------------------------------------------------------------------
; DATOS piezas_c: La tercera pieza: 0 a 17 de cuatro sprites y 20 a 25 de dos.
;   1 a 17 son para cuando no hay segunda
;   0x2b30..0x2b64  (52 bytes)
DATA_piezas_c:
	defw 00000h,02ca3h,03708h,02cd2h,02cf0h,02d22h	; 2b30
	defw 02d52h,02d76h,02dc6h,02df8h,02e1bh,02e50h	; 2b3c
	defw 02e74h,02ea5h,02ee2h,02f3ch,02f79h,02fb6h	; 2b48
	defw 02fech,0373ch,035e2h,037ach,035f1h,037c3h	; 2b54
	defw 03604h,037ddh	; 2b60  -> DATA_pieza_c_24 DATA_pieza_c_25

; ----------------------------------------------------------------------
; DATOS piezas_a: La primera pieza, cabeza y tronco (cuatro sprites), 0 a 20
;   0x2b64..0x2b8e  (42 bytes)
DATA_piezas_a:
	defw 03012h,03016h,0302ch,03044h,0365ah,0305bh,0306eh	; 2b64
	defw 0308fh,030adh,030d3h,030eah,03115h,03133h,03163h	; 2b72
	defw 03184h,0319eh,0367ch,031b2h,031c3h,0375ah,03773h	; 2b80

; ----------------------------------------------------------------------
; DATOS piezas_d: La cuarta pieza, las piernas (cuatro sprites), 0 a 26
;   0x2b8e..0x2bc4  (54 bytes)
DATA_piezas_d:
	defw 031ebh,03218h,03241h,0327ch,032b1h,032e4h,03317h,00000h,0333dh	; 2b8e
	defw 03784h,0336bh,03396h,033b7h,03409h,03451h,03461h,03498h,034d5h	; 2ba0
	defw 034f0h,03518h,0352eh,03554h,0355ah,03576h,0359eh,035cch,03793h	; 2bb2

; ----------------------------------------------------------------------
; DATOS pieza_b_00: 2 sprites
;   0x2bc4..0x2bdc  (24 bytes)
DATA_pieza_b_00:
	defb 010h,0c9h,001h,007h,047h,0ech,0e4h,0e0h,0e0h,0c0h,0c1h,0c3h,081h,042h,0fch,0f0h	; 2bc4  ....G........B..
	defb 005h,041h,00ch,005h,0c2h,080h,009h,000h	; 2bd4  .A......

; ----------------------------------------------------------------------
; DATOS pieza_b_01: 2 sprites
;   0x2bdc..0x2bfe  (34 bytes)
DATA_pieza_b_01:
	defb 011h,042h,001h,003h,0c2h,007h,0c3h,003h,0c3h,001h,005h,049h,0f0h,0f0h,078h,078h	; 2bdc  .B.........I..xx
	defb 038h,03fh,03fh,01eh,008h,006h,041h,001h,003h,043h,060h,0e0h,0e0h,008h,042h,0c0h	; 2bec  8??...A..C`...B.
	defb 0e0h,000h	; 2bfc

; ----------------------------------------------------------------------
; DATOS pieza_b_02: 2 sprites
;   0x2bfe..0x2c1a  (28 bytes)
DATA_pieza_b_02:
	defb 011h,046h,001h,003h,007h,007h,007h,003h,009h,0c4h,078h,048h,070h,070h,078h,03ch	; 2bfe  .F........xHppx<
	defb 00ch,007h,003h,001h,003h,041h,002h,00ah,0c2h,080h,004h,000h	; 2c0e  .....A......

; ----------------------------------------------------------------------
; DATOS pieza_b_03: 2 sprites
;   0x2c1a..0x2c3d  (35 bytes)
DATA_pieza_b_03:
	defb 010h,0c2h,001h,0c3h,003h,043h,007h,006h,006h,0c3h,007h,0c4h,003h,001h,045h,0e8h	; 2c1a  .....C........E.
	defb 0e0h,0e0h,0e0h,0c0h,003h,043h,006h,007h,001h,002h,043h,080h,080h,00ch,009h,0c2h	; 2c2a  .....C....C.....
	defb 080h,005h,000h	; 2c3a

; ----------------------------------------------------------------------
; DATOS pieza_b_04: 2 sprites
;   0x2c3d..0x2c63  (38 bytes)
DATA_pieza_b_04:
	defb 010h,044h,003h,007h,00fh,00eh,0c4h,00ch,0c2h,004h,0c3h,00ch,003h,043h,0f0h,0f0h	; 2c3d  .D...........C..
	defb 0e0h,003h,043h,003h,003h,006h,005h,042h,001h,003h,004h,044h,030h,070h,0e0h,080h	; 2c4d  ..C....B...D0p..
	defb 005h,043h,080h,0c0h,0e0h,000h	; 2c5d

; ----------------------------------------------------------------------
; DATOS pieza_b_05: 2 sprites
;   0x2c63..0x2c7e  (27 bytes)
DATA_pieza_b_05:
	defb 012h,0c2h,001h,0c3h,003h,041h,001h,008h,04dh,0f8h,0f8h,0e0h,0c0h,0c0h,080h,087h	; 2c63  .....A..M.......
	defb 0c7h,0c5h,060h,060h,038h,01ch,002h,041h,002h,010h,000h	; 2c73  ..``8..A...

; ----------------------------------------------------------------------
; DATOS pieza_b_10: 2 sprites
;   0x2c7e..0x2c92  (20 bytes)
DATA_pieza_b_10:
	defb 010h,044h,03fh,00fh,001h,001h,00ch,082h,041h,07fh,00ch,043h,00fh,080h,080h,00ch	; 2c7e  .D?.....A..C....
	defb 042h,0c0h,0e0h,000h	; 2c8e

; ----------------------------------------------------------------------
; DATOS pieza_b_11: 2 sprites
;   0x2c92..0x2ca3  (17 bytes)
DATA_pieza_b_11:
	defb 010h,044h,03fh,00fh,001h,001h,00ch,082h,041h,07fh,00ch,043h,006h,080h,080h,00eh	; 2c92  .D?.....A..C....
	defb 000h	; 2ca2

; ----------------------------------------------------------------------
; DATOS pieza_c_01: 4 sprites
;   0x2ca3..0x2cd2  (47 bytes)
DATA_pieza_c_01:
	defb 03fh,041h,001h,008h,041h,010h,0c4h,01fh,0c3h,03fh,009h,050h,080h,0e0h,0f0h,0f0h	; 2ca3  ?A..A....?.P....
	defb 0e0h,0e0h,0c0h,003h,003h,007h,007h,00fh,02fh,03fh,03fh,02fh,0c3h,060h,041h,0e0h	; 2cb3  ......../??/.`A.
	defb 0c3h,0c0h,0c3h,08eh,048h,01ch,03ch,03ch,07ch,078h,0f8h,070h,010h,005h,000h	; 2cc3  ....H.<<|x.p...

; ----------------------------------------------------------------------
; DATOS pieza_c_03: 4 sprites
;   0x2cd2..0x2cf0  (30 bytes)
DATA_pieza_c_03:
	defb 015h,0c2h,007h,016h,0c3h,001h,007h,049h,006h,00ch,01ch,078h,0f0h,0f0h,0e0h,0e0h	; 2cd2  .......I...x....
	defb 0c0h,005h,0c2h,0c0h,032h,047h,018h,058h,070h,030h,030h,070h,070h,000h	; 2ce2  ....2G.Xp00pp.

; ----------------------------------------------------------------------
; DATOS pieza_c_04: 4 sprites
;   0x2cf0..0x2d22  (50 bytes)
DATA_pieza_c_04:
	defb 005h,0c2h,001h,0c2h,003h,0c2h,007h,0c4h,00fh,045h,007h,018h,038h,078h,07fh,081h	; 2cf0  .........E..8x..
	defb 04bh,0feh,0feh,0fch,0fch,0f8h,0f0h,0f0h,0e0h,0e0h,0e0h,0c0h,010h,0c3h,007h,004h	; 2d00  K...............
	defb 043h,003h,003h,006h,004h,042h,010h,030h,020h,041h,080h,005h,043h,070h,0f0h,0e0h	; 2d10  C....B.0 A..Cp..
	defb 017h,000h	; 2d20

; ----------------------------------------------------------------------
; DATOS pieza_c_05: 4 sprites
;   0x2d22..0x2d52  (48 bytes)
DATA_pieza_c_05:
	defb 001h,0c6h,001h,002h,0c4h,001h,003h,043h,0c4h,0feh,0feh,082h,0c4h,0feh,084h,041h	; 2d22  .......C.......A
	defb 03eh,002h,041h,001h,00ch,0c3h,001h,043h,03bh,001h,001h,004h,0c2h,001h,004h,043h	; 2d32  >.A....C;......C
	defb 0c1h,0f3h,0f1h,00ah,0c2h,080h,014h,0c2h,080h,00ah,041h,080h,0c3h,0c0h,010h,000h	; 2d42  ..........A.....

; ----------------------------------------------------------------------
; DATOS pieza_c_06: 4 sprites
;   0x2d52..0x2d76  (36 bytes)
DATA_pieza_c_06:
	defb 006h,041h,0c0h,0c3h,0e0h,0c2h,0c0h,01eh,046h,030h,03ch,01eh,00fh,007h,007h,00eh	; 2d52  .A......F0<.....
	defb 042h,0c0h,0e0h,02ah,046h,001h,003h,003h,007h,01eh,03ch,00ah,046h,080h,080h,004h	; 2d62  B..*F.....<.F...
	defb 00ch,00ch,004h,000h	; 2d72

; ----------------------------------------------------------------------
; DATOS pieza_c_07: 4 sprites
;   0x2d76..0x2dc6  (80 bytes)
DATA_pieza_c_07:
	defb 046h,002h,004h,00ch,01ch,03fh,03fh,0c3h,07fh,0c2h,0feh,0c2h,0f8h,0c3h,0f0h,002h	; 2d76  F....??.........
	defb 046h,020h,020h,0e0h,0e0h,0c0h,080h,008h,041h,001h,0c3h,003h,006h,046h,001h,007h	; 2d86  F  .....A....F..
	defb 007h,00fh,00fh,00ch,082h,043h,0d3h,0d0h,010h,004h,041h,01fh,083h,043h,0e3h,083h	; 2d96  .....C....A..C..
	defb 003h,00dh,043h,003h,003h,006h,00ch,042h,0c0h,080h,002h,042h,080h,0f0h,081h,041h	; 2da6  ..C....B...B...A
	defb 07fh,006h,046h,080h,0e0h,0f0h,0fch,08ch,080h,001h,043h,080h,0e0h,0e0h,00ch,000h	; 2db6  ..F.......C.....

; ----------------------------------------------------------------------
; DATOS pieza_c_08: 4 sprites
;   0x2dc6..0x2df8  (50 bytes)
DATA_pieza_c_08:
	defb 00ah,046h,001h,003h,007h,00fh,00fh,01fh,006h,04ah,00fh,03eh,07eh,0feh,0fch,0fch	; 2dc6  .F.......J.>~...
	defb 0feh,0feh,0f0h,0e0h,017h,0c3h,001h,0c2h,003h,0c2h,001h,0c2h,003h,006h,04ah,0c0h	; 2dd6  ..............J.
	defb 0e0h,0f8h,0f8h,0e0h,0e0h,0c0h,0c0h,080h,080h,014h,045h,078h,0fch,03ch,01ch,004h	; 2de6  ..........Ex.<..
	defb 017h,000h	; 2df6

; ----------------------------------------------------------------------
; DATOS pieza_c_09: 4 sprites
;   0x2df8..0x2e1b  (35 bytes)
DATA_pieza_c_09:
	defb 00ch,044h,003h,00fh,03fh,03fh,00bh,041h,07fh,081h,043h,0feh,0fch,0fch,01dh,043h	; 2df8  .D..??.A..C....C
	defb 001h,003h,003h,00ch,044h,080h,080h,0c0h,0e0h,01ah,046h,040h,0f0h,078h,078h,038h	; 2e08  ....D.....F@.xx8
	defb 010h,010h,000h	; 2e18

; ----------------------------------------------------------------------
; DATOS pieza_c_10: 4 sprites
;   0x2e1b..0x2e50  (53 bytes)
DATA_pieza_c_10:
	defb 017h,041h,001h,018h,043h,03eh,03ch,030h,005h,045h,003h,007h,00fh,00fh,01fh,0c3h	; 2e1b  .A..C><0.E......
	defb 01ch,0c2h,0feh,081h,0c3h,07fh,082h,043h,0feh,03ch,010h,009h,043h,080h,0c0h,0c0h	; 2e2b  .......C.<..C...
	defb 011h,044h,001h,0c3h,0e0h,0c0h,001h,0c3h,001h,007h,049h,0e0h,0e0h,0f0h,0f0h,070h	; 2e3b  .D........I....p
	defb 0f0h,0e0h,0c0h,0c0h,000h	; 2e4b

; ----------------------------------------------------------------------
; DATOS pieza_c_11: 4 sprites
;   0x2e50..0x2e74  (36 bytes)
DATA_pieza_c_11:
	defb 011h,0c4h,007h,042h,003h,001h,019h,041h,003h,004h,043h,004h,006h,007h,008h,043h	; 2e50  ...B...A..C....C
	defb 0c0h,0c0h,0e0h,0c5h,0f8h,0c6h,0fch,041h,044h,011h,043h,038h,038h,018h,00bh,042h	; 2e60  .......AD.C88..B
	defb 038h,07ch,010h,000h	; 2e70

; ----------------------------------------------------------------------
; DATOS pieza_c_12: 4 sprites
;   0x2e74..0x2ea5  (49 bytes)
DATA_pieza_c_12:
	defb 030h,042h,01ch,018h,004h,0c2h,001h,0c2h,003h,0c6h,007h,0c2h,07eh,0c3h,07fh,082h	; 2e74  0B..........~...
	defb 042h,07fh,032h,00ah,044h,080h,080h,0c0h,080h,010h,049h,080h,0c1h,0e0h,0c0h,080h	; 2e84  B.2.D.....I.....
	defb 001h,001h,003h,003h,006h,049h,060h,0f0h,0f0h,0f0h,070h,0e0h,0e0h,0c0h,080h,001h	; 2e94  .....I`...p.....
	defb 000h	; 2ea4

; ----------------------------------------------------------------------
; DATOS pieza_c_13: 4 sprites
;   0x2ea5..0x2ee2  (61 bytes)
DATA_pieza_c_13:
	defb 011h,048h,006h,00fh,00fh,01fh,01fh,00fh,01fh,070h,0c4h,0e0h,003h,0c6h,001h,00ah	; 2ea5  .H.......p......
	defb 058h,0dfh,0c1h,0c0h,0c0h,080h,080h,0f0h,0e0h,00fh,01fh,01fh,01fh,01eh,07ch,07ch	; 2eb5  X.............||
	defb 0f8h,012h,01eh,03ch,0fch,0f8h,0f0h,0e0h,080h,018h,043h,0edh,0e0h,0c0h,005h,041h	; 2ec5  ...<......C....A
	defb 0feh,082h,046h,0c7h,007h,007h,003h,001h,0c0h,00bh,0c4h,080h,000h	; 2ed5  ..F..........

; ----------------------------------------------------------------------
; DATOS pieza_c_14: 4 sprites
;   0x2ee2..0x2f3c  (90 bytes)
DATA_pieza_c_14:
	defb 00ah,042h,031h,020h,0c3h,060h,003h,04bh,00fh,01fh,03fh,07fh,07fh,07fh,070h,060h	; 2ee2  .B1 .`.K..?...p`
	defb 0e0h,0e0h,060h,006h,047h,001h,001h,003h,003h,002h,002h,003h,001h,044h,01fh,01fh	; 2ef2  ..`.G........D..
	defb 007h,001h,001h,046h,01fh,03fh,0f0h,0e0h,0c0h,080h,002h,04eh,08fh,09fh,01fh,01fh	; 2f02  ...F.?.....N....
	defb 09fh,0f8h,0f8h,078h,028h,0f8h,0f8h,0f0h,0e0h,080h,017h,047h,002h,00eh,00ch,0d6h	; 2f12  ...x(......G....
	defb 006h,007h,007h,004h,042h,0fch,0feh,081h,043h,0efh,007h,003h,004h,044h,080h,0c0h	; 2f22  ....B...C....D..
	defb 0fch,01ch,005h,045h,080h,0c0h,0e0h,0f0h,030h,000h	; 2f32  ...E....0.

; ----------------------------------------------------------------------
; DATOS pieza_c_15: 4 sprites
;   0x2f3c..0x2f79  (61 bytes)
DATA_pieza_c_15:
	defb 00ah,0c4h,001h,002h,046h,003h,00fh,01fh,03fh,07fh,07fh,082h,048h,0feh,0fch,0fch	; 2f3c  ....F...?...H...
	defb 0feh,0feh,0feh,0f0h,040h,018h,04ah,001h,003h,003h,001h,001h,001h,00eh,03fh,0c0h	; 2f4c  ....@.J.......?.
	defb 080h,002h,043h,080h,0c0h,080h,019h,04dh,038h,070h,0f0h,0f8h,07ch,03eh,01fh,07fh	; 2f5c  ..C....M8p..|>..
	defb 0fbh,0f8h,0f0h,0e0h,080h,008h,044h,00eh,0feh,0f0h,0e0h,007h,000h	; 2f6c  ......D......

; ----------------------------------------------------------------------
; DATOS pieza_c_16: 4 sprites
;   0x2f79..0x2fb6  (61 bytes)
DATA_pieza_c_16:
	defb 012h,047h,010h,018h,00ch,00fh,007h,007h,001h,00bh,045h,01ch,01ah,007h,003h,002h	; 2f79  .G........E.....
	defb 007h,082h,046h,06fh,007h,013h,070h,0f8h,0f8h,004h,044h,001h,003h,007h,00fh,003h	; 2f89  ..Fo..p...D.....
	defb 045h,020h,030h,0f8h,0fch,0feh,082h,041h,07fh,082h,042h,07fh,01fh,00bh,0c4h,080h	; 2f99  E 0....A..B.....
	defb 002h,042h,0f8h,0e0h,0c3h,0c0h,008h,043h,080h,0e0h,0efh,010h,000h	; 2fa9  .B.....C.....

; ----------------------------------------------------------------------
; DATOS pieza_c_17: 4 sprites
;   0x2fb6..0x2fec  (54 bytes)
DATA_pieza_c_17:
	defb 003h,044h,003h,00fh,01ch,008h,009h,043h,001h,00fh,07fh,081h,041h,0e0h,00fh,045h	; 2fb6  .D.....C....A..E
	defb 010h,022h,076h,07ch,038h,017h,0cah,07fh,041h,0feh,083h,042h,0fch,0f8h,00ch,041h	; 2fc6  ."v|8...A..B...A
	defb 080h,003h,0c4h,080h,00ah,04ah,003h,007h,080h,0c0h,0c0h,0e0h,0e0h,070h,070h,030h	; 2fd6  .....J.......pp0
	defb 005h,043h,080h,0c0h,0e0h,000h	; 2fe6

; ----------------------------------------------------------------------
; DATOS pieza_c_18: 4 sprites
;   0x2fec..0x3012  (38 bytes)
DATA_pieza_c_18:
	defb 002h,0c5h,001h,002h,0c5h,001h,002h,041h,01eh,08ch,041h,08fh,002h,043h,07fh,07fh	; 2fec  .......A..A..C..
	defb 038h,00dh,041h,0e1h,00ch,041h,070h,082h,001h,0c2h,080h,006h,0c5h,080h,012h,041h	; 2ffc  8.A..Ap........A
	defb 080h,00dh,0c2h,080h,010h,000h	; 300c

; ----------------------------------------------------------------------
; DATOS pieza_a_00: 4 sprites
;   0x3012..0x3016  (4 bytes)
DATA_pieza_a_00:
	defb 03fh,03fh,002h,000h	; 3012

; ----------------------------------------------------------------------
; DATOS pieza_a_01: 4 sprites
;   0x3016..0x302c  (22 bytes)
DATA_pieza_a_01:
	defb 01fh,041h,020h,019h,047h,00eh,00ch,02eh,03eh,03eh,038h,0d8h,017h,046h,07ch,0feh	; 3016  .A .G...>>8..F|.
	defb 0f0h,0f2h,0d0h,040h,023h,000h	; 3026

; ----------------------------------------------------------------------
; DATOS pieza_a_02: 4 sprites
;   0x302c..0x3044  (24 bytes)
DATA_pieza_a_02:
	defb 01eh,042h,010h,008h,018h,048h,00eh,00ch,02eh,03eh,03eh,038h,068h,0f0h,016h,046h	; 302c  .B...H...>>8h..F
	defb 07ch,0feh,0f0h,0f2h,0d0h,040h,024h,000h	; 303c  |....@$.

; ----------------------------------------------------------------------
; DATOS pieza_a_03: 4 sprites
;   0x3044..0x305b  (23 bytes)
DATA_pieza_a_03:
	defb 01fh,041h,080h,018h,048h,00eh,00ch,02eh,03eh,03eh,038h,078h,078h,016h,046h,07ch	; 3044  .A..H...>>8xx.F|
	defb 0feh,0f0h,0f2h,0d0h,040h,024h,000h	; 3054

; ----------------------------------------------------------------------
; DATOS pieza_a_05: 4 sprites
;   0x305b..0x306e  (19 bytes)
DATA_pieza_a_05:
	defb 03fh,018h,046h,0c0h,0c3h,0c3h,0e7h,0eeh,00ch,011h,0c2h,001h,00ch,044h,0c2h,0c6h	; 305b  ?.F..........D..
	defb 0c6h,086h,000h	; 306b

; ----------------------------------------------------------------------
; DATOS pieza_a_06: 4 sprites
;   0x306e..0x308f  (33 bytes)
DATA_pieza_a_06:
	defb 009h,043h,006h,007h,007h,00fh,045h,080h,0c0h,0e0h,077h,07fh,029h,045h,01ch,034h	; 306e  .C....E...w.)E.4
	defb 03ch,07ch,07ch,082h,00fh,041h,080h,007h,046h,078h,0fch,0e0h,0c8h,0c0h,080h,013h	; 307e  <||..A..Fx......
	defb 000h	; 308e

; ----------------------------------------------------------------------
; DATOS pieza_a_07: 4 sprites
;   0x308f..0x30ad  (30 bytes)
DATA_pieza_a_07:
	defb 01eh,042h,003h,00fh,01ah,045h,003h,00fh,00fh,00fh,00ch,00bh,046h,003h,01fh,0feh	; 308f  .B...E......F...
	defb 0f8h,0e0h,0c0h,009h,043h,070h,0f0h,0c0h,00eh,042h,080h,0c0h,014h,000h	; 309f  ....Cp...B....

; ----------------------------------------------------------------------
; DATOS pieza_a_08: 4 sprites
;   0x30ad..0x30d3  (38 bytes)
DATA_pieza_a_08:
	defb 00eh,0c2h,001h,00ah,041h,003h,001h,044h,040h,080h,081h,087h,01bh,045h,01eh,03fh	; 30ad  ....A..D@....E.?
	defb 07fh,07eh,038h,008h,048h,001h,0c7h,00fh,03eh,07ch,0f0h,0e0h,0c0h,005h,045h,018h	; 30bd  .~8.H...>|....E.
	defb 030h,040h,0c0h,080h,026h,000h	; 30cd

; ----------------------------------------------------------------------
; DATOS pieza_a_09: 4 sprites
;   0x30d3..0x30ea  (23 bytes)
DATA_pieza_a_09:
	defb 01eh,041h,003h,081h,01bh,042h,01eh,07fh,081h,041h,0fch,00ah,045h,002h,007h,07fh	; 30d3  .A...B...A..E...
	defb 0f8h,0e0h,00ch,0c2h,0c0h,024h,000h	; 30e3

; ----------------------------------------------------------------------
; DATOS pieza_a_10: 4 sprites
;   0x30ea..0x3115  (43 bytes)
DATA_pieza_a_10:
	defb 017h,045h,00ch,03ch,01fh,01fh,00ch,002h,042h,001h,01fh,015h,044h,01eh,03fh,033h	; 30ea  .E.<....B...D.?3
	defb 003h,002h,044h,003h,00fh,00fh,00eh,00ah,0c3h,040h,044h,060h,07eh,0feh,0feh,016h	; 30fa  ..D......@D`~...
	defb 048h,070h,070h,0b8h,0b8h,0bch,0bch,09ch,080h,012h,000h	; 310a  Hpp........

; ----------------------------------------------------------------------
; DATOS pieza_a_11: 4 sprites
;   0x3115..0x3133  (30 bytes)
DATA_pieza_a_11:
	defb 03bh,045h,007h,00fh,00fh,00fh,007h,00ah,046h,001h,007h,00fh,01fh,03eh,0fch,004h	; 3115  ;E......F....>..
	defb 048h,004h,01eh,00ch,01eh,078h,0f0h,0e0h,0c0h,00fh,0c4h,0c0h,011h,000h	; 3125  H....x........

; ----------------------------------------------------------------------
; DATOS pieza_a_12: 4 sprites
;   0x3133..0x3163  (48 bytes)
DATA_pieza_a_12:
	defb 015h,045h,00ch,03dh,01fh,01fh,00ch,002h,044h,001h,00fh,00eh,01ch,013h,044h,01eh	; 3133  .E.=....D.....D.
	defb 03fh,033h,002h,002h,044h,003h,00fh,00fh,00eh,00ah,049h,040h,040h,060h,0e0h,0f2h	; 3143  ?3..D.....I@@`..
	defb 0feh,0feh,0feh,07eh,014h,048h,070h,070h,0b0h,0b8h,0bch,09ch,01eh,00ch,014h,000h	; 3153  ...~.Hpp........

; ----------------------------------------------------------------------
; DATOS pieza_a_13: 4 sprites
;   0x3163..0x3184  (33 bytes)
DATA_pieza_a_13:
	defb 00fh,041h,001h,00dh,041h,003h,082h,029h,045h,00eh,01ch,00eh,03eh,0feh,082h,00ah	; 3163  .A..A..)E...>...
	defb 046h,010h,038h,018h,01ch,0fch,0fch,007h,046h,078h,0feh,0f0h,0e2h,0f0h,0c0h,013h	; 3173  F.8.....Fx......
	defb 000h	; 3183

; ----------------------------------------------------------------------
; DATOS pieza_a_14: 4 sprites
;   0x3184..0x319e  (26 bytes)
DATA_pieza_a_14:
	defb 01eh,042h,003h,00fh,018h,0c4h,001h,00dh,047h,00ch,018h,05eh,07eh,07eh,0fch,0fch	; 3184  .B......G..^~~..
	defb 017h,046h,0f8h,0fch,0f0h,0e4h,0a0h,080h,013h,000h	; 3194  .F........

; ----------------------------------------------------------------------
; DATOS pieza_a_15: 4 sprites
;   0x319e..0x31b2  (20 bytes)
DATA_pieza_a_15:
	defb 03ah,0c4h,001h,00dh,045h,00ch,018h,05eh,07eh,07eh,019h,046h,0f8h,0fch,0f0h,0e4h	; 319e  :...E..^~~.F....
	defb 0a0h,080h,011h,000h	; 31ae

; ----------------------------------------------------------------------
; DATOS pieza_a_17: 4 sprites
;   0x31b2..0x31c3  (17 bytes)
DATA_pieza_a_17:
	defb 03fh,00dh,044h,001h,003h,001h,003h,01ah,046h,00eh,03fh,03eh,03ch,03eh,01ch,010h	; 31b2  ?.D.....F.?><>..
	defb 000h	; 31c2

; ----------------------------------------------------------------------
; DATOS pieza_a_18: 4 sprites
;   0x31c3..0x31eb  (40 bytes)
DATA_pieza_a_18:
	defb 00ch,044h,003h,007h,01fh,07fh,008h,044h,00eh,00eh,03eh,03fh,084h,017h,045h,03eh	; 31c3  .D.....D..>?..E>
	defb 070h,070h,040h,040h,00ch,042h,003h,007h,081h,045h,0feh,0f8h,0e0h,0c0h,080h,006h	; 31d3  pp@@.B...E......
	defb 045h,00ch,01eh,0fch,0e0h,080h,025h,000h	; 31e3  E.....%.

; ----------------------------------------------------------------------
; DATOS pieza_d_00: 4 sprites
;   0x31eb..0x3218  (45 bytes)
DATA_pieza_d_00:
	defb 011h,045h,006h,00ch,00eh,01ch,018h,008h,042h,005h,007h,012h,042h,003h,001h,003h	; 31eb  .E......B...B...
	defb 0c4h,001h,0c3h,003h,041h,002h,00fh,0c2h,0c0h,010h,042h,0feh,07fh,082h,041h,07fh	; 31fb  ....A.....B...A.
	defb 081h,046h,0f0h,0e0h,0c0h,0c0h,080h,080h,006h,0c3h,080h,00bh,000h	; 320b  .F...........

; ----------------------------------------------------------------------
; DATOS pieza_d_01: 4 sprites
;   0x3218..0x3241  (41 bytes)
DATA_pieza_d_01:
	defb 01ch,044h,040h,070h,038h,038h,010h,0c2h,001h,004h,047h,003h,007h,00fh,00fh,01ch	; 3218  .D@p88....G.....
	defb 038h,030h,00ah,044h,010h,030h,038h,018h,015h,083h,041h,0f3h,082h,043h,0f8h,0e0h	; 3228  80.D.08...A..C..
	defb 0c0h,008h,044h,080h,0c0h,0c0h,080h,00bh,000h	; 3238  ..D......

; ----------------------------------------------------------------------
; DATOS pieza_d_02: 4 sprites
;   0x3241..0x327c  (59 bytes)
DATA_pieza_d_02:
	defb 00bh,045h,004h,007h,003h,003h,001h,00eh,0c2h,080h,009h,043h,001h,003h,003h,004h	; 3241  .E.........C....
	defb 04bh,001h,003h,003h,007h,01fh,03fh,07eh,078h,0e0h,0c0h,080h,005h,041h,018h,008h	; 3251  K.....?~x....A..
	defb 044h,020h,038h,01ch,00ch,013h,04ah,0e7h,0f1h,0e0h,0c1h,083h,007h,007h,00eh,01ch	; 3261  D 8...J.........
	defb 018h,006h,046h,0f0h,0f0h,070h,0e0h,0c0h,080h,00ah,000h	; 3271  ..F..p.....

; ----------------------------------------------------------------------
; DATOS pieza_d_03: 4 sprites
;   0x327c..0x32b1  (53 bytes)
DATA_pieza_d_03:
	defb 005h,042h,006h,004h,0c4h,006h,01bh,042h,003h,001h,008h,0c4h,001h,042h,01fh,07fh	; 327c  .B.....B.....B..
	defb 081h,041h,0fch,008h,041h,00ch,00ah,042h,002h,003h,00eh,0c2h,0e0h,003h,047h,0f3h	; 328c  .A..A..B......G.
	defb 0f1h,0e0h,0e0h,0c1h,0c1h,081h,0c5h,001h,004h,043h,0f0h,0f0h,070h,0c3h,0e0h,0c2h	; 329c  .........C..p...
	defb 0c0h,0c3h,080h,005h,000h	; 32ac

; ----------------------------------------------------------------------
; DATOS pieza_d_04: 4 sprites
;   0x32b1..0x32e4  (51 bytes)
DATA_pieza_d_04:
	defb 001h,045h,001h,002h,007h,00eh,004h,00bh,041h,080h,010h,041h,001h,00dh,047h,001h	; 32b1  .E......A..A..G.
	defb 001h,0f1h,0fdh,07fh,01fh,007h,009h,041h,018h,01bh,043h,01ch,07ch,060h,001h,041h	; 32c1  .......A..C.|`.A
	defb 0e7h,081h,045h,0e7h,0e3h,0c0h,0c0h,080h,009h,043h,080h,0c0h,0c0h,0c6h,0e0h,0c4h	; 32d1  ..E......C......
	defb 060h,003h,000h	; 32e1

; ----------------------------------------------------------------------
; DATOS pieza_d_05: 4 sprites
;   0x32e4..0x3317  (51 bytes)
DATA_pieza_d_05:
	defb 045h,001h,003h,007h,006h,004h,00bh,041h,080h,001h,041h,080h,01dh,048h,001h,0c1h	; 32e4  E......A..A..H..
	defb 061h,079h,03fh,01fh,00fh,007h,008h,041h,030h,00eh,041h,003h,00dh,044h,0e0h,0e0h	; 32f4  ay?....A0.A..D..
	defb 080h,0ceh,081h,048h,0efh,0e7h,0c3h,0c3h,087h,087h,007h,007h,0c5h,003h,004h,0c4h	; 3304  ...H............
	defb 080h,009h,000h	; 3314

; ----------------------------------------------------------------------
; DATOS pieza_d_06: 4 sprites
;   0x3317..0x333d  (38 bytes)
DATA_pieza_d_06:
	defb 010h,044h,030h,060h,0e0h,0c0h,01ch,048h,001h,019h,01ch,00eh,007h,003h,003h,001h	; 3317  .D0`...H........
	defb 016h,042h,02eh,03eh,010h,043h,0fch,0fch,0feh,0c3h,0eeh,044h,0feh,0dch,01ch,01ch	; 3327  .B.>.C.....D....
	defb 0c4h,018h,041h,010h,011h,000h	; 3337

; ----------------------------------------------------------------------
; DATOS pieza_d_08: 4 sprites
;   0x333d..0x336b  (46 bytes)
DATA_pieza_d_08:
	defb 010h,0c2h,001h,0c5h,003h,0c3h,00fh,042h,007h,001h,01bh,046h,010h,030h,030h,038h	; 333d  .......B...F.008
	defb 03eh,00eh,003h,0c7h,07fh,044h,03fh,01ch,010h,010h,005h,0c2h,0c0h,0c3h,080h,00bh	; 334d  >....D?.........
	defb 0c7h,080h,049h,0c0h,0e2h,0eeh,0eeh,0fch,07ch,07ch,038h,018h,010h,000h	; 335d  ..I.....||8...

; ----------------------------------------------------------------------
; DATOS pieza_d_10: 4 sprites
;   0x336b..0x3396  (43 bytes)
DATA_pieza_d_10:
	defb 001h,045h,018h,020h,030h,070h,060h,007h,043h,020h,02eh,03eh,010h,04fh,003h,001h	; 336b  .E. 0p`.C .>.O..
	defb 01fh,00fh,001h,001h,003h,007h,007h,00fh,00eh,01ch,018h,018h,010h,001h,049h,0f8h	; 337b  ..............I.
	defb 0fch,0feh,0feh,0feh,0fch,0e0h,0c0h,080h,03fh,008h,000h	; 338b  ........?..

; ----------------------------------------------------------------------
; DATOS pieza_d_11: 4 sprites
;   0x3396..0x33b7  (33 bytes)
DATA_pieza_d_11:
	defb 01ch,046h,030h,070h,060h,060h,001h,001h,00eh,04dh,0f0h,0f0h,0e0h,0e0h,060h,0f0h	; 3396  .F0p``...M....`.
	defb 0f0h,0f0h,070h,060h,060h,060h,040h,003h,043h,020h,0e0h,0c0h,01dh,041h,0c0h,01fh	; 33a6  ..p```@.C ...A..
	defb 000h	; 33b6

; ----------------------------------------------------------------------
; DATOS pieza_d_12: 4 sprites
;   0x33b7..0x3409  (82 bytes)
DATA_pieza_d_12:
	defb 00ah,046h,003h,007h,01fh,01fh,00fh,003h,008h,042h,003h,01fh,081h,0c3h,0feh,081h	; 33b7  .F.......B......
	defb 042h,0feh,003h,001h,04ah,001h,003h,007h,00fh,00fh,01fh,01fh,01fh,01ch,018h,004h	; 33c7  B...J...........
	defb 0c3h,0e0h,0c3h,0c0h,0c4h,080h,001h,0c3h,001h,002h,041h,078h,0c4h,070h,04ah,073h	; 33d7  ..........Ax.pJs
	defb 07fh,07eh,0f8h,0feh,0f8h,0f8h,0f0h,0e0h,080h,001h,046h,00ch,00ch,01ch,018h,038h	; 33e7  .~........F....8
	defb 010h,011h,045h,001h,007h,001h,007h,007h,008h,041h,0c0h,0c5h,0e0h,042h,0c0h,080h	; 33f7  ..E......A...B..
	defb 004h,000h	; 3407

; ----------------------------------------------------------------------
; DATOS pieza_d_13: 4 sprites
;   0x3409..0x3451  (72 bytes)
DATA_pieza_d_13:
	defb 00ah,046h,00fh,01fh,07fh,07fh,03fh,00fh,009h,041h,007h,081h,0c3h,0feh,081h,04dh	; 3409  .F....?..A.....M
	defb 0feh,003h,007h,00fh,01fh,01fh,03eh,03eh,07eh,07ch,07ch,070h,060h,004h,043h,0c0h	; 3419  ......>>~||p`.C.
	defb 080h,080h,004h,0c2h,001h,002h,0c3h,001h,004h,047h,001h,003h,003h,061h,0e1h,0c3h	; 3429  .........G...a..
	defb 0f7h,081h,045h,0feh,0fch,0f8h,0e0h,080h,001h,0c3h,0e0h,0c3h,0c0h,0c2h,080h,00ch	; 3439  ..E.............
	defb 045h,03ch,01eh,01eh,03ch,008h,017h,000h	; 3449  E<..<...

; ----------------------------------------------------------------------
; DATOS pieza_d_14: 4 sprites
;   0x3451..0x3461  (16 bytes)
DATA_pieza_d_14:
	defb 013h,0c2h,001h,01bh,0c3h,001h,00fh,043h,070h,0f0h,080h,01bh,0c3h,080h,01dh,000h	; 3451  .......Cp.......

; ----------------------------------------------------------------------
; DATOS pieza_d_15: 4 sprites
;   0x3461..0x3498  (55 bytes)
DATA_pieza_d_15:
	defb 0c5h,01fh,041h,00fh,00ah,044h,0f0h,0f0h,0e0h,0c0h,012h,043h,01ch,01bh,003h,007h	; 3461  ..A..D.....C....
	defb 049h,00fh,00fh,01fh,03fh,0feh,0f0h,060h,0c0h,080h,00eh,043h,001h,003h,001h,00bh	; 3471  I...?..`...C....
	defb 044h,01ch,018h,0f0h,0a0h,007h,043h,0f0h,0f8h,0fch,081h,044h,07fh,039h,00ch,006h	; 3481  D.....C....D.9..
	defb 00ch,043h,080h,0e0h,060h,009h,000h	; 3491

; ----------------------------------------------------------------------
; DATOS pieza_d_16: 4 sprites
;   0x3498..0x34d5  (61 bytes)
DATA_pieza_d_16:
	defb 0c5h,07fh,041h,03eh,004h,042h,002h,003h,004h,043h,0fch,0c6h,080h,006h,044h,0c0h	; 3498  ..A>.B...C....D.
	defb 0c0h,08bh,00fh,008h,041h,001h,0c4h,003h,041h,001h,005h,043h,003h,039h,07fh,083h	; 34a8  ....A...A..C.9..
	defb 046h,08fh,00eh,00eh,00ch,00ch,004h,00fh,0c2h,080h,013h,049h,0f0h,0f0h,0f8h,0fch	; 34b8  F..........I....
	defb 0fch,08eh,006h,003h,001h,00fh,044h,080h,0c0h,070h,050h,004h,000h	; 34c8  ......D..pP..

; ----------------------------------------------------------------------
; DATOS pieza_d_17: 4 sprites
;   0x34d5..0x34f0  (27 bytes)
DATA_pieza_d_17:
	defb 015h,043h,038h,0f8h,0e0h,018h,0c2h,01ch,0c3h,018h,00eh,045h,008h,00eh,007h,003h	; 34d5  .C8........E....
	defb 003h,018h,0c2h,003h,0c2h,006h,00ch,041h,080h,00fh,000h	; 34e5  .......A...

; ----------------------------------------------------------------------
; DATOS pieza_d_18: 4 sprites
;   0x34f0..0x3518  (40 bytes)
DATA_pieza_d_18:
	defb 01dh,043h,0a0h,078h,038h,015h,049h,003h,007h,00fh,00fh,01eh,038h,030h,060h,040h	; 34f0  .C.x8.I.....80`@
	defb 00fh,043h,005h,007h,003h,00eh,0c2h,0c0h,0c3h,07ch,0c2h,07eh,043h,0feh,0eeh,0ceh	; 3500  .C.......|.~C...
	defb 0c2h,00eh,0c3h,006h,041h,002h,012h,000h	; 3510  ....A...

; ----------------------------------------------------------------------
; DATOS pieza_d_19: 4 sprites
;   0x3518..0x352e  (22 bytes)
DATA_pieza_d_19:
	defb 015h,043h,00eh,03eh,038h,018h,041h,007h,0c4h,006h,00ch,045h,008h,00fh,007h,003h	; 3518  .C.>8.A....E....
	defb 003h,01ah,0c2h,006h,01eh,000h	; 3528

; ----------------------------------------------------------------------
; DATOS pieza_d_20: 4 sprites
;   0x352e..0x3554  (38 bytes)
DATA_pieza_d_20:
	defb 008h,045h,080h,0e0h,0e0h,060h,060h,014h,048h,003h,007h,00fh,00fh,01ch,038h,030h	; 352e  .E...``.H.....80
	defb 060h,007h,044h,0f0h,0e0h,0c0h,080h,01eh,043h,038h,0f8h,0c0h,00bh,041h,001h,00fh	; 353e  `.D.....C8...A..
	defb 043h,080h,0c0h,0c0h,00dh,000h	; 354e

; ----------------------------------------------------------------------
; DATOS pieza_d_21: 4 sprites
;   0x3554..0x355a  (6 bytes)
DATA_pieza_d_21:
	defb 03fh,011h,041h,018h,02fh,000h	; 3554

; ----------------------------------------------------------------------
; DATOS pieza_d_22: 4 sprites
;   0x355a..0x3576  (28 bytes)
DATA_pieza_d_22:
	defb 030h,044h,01fh,00fh,007h,003h,018h,043h,010h,01fh,00fh,011h,04dh,080h,080h,0c0h	; 355a  0D.....C....M...
	defb 0c0h,0e0h,0e0h,0e0h,0f0h,0f0h,070h,038h,018h,00ch,013h,000h	; 356a  ......p8....

; ----------------------------------------------------------------------
; DATOS pieza_d_23: 4 sprites
;   0x3576..0x359e  (40 bytes)
DATA_pieza_d_23:
	defb 01ch,042h,0e8h,0f8h,012h,042h,00fh,01fh,0c6h,01ch,0c4h,018h,041h,010h,01eh,043h	; 3576  .B...B......A..C
	defb 018h,0f0h,0e0h,002h,048h,0cfh,00fh,00fh,00eh,007h,007h,003h,001h,00dh,047h,080h	; 3586  ....H.........G.
	defb 0c0h,0c0h,0e0h,060h,030h,020h,004h,000h	; 3596  ...`0 ..

; ----------------------------------------------------------------------
; DATOS pieza_d_24: 4 sprites
;   0x359e..0x35cc  (46 bytes)
DATA_pieza_d_24:
	defb 004h,044h,003h,00fh,00eh,008h,02ah,042h,007h,01fh,081h,041h,0fch,00ah,041h,018h	; 359e  .D....*B...A..A.
	defb 009h,0c2h,00fh,00eh,0c2h,080h,004h,04ah,0e7h,0f3h,0e0h,0c0h,080h,001h,001h,003h	; 35ae  .......J........
	defb 007h,006h,006h,048h,0f0h,0f8h,078h,078h,0f0h,0e0h,0c0h,080h,008h,000h	; 35be  ...H..xx......

; ----------------------------------------------------------------------
; DATOS pieza_d_25: 4 sprites
;   0x35cc..0x35e2  (22 bytes)
DATA_pieza_d_25:
	defb 01bh,045h,006h,007h,01fh,03eh,00eh,010h,082h,041h,07fh,0c6h,03fh,0c2h,01eh,0c2h	; 35cc  .E...>...A..?...
	defb 018h,023h,0c6h,080h,01ah,000h	; 35dc

; ----------------------------------------------------------------------
; DATOS pieza_c_20: 2 sprites
;   0x35e2..0x35f1  (15 bytes)
DATA_pieza_c_20:
	defb 01ch,0c4h,001h,042h,090h,09ch,0c8h,0fch,0c4h,0f8h,042h,0fch,0f0h,010h,000h	; 35e2  ...B......B....

; ----------------------------------------------------------------------
; DATOS pieza_c_22: 2 sprites
;   0x35f1..0x3604  (19 bytes)
DATA_pieza_c_22:
	defb 01bh,0c5h,001h,0c2h,08ch,0c8h,0fch,043h,0f8h,0fch,0feh,082h,041h,0feh,00dh,041h	; 35f1  .......C....A..A
	defb 080h,002h,000h	; 3601

; ----------------------------------------------------------------------
; DATOS pieza_c_24: 2 sprites
;   0x3604..0x3613  (15 bytes)
DATA_pieza_c_24:
	defb 01ch,0c4h,001h,0c2h,084h,0c8h,0fch,0c3h,0f8h,043h,0fch,0feh,0fch,010h,000h	; 3604  .........C.....

; ----------------------------------------------------------------------
; DATOS pieza_b_09: 2 sprites
;   0x3613..0x3624  (17 bytes)
DATA_pieza_b_09:
	defb 010h,044h,03fh,00fh,001h,001h,00ch,082h,041h,07fh,00ch,043h,00ch,080h,080h,00eh	; 3613  .D?.....A..C....
	defb 000h	; 3623

; ----------------------------------------------------------------------
; DATOS pieza_b_08: 2 sprites
;   0x3624..0x3635  (17 bytes)
DATA_pieza_b_08:
	defb 020h,045h,07eh,07fh,03fh,007h,001h,00ah,046h,00ch,0c0h,0e0h,0f0h,0f0h,0e0h,00bh	; 3624   E~.?...F.......
	defb 000h	; 3634

; ----------------------------------------------------------------------
; DATOS pieza_b_13: 2 sprites
;   0x3635..0x3649  (20 bytes)
DATA_pieza_b_13:
	defb 020h,045h,07eh,07fh,03fh,007h,001h,00ah,046h,001h,0c0h,0e0h,0f0h,0f0h,0e0h,009h	; 3635   E~.?...F.......
	defb 042h,0c0h,0e0h,000h	; 3645

; ----------------------------------------------------------------------
; DATOS pieza_b_14: 2 sprites
;   0x3649..0x365a  (17 bytes)
DATA_pieza_b_14:
	defb 020h,045h,07eh,07fh,03fh,007h,001h,00ah,046h,002h,0c0h,0e0h,0f0h,0f0h,0e0h,00bh	; 3649   E~.?...F.......
	defb 000h	; 3659

; ----------------------------------------------------------------------
; DATOS pieza_a_04: 4 sprites
;   0x365a..0x367c  (34 bytes)
DATA_pieza_a_04:
	defb 018h,046h,038h,03ch,00eh,006h,002h,001h,01bh,0c4h,001h,00ch,047h,00ch,018h,00eh	; 365a  .F8<........G...
	defb 03eh,03eh,0f8h,0fdh,00fh,041h,080h,007h,047h,078h,0fch,0f0h,0e4h,0f0h,0c0h,0c0h	; 366a  >>...A..Gx......
	defb 012h,000h	; 367a

; ----------------------------------------------------------------------
; DATOS pieza_a_16: 4 sprites
;   0x367c..0x36a2  (38 bytes)
DATA_pieza_a_16:
	defb 01fh,041h,083h,00eh,041h,001h,00dh,044h,078h,0fch,0fch,07ch,00ch,044h,001h,003h	; 367c  .A..A..Dx..|.D..
	defb 03fh,0feh,007h,043h,002h,001h,001h,001h,044h,060h,0e0h,0c0h,080h,019h,045h,00eh	; 368c  ?..C....D`....E.
	defb 01eh,01fh,01fh,00eh,003h,000h	; 369c

; ----------------------------------------------------------------------
; DATOS pieza_b_12: 2 sprites
;   0x36a2..0x36c3  (33 bytes)
DATA_pieza_b_12:
	defb 010h,04bh,001h,001h,003h,007h,007h,00eh,00fh,007h,003h,001h,001h,005h,044h,0e8h	; 36a2  .K............D.
	defb 0e0h,0e0h,0c0h,003h,041h,003h,001h,044h,080h,080h,0e0h,060h,002h,041h,00ch,010h	; 36b2  ....A..D...`.A..
	defb 000h	; 36c2

; ----------------------------------------------------------------------
; DATOS pieza_b_06: 2 sprites
;   0x36c3..0x36e7  (36 bytes)
DATA_pieza_b_06:
	defb 010h,04bh,001h,001h,003h,007h,007h,00eh,00fh,007h,003h,001h,001h,005h,044h,0e8h	; 36c3  .K............D.
	defb 0e0h,0e0h,0c0h,003h,041h,003h,001h,044h,080h,080h,0e0h,060h,002h,041h,001h,00eh	; 36d3  ....A..D...`.A..
	defb 042h,0c0h,0e0h,000h	; 36e3

; ----------------------------------------------------------------------
; DATOS pieza_b_07: 2 sprites
;   0x36e7..0x3708  (33 bytes)
DATA_pieza_b_07:
	defb 010h,04bh,001h,001h,003h,007h,007h,00eh,00fh,007h,003h,001h,001h,005h,044h,0e8h	; 36e7  .K............D.
	defb 0e0h,0e0h,0c0h,003h,041h,003h,001h,044h,080h,080h,0e0h,060h,002h,041h,002h,010h	; 36f7  ....A..D...`.A..
	defb 000h	; 3707

; ----------------------------------------------------------------------
; DATOS pieza_c_02: 4 sprites
;   0x3708..0x373c  (52 bytes)
DATA_pieza_c_02:
	defb 010h,0c3h,003h,042h,007h,001h,00dh,044h,003h,007h,03fh,070h,00ah,044h,03ch,0fch	; 3708  ...B...D..?p.D<.
	defb 0fch,0c0h,00ch,044h,0e0h,0f0h,0f8h,0feh,081h,045h,07fh,03fh,01fh,01eh,008h,00bh	; 3718  ...D.....E.?....
	defb 0c3h,080h,010h,045h,001h,007h,007h,003h,001h,00bh,048h,080h,0c0h,0c0h,0e0h,0f0h	; 3728  ...E......H.....
	defb 0f8h,078h,038h,000h	; 3738

; ----------------------------------------------------------------------
; DATOS pieza_c_19: 4 sprites
;   0x373c..0x375a  (30 bytes)
DATA_pieza_c_19:
	defb 011h,046h,001h,003h,023h,027h,03fh,03fh,0c5h,01fh,041h,010h,013h,045h,03eh,03eh	; 373c  .F..#'??..A..E>>
	defb 03ch,01ch,018h,007h,044h,00fh,01fh,01fh,01eh,007h,0c5h,080h,034h,000h	; 374c  <...D.......4.

; ----------------------------------------------------------------------
; DATOS pieza_a_19: 4 sprites
;   0x375a..0x3773  (25 bytes)
DATA_pieza_a_19:
	defb 006h,046h,038h,03ch,00eh,007h,003h,003h,00eh,046h,080h,0c0h,0e0h,0f0h,07ch,07eh	; 375a  .F8<.....F....|~
	defb 01ah,044h,078h,03ch,01ch,00ch,03fh,003h,000h	; 376a  .Dx<..?..

; ----------------------------------------------------------------------
; DATOS pieza_a_20: 4 sprites
;   0x3773..0x3784  (17 bytes)
DATA_pieza_a_20:
	defb 01ch,044h,030h,03ch,03fh,01fh,01ah,044h,01eh,03fh,00fh,003h,011h,041h,0c0h,030h	; 3773  .D0<?..D.?...A.0
	defb 000h	; 3783

; ----------------------------------------------------------------------
; DATOS pieza_d_09: 4 sprites
;   0x3784..0x3793  (15 bytes)
DATA_pieza_d_09:
	defb 03fh,015h,045h,002h,00eh,00eh,00ch,00ch,017h,0c2h,01ch,0c3h,00ch,00bh,000h	; 3784  ?.E............

; ----------------------------------------------------------------------
; DATOS pieza_d_26: 4 sprites
;   0x3793..0x37ac  (25 bytes)
DATA_pieza_d_26:
	defb 019h,0c4h,001h,013h,046h,01eh,01eh,00fh,00fh,007h,003h,0c3h,001h,00fh,045h,040h	; 3793  ....F.........E@
	defb 0c0h,0c0h,080h,080h,016h,0c6h,080h,017h,000h	; 37a3  .........

; ----------------------------------------------------------------------
; DATOS pieza_c_21: 2 sprites
;   0x37ac..0x37c3  (23 bytes)
DATA_pieza_c_21:
	defb 01bh,041h,001h,001h,0c3h,001h,044h,010h,01ch,01ch,03ch,0c5h,0fch,047h,0f0h,0c0h	; 37ac  .A....D...<..G..
	defb 018h,078h,0f8h,0fch,0f0h,010h,000h	; 37bc

; ----------------------------------------------------------------------
; DATOS pieza_c_23: 2 sprites
;   0x37c3..0x37dd  (26 bytes)
DATA_pieza_c_23:
	defb 01bh,041h,001h,001h,0c3h,001h,044h,010h,01ch,01ch,03ch,0c5h,0fch,044h,0f0h,0c0h	; 37c3  .A....D...<..D..
	defb 01ch,07eh,082h,041h,0feh,00dh,041h,080h,002h,000h	; 37d3  .~.A..A...

; ----------------------------------------------------------------------
; DATOS pieza_c_25: 2 sprites
;   0x37dd..0x37f4  (23 bytes)
DATA_pieza_c_25:
	defb 01bh,041h,001h,001h,0c3h,001h,044h,010h,01ch,01ch,03ch,0c5h,0fch,047h,0f0h,0c0h	; 37dd  .A....D...<..G..
	defb 018h,078h,0fch,0feh,0feh,010h,000h	; 37ed

; ----------------------------------------------------------------------
; DATOS posturas: Las 27 posturas: donde esta la lista de dibujos de cada una
;   0x37f4..0x382a  (54 bytes)
DATA_posturas:
	defw 0382ah,03830h,03877h,0387dh,03883h,03889h,0388fh,03895h,0389bh	; 37f4
	defw 03969h,03975h,038a1h,038b1h,038b7h,038c2h,038c8h,038ceh,038d9h	; 3806
	defw 038dfh,038e5h,03909h,0390fh,03915h,03939h,0395dh,03963h,0396fh	; 3818

; ----------------------------------------------------------------------
; DATOS postura_00: Postura 0, quieto antes del salto de altura: cuadros y
;   cuatro piezas por dibujo, y se queda asi
;   0x382a..0x3830  (6 bytes)
DATA_postura_00:
	defb 001h,002h,001h,0d6h,003h	; 382a
	defb 0feh	; 382f

; ----------------------------------------------------------------------
; DATOS postura_01: Postura 1, corre: cuadros y cuatro piezas por dibujo, y
;   vuelve a empezar
;   0x3830..0x3877  (71 bytes)
DATA_postura_01:
	defb 002h,001h,000h,0d4h,000h	; 3830
	defb 002h,001h,000h,0d4h,001h	; 3835
	defb 002h,002h,001h,0d6h,002h	; 383a
	defb 002h,002h,001h,0d6h,003h	; 383f
	defb 002h,003h,002h,0d8h,004h	; 3844
	defb 002h,003h,002h,0d8h,005h	; 3849
	defb 002h,001h,003h,0d4h,0c6h	; 384e
	defb 002h,001h,003h,0d4h,000h	; 3853
	defb 002h,001h,003h,0d4h,001h	; 3858
	defb 002h,002h,004h,0d6h,002h	; 385d
	defb 002h,002h,004h,0d6h,003h	; 3862
	defb 002h,003h,005h,0d8h,004h	; 3867
	defb 002h,003h,005h,0d8h,005h	; 386c
	defb 002h,001h,000h,0d4h,0c6h	; 3871
	defb 0ffh	; 3876

; ----------------------------------------------------------------------
; DATOS postura_02: Postura 2, pasa la raya: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x3877..0x387d  (6 bytes)
DATA_postura_02:
	defb 001h,003h,002h,0d8h,004h	; 3877
	defb 0feh	; 387c

; ----------------------------------------------------------------------
; DATOS postura_03: Postura 3, salto de longitud, en el aire: cuadros y cuatro
;   piezas por dibujo, y se queda asi
;   0x387d..0x3883  (6 bytes)
DATA_postura_03:
	defb 001h,049h,03fh,007h,00eh	; 387d
	defb 0feh	; 3882

; ----------------------------------------------------------------------
; DATOS postura_04: Postura 4, salto de longitud, a punto de caer: cuadros y
;   cuatro piezas por dibujo, y se queda asi
;   0x3883..0x3889  (6 bytes)
DATA_postura_04:
	defb 001h,000h,03fh,048h,00fh	; 3883
	defb 0feh	; 3888

; ----------------------------------------------------------------------
; DATOS postura_05: Postura 5, salto de longitud, en el foso: cuadros y cuatro
;   piezas por dibujo, y se queda asi
;   0x3889..0x388f  (6 bytes)
DATA_postura_05:
	defb 001h,000h,03fh,049h,010h	; 3889
	defb 0feh	; 388e

; ----------------------------------------------------------------------
; DATOS postura_06: Postura 6, salto de altura, despega: cuadros y cuatro
;   piezas por dibujo, y se queda asi
;   0x388f..0x3895  (6 bytes)
DATA_postura_06:
	defb 001h,048h,03fh,005h,00bh	; 388f
	defb 0feh	; 3894

; ----------------------------------------------------------------------
; DATOS postura_07: Postura 7, salto de altura, de espaldas: cuadros y cuatro
;   piezas por dibujo, y se queda asi
;   0x3895..0x389b  (6 bytes)
DATA_postura_07:
	defb 001h,000h,03fh,006h,04ch	; 3895
	defb 0feh	; 389a

; ----------------------------------------------------------------------
; DATOS postura_08: Postura 8, salto de altura, en la colchoneta: cuadros y
;   cuatro piezas por dibujo, y se queda asi
;   0x389b..0x38a1  (6 bytes)
DATA_postura_08:
	defb 001h,000h,03fh,003h,04dh	; 389b
	defb 0feh	; 38a0

; ----------------------------------------------------------------------
; DATOS postura_11: Postura 11, salta la valla: cuadros y cuatro piezas por
;   dibujo, y sigue corriendo
;   0x38a1..0x38b1  (16 bytes)
DATA_postura_11:
	defb 010h,04dh,03fh,00dh,014h	; 38a1
	defb 008h,04eh,03fh,00eh,015h	; 38a6
	defb 010h,04fh,03fh,00fh,016h	; 38ab
	defb 0fdh	; 38b0

; ----------------------------------------------------------------------
; DATOS postura_12: Postura 12, peso, ya lanzado: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x38b1..0x38b7  (6 bytes)
DATA_postura_12:
	defb 001h,04bh,03fh,00bh,012h	; 38b1
	defb 0feh	; 38b6

; ----------------------------------------------------------------------
; DATOS postura_13: Postura 13, peso, gira: cuadros y cuatro piezas por
;   dibujo, y vuelve a empezar
;   0x38b7..0x38c2  (11 bytes)
DATA_postura_13:
	defb 008h,0cah,03fh,00ah,011h	; 38b7
	defb 008h,0cch,03fh,00ch,013h	; 38bc
	defb 0ffh	; 38c1

; ----------------------------------------------------------------------
; DATOS postura_14: Postura 14, peso, quieto: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x38c2..0x38c8  (6 bytes)
DATA_postura_14:
	defb 001h,0cah,03fh,00ah,011h	; 38c2
	defb 0feh	; 38c7

; ----------------------------------------------------------------------
; DATOS postura_15: Postura 15, disco, quieto: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x38c8..0x38ce  (6 bytes)
DATA_postura_15:
	defb 001h,050h,03fh,010h,017h	; 38c8
	defb 0feh	; 38cd

; ----------------------------------------------------------------------
; DATOS postura_16: Postura 16, disco, gira: cuadros y cuatro piezas por
;   dibujo, y vuelve a empezar
;   0x38ce..0x38d9  (11 bytes)
DATA_postura_16:
	defb 008h,050h,03fh,010h,017h	; 38ce
	defb 008h,051h,03fh,091h,018h	; 38d3
	defb 0ffh	; 38d8

; ----------------------------------------------------------------------
; DATOS postura_17: Postura 17, disco, ya lanzado: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x38d9..0x38df  (6 bytes)
DATA_postura_17:
	defb 001h,052h,03fh,012h,019h	; 38d9
	defb 0feh	; 38de

; ----------------------------------------------------------------------
; DATOS postura_18: Postura 18, jabalina, quieto: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x38df..0x38e5  (6 bytes)
DATA_postura_18:
	defb 001h,046h,00bh,0d8h,004h	; 38df
	defb 0feh	; 38e4

; ----------------------------------------------------------------------
; DATOS postura_19: Postura 19, jabalina, corre: cuadros y cuatro piezas por
;   dibujo, y vuelve a empezar
;   0x38e5..0x3909  (36 bytes)
DATA_postura_19:
	defb 002h,046h,009h,0d4h,000h	; 38e5
	defb 002h,046h,009h,0d4h,001h	; 38ea
	defb 002h,046h,00ah,0d6h,002h	; 38ef
	defb 002h,046h,00ah,0d6h,003h	; 38f4
	defb 002h,046h,00bh,0d8h,004h	; 38f9
	defb 002h,046h,00bh,0d8h,005h	; 38fe
	defb 002h,046h,009h,0d4h,0c6h	; 3903
	defb 0ffh	; 3908

; ----------------------------------------------------------------------
; DATOS postura_20: Postura 20, jabalina, ya lanzada: cuadros y cuatro piezas
;   por dibujo, y se queda asi
;   0x3909..0x390f  (6 bytes)
DATA_postura_20:
	defb 001h,047h,03fh,004h,00ah	; 3909
	defb 0feh	; 390e

; ----------------------------------------------------------------------
; DATOS postura_21: Postura 21, pertiga, quieto: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x390f..0x3915  (6 bytes)
DATA_postura_21:
	defb 001h,001h,00ch,0d5h,000h	; 390f
	defb 0feh	; 3914

; ----------------------------------------------------------------------
; DATOS postura_22: Postura 22, pertiga, corre: cuadros y cuatro piezas por
;   dibujo, y vuelve a empezar
;   0x3915..0x3939  (36 bytes)
DATA_postura_22:
	defb 002h,001h,00ch,0d5h,000h	; 3915
	defb 002h,001h,00ch,0d5h,001h	; 391a
	defb 002h,001h,006h,0d7h,002h	; 391f
	defb 002h,001h,006h,0d7h,003h	; 3924
	defb 002h,001h,007h,0d9h,004h	; 3929
	defb 002h,001h,007h,0d9h,005h	; 392e
	defb 002h,001h,00ch,0d5h,0c6h	; 3933
	defb 0ffh	; 3938

; ----------------------------------------------------------------------
; DATOS postura_23: Postura 23, pertiga, corre con ella bajada: cuadros y
;   cuatro piezas por dibujo, y vuelve a empezar
;   0x3939..0x395d  (36 bytes)
DATA_postura_23:
	defb 002h,044h,008h,0d4h,000h	; 3939
	defb 002h,044h,008h,0d4h,001h	; 393e
	defb 002h,044h,00dh,0d6h,002h	; 3943
	defb 002h,044h,00dh,0d6h,003h	; 3948
	defb 002h,044h,00eh,0d8h,004h	; 394d
	defb 002h,044h,00eh,0d8h,005h	; 3952
	defb 002h,044h,008h,0d4h,0c6h	; 3957
	defb 0ffh	; 395c

; ----------------------------------------------------------------------
; DATOS postura_24: Postura 24, pertiga, empieza a subir: cuadros y cuatro
;   piezas por dibujo, y se queda asi
;   0x395d..0x3963  (6 bytes)
DATA_postura_24:
	defb 001h,044h,008h,0d4h,000h	; 395d
	defb 0feh	; 3962

; ----------------------------------------------------------------------
; DATOS postura_25: Postura 25, pertiga, cabeza abajo: cuadros y cuatro piezas
;   por dibujo, y se queda asi
;   0x3963..0x3969  (6 bytes)
DATA_postura_25:
	defb 001h,085h,03fh,001h,088h	; 3963
	defb 0feh	; 3968

; ----------------------------------------------------------------------
; DATOS postura_09: Postura 9, pertiga, por encima del liston: cuadros y
;   cuatro piezas por dibujo, y se queda asi
;   0x3969..0x396f  (6 bytes)
DATA_postura_09:
	defb 001h,0d4h,03fh,002h,089h	; 3969
	defb 0feh	; 396e

; ----------------------------------------------------------------------
; DATOS postura_26: Postura 26, pertiga, suelta: cuadros y cuatro piezas por
;   dibujo, y se queda asi
;   0x396f..0x3975  (6 bytes)
DATA_postura_26:
	defb 001h,053h,03fh,013h,01ah	; 396f
	defb 0feh	; 3974

; ----------------------------------------------------------------------
; DATOS postura_10: Postura 10, pertiga, en la colchoneta: cuadros y cuatro
;   piezas por dibujo, y se queda asi
;   0x3975..0x397b  (6 bytes)
DATA_postura_10:
	defb 001h,000h,03fh,003h,04dh	; 3975
	defb 0feh	; 397a

; ----------------------------------------------------------------------
; DATOS col_tribuna: Colores de la tribuna: parejas de cuantos y color, y un
;   cero
;   0x397b..0x3980  (5 bytes)
DATA_col_tribuna:
	defb 001h,071h	; 397b
	defb 005h,0b1h	; 397d
	defb 000h	; 397f

; ----------------------------------------------------------------------
; DATOS col_arriba: Colores del tercio de arriba
;   0x3980..0x3989  (9 bytes)
DATA_col_arriba:
	defb 001h,0e1h	; 3980
	defb 019h,0f4h	; 3982
	defb 00ch,0e1h	; 3984
	defb 001h,0f4h	; 3986
	defb 000h	; 3988

; ----------------------------------------------------------------------
; DATOS col_medio: Colores del de en medio
;   0x3989..0x3990  (7 bytes)
DATA_col_medio:
	defb 026h,0fch	; 3989
	defb 001h,0f6h	; 398b
	defb 059h,0fch	; 398d
	defb 000h	; 398f

; ----------------------------------------------------------------------
; DATOS col_abajo: Colores del de abajo
;   0x3990..0x399d  (13 bytes)
DATA_col_abajo:
	defb 026h,0fch	; 3990
	defb 001h,0f6h	; 3992
	defb 007h,01ch	; 3994
	defb 008h,070h	; 3996
	defb 008h,030h	; 3998
	defb 018h,0f1h	; 399a
	defb 000h	; 399c

; ----------------------------------------------------------------------
; DATOS col_fondo_vallas: Colores de 32 caracteres para vallas y rayas
;   0x399d..0x39a0  (3 bytes)
DATA_col_fondo_vallas:
	defb 020h,0f6h,000h	; 399d

; ----------------------------------------------------------------------
; DATOS col_liston: Colores de los postes y el liston, tres veces
;   0x39a0..0x39ad  (13 bytes)
DATA_col_liston:
	defb 005h,0ach,004h,0a6h	; 39a0
	defb 005h,0ach,004h,0a6h	; 39a4
	defb 005h,0ach,004h,0a6h	; 39a8
	defb 000h	; 39ac

; ----------------------------------------------------------------------
; DATOS col_pertiga: Colores de los 64 caracteres de la pertiga: cielo y
;   cesped
;   0x39ad..0x39b2  (5 bytes)
DATA_col_pertiga:
	defb 028h,01ch	; 39ad
	defb 018h,016h	; 39af
	defb 000h	; 39b1

; ----------------------------------------------------------------------
; DATOS col_colchoneta: Colores de la colchoneta
;   0x39b2..0x39b5  (3 bytes)
DATA_col_colchoneta:
	defb 008h,0a6h,000h	; 39b2

; ----------------------------------------------------------------------
; DATOS col_pertiga_mano: Colores de la pertiga que lleva el atleta
;   0x39b5..0x39ba  (5 bytes)
DATA_col_pertiga_mano:
	defb 003h,01ch	; 39b5
	defb 003h,016h	; 39b7
	defb 000h	; 39b9

; ----------------------------------------------------------------------
; DATOS g_palo: El liston visto en diagonal, dos lineas por punto. Se usa dos
;   veces: 16 bytes desde aqui y 10 desde 0x39C2
;   0x39ba..0x39cc  (18 bytes)
DATA_g_palo:
	defb 080h,080h,0c0h,0c0h,060h,060h,030h,030h	; 39ba  ....``00
	defb 018h,018h,00ch,00ch,006h,006h,003h,003h	; 39c2  ........
	defb 001h,001h	; 39ca

; ----------------------------------------------------------------------
; DATOS cifras_cartel: Las diez cifras de los carteles, en negativo: en el
;   sprite blanco quedan huecas
;   0x39cc..0x3a1c  (80 bytes)
DATA_cifras_cartel:
	defb 000h,0ffh,0e7h,0dbh,0dbh,0dbh,0e7h,0ffh	; 39cc  ........
	defb 000h,0ffh,0f7h,0f7h,0f7h,0f7h,0e3h,0ffh	; 39d4  ........
	defb 000h,0ffh,0c7h,0fbh,0e7h,0dfh,0c3h,0ffh	; 39dc  ........
	defb 000h,0ffh,0c7h,0fbh,0e3h,0fbh,0c7h,0ffh	; 39e4  ........
	defb 000h,0ffh,0d7h,0d7h,0c3h,0f7h,0f7h,0ffh	; 39ec  ........
	defb 000h,0ffh,0c3h,0dfh,0c7h,0fbh,0c7h,0ffh	; 39f4  ........
	defb 000h,0ffh,0dfh,0dfh,0c7h,0dbh,0e7h,0ffh	; 39fc  ........
	defb 000h,0ffh,0c3h,0fbh,0fbh,0fbh,0fbh,0ffh	; 3a04  ........
	defb 000h,0ffh,0e7h,0dbh,0e7h,0dbh,0e7h,0ffh	; 3a0c  ........
	defb 000h,0ffh,0e7h,0dbh,0e3h,0fbh,0fbh,0ffh	; 3a14  ........

; ----------------------------------------------------------------------
; DATOS g_raya: La raya del suelo
;   0x3a1c..0x3a24  (8 bytes)
DATA_g_raya:
	defb 0f0h,0f0h,078h,078h,03ch,03ch,01eh,01eh	; 3a1c  ..xx<<..

; ----------------------------------------------------------------------
; DATOS g_postes: Las bases de los postes, tres trozos empaquetados
;   0x3a24..0x3a48  (36 bytes)
DATA_g_postes:
	defb 0c3h,0e0h,051h,080h,0afh,0afh,0b7h,0b7h,03bh,03bh,01dh,01dh,00eh,00eh,007h,007h	; 3a24  ..Q.....;;......
	defb 003h,003h,001h,001h,004h,000h,0c4h,01ch,0cah,0ddh,044h,05dh,05dh,09dh,09dh,0c4h	; 3a34  ..........D]]...
	defb 0ddh,0c2h,05dh,000h	; 3a44

; ----------------------------------------------------------------------
; DATOS g_colchoneta: La colchoneta: el borde y la parte lisa
;   0x3a48..0x3a5e  (22 bytes)
DATA_g_colchoneta:
	defb 004h,08eh,001h,084h,001h,000h,004h,04ch,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h	; 3a48  .......L........
	defb 0fch,0fch,0feh,0feh,008h,000h	; 3a58

; ----------------------------------------------------------------------
; DATOS g_marcador: Los siete caracteres del marcador
;   0x3a5e..0x3a71  (19 bytes)
DATA_g_marcador:
	defb 005h,081h,042h,080h,080h,005h,0c3h,001h,005h,081h,007h,0c3h,080h,0c8h,001h,0c8h,080h,088h,000h	; 3a5e  ..B................

; ----------------------------------------------------------------------
; DATOS g_tribuna: La tribuna con el publico: 24 caracteres
;   0x3a71..0x3b2f  (190 bytes)
DATA_g_tribuna:
	defb 088h,04ah,052h,022h,088h,042h,048h,012h,030h,044h,033h,0b2h,001h,04bh,0cch,0cch	; 3a71  .JR".BH.0D3..K..
	defb 003h,043h,04ch,007h,0c3h,0b3h,030h,0cch,078h,001h,043h,00ch,033h,03fh,001h,046h	; 3a81  .CL...0.x.C.3?.F
	defb 031h,079h,030h,030h,0cch,0fch,002h,045h,033h,030h,003h,002h,006h,083h,05ch,0c9h	; 3a91  1y00...E30....\.
	defb 0f7h,0f0h,0feh,0feh,024h,04ah,010h,04ah,088h,024h,0c8h,0c3h,013h,00ch,08ch,033h	; 3aa1  ....$J.J.$.....3
	defb 01eh,040h,00ch,0c0h,080h,006h,006h,030h,030h,048h,078h,001h,048h,030h,030h,003h	; 3ab1  .@.....00Hx.H00.
	defb 08fh,083h,003h,00ch,00fh,001h,047h,003h,0c3h,0f0h,0c0h,030h,0d0h,0d8h,083h,053h	; 3ac1  ......G....0...S
	defb 093h,0efh,00fh,07fh,07fh,048h,022h,0a1h,004h,084h,031h,008h,04ch,030h,004h,084h	; 3ad1  .....H"...1.L0..
	defb 030h,00ch,01eh,001h,042h,0c6h,0c6h,001h,044h,030h,030h,04ah,078h,001h,044h,0c0h	; 3ae1  0...B...D00Jx.D.
	defb 0c0h,00ch,00ch,002h,04bh,00ch,0ceh,0c0h,001h,001h,00ch,00ch,00ch,033h,05eh,09eh	; 3af1  ....K........3^.
	defb 088h,04ch,092h,021h,028h,081h,020h,04ah,081h,02bh,003h,0d4h,0c2h,032h,001h,04ah	; 3b01  .L.!(. J.+...2.J
	defb 04ch,00ch,033h,01eh,008h,0c2h,0cch,00ch,092h,01eh,001h,043h,030h,078h,030h,001h	; 3b11  L.3........C0x0.
	defb 042h,078h,0fch,002h,048h,08ch,0bfh,00ch,00ch,033h,01eh,080h,040h,000h	; 3b21  Bx..H....3..@.

; ----------------------------------------------------------------------
; DATOS g_valla: La valla de pie, 12 caracteres
;   0x3b2f..0x3b4b  (28 bytes)
DATA_g_valla:
	defb 004h,047h,01ch,01eh,01eh,01fh,01bh,019h,019h,0c7h,018h,0c2h,0f8h,015h	; 3b2f  .G............
	defb 048h,080h,080h,0c0h,0c0h,060h,060h,030h,038h,0cdh,018h,0c2h,0f8h,000h	; 3b3d  H....``08.....

; ----------------------------------------------------------------------
; DATOS g_valla_tumbada: La valla tumbada, 10 caracteres
;   0x3b4b..0x3b6b  (32 bytes)
DATA_g_valla_tumbada:
	defb 00bh,0c3h,0c0h,082h,003h,0c3h,00ch,042h,00fh,00fh,005h,041h,001h,082h,006h,082h	; 3b4b  .......B...A....
	defb 001h,046h,003h,00fh,03eh,0f8h,0e0h,080h,007h,0c3h,0f0h,042h,0e0h,080h,005h,000h	; 3b5b  .F..>......B....

; ----------------------------------------------------------------------
; DATOS g_logotipo: El logotipo de Activision, 24 caracteres
;   0x3b6b..0x3bd8  (109 bytes)
DATA_g_logotipo:
	defb 009h,045h,0e0h,080h,08eh,08ah,0eeh,015h,045h,0eah,0aah,0eeh,082h,08eh,006h,042h	; 3b6b  .E......E......B
	defb 001h,003h,00bh,043h,06bh,08ah,08bh,001h,041h,003h,001h,047h,00dh,01dh,034h,07dh	; 3b7b  ...Ck...A..G..4}
	defb 0fdh,085h,005h,009h,047h,020h,021h,0bbh,0a9h,0a9h,080h,080h,001h,082h,045h,011h	; 3b8b  ....G !.......E.
	defb 0d5h,015h,015h,0d5h,009h,045h,017h,015h,097h,011h,011h,003h,047h,007h,00ch,018h	; 3b9b  .....E......G...
	defb 032h,062h,0c2h,082h,009h,045h,077h,051h,073h,051h,077h,003h,041h,0f8h,001h,045h	; 3bab  2b...EwQsQw.A..E
	defb 0ebh,08ah,0eah,02ah,0ebh,009h,046h,017h,015h,017h,011h,051h,040h,004h,045h,0b2h	; 3bbb  ...*..F....Q@.E.
	defb 0bah,0aeh,0a6h,0a2h,009h,045h,075h,055h,077h,051h,071h,00ah,000h	; 3bcb  .....EuUwQq..

; ----------------------------------------------------------------------
; DATOS g_letras: 37 letras, cifras y signos. La B y la F faltan; en el sitio
;   de la K hay un asterisco y en el de la Q una almohadilla
;   0x3bd8..0x3ce8  (272 bytes)
DATA_g_letras:
	defb 047h,020h,050h,088h,088h,0f8h,088h,088h,001h,083h,005h,042h,070h,088h,0c3h,080h	; 3bd8  G P........Bp...
	defb 042h,088h,070h,001h,041h,0f0h,0c5h,088h,041h,0f0h,001h,047h,0f8h,080h,080h,0f0h	; 3be8  B.p.A...A..G....
	defb 080h,080h,0f8h,007h,082h,041h,078h,0c3h,080h,043h,098h,088h,078h,001h,0c3h,088h	; 3bf8  .....Ax..C..x...
	defb 041h,0f8h,0c3h,088h,001h,041h,070h,0c5h,020h,041h,070h,001h,0c5h,008h,042h,088h	; 3c08  A....Ap. Ap...B.
	defb 070h,001h,047h,020h,0a8h,070h,020h,070h,0a8h,020h,001h,0c6h,080h,041h,0f8h,001h	; 3c18  p.G .p p. ...A..
	defb 044h,088h,0d8h,0a8h,0a8h,0c3h,088h,001h,047h,088h,088h,0c8h,0a8h,098h,088h,088h	; 3c28  D.......G.......
	defb 001h,041h,070h,0c5h,088h,041h,070h,001h,044h,0f0h,088h,088h,0f0h,0c3h,080h,001h	; 3c38  .Ap..Ap.D.......
	defb 047h,050h,050h,0f8h,050h,0f8h,050h,050h,001h,047h,0f0h,088h,088h,0f0h,0a0h,090h	; 3c48  GPP.P.PP.G......
	defb 088h,001h,047h,070h,088h,080h,070h,008h,088h,070h,001h,041h,0f8h,0c6h,020h,001h	; 3c58  ..Gp..p..p.A.. .
	defb 0c6h,088h,041h,070h,001h,0c5h,088h,042h,050h,020h,001h,0c3h,088h,044h,0a8h,0a8h	; 3c68  ..Ap...BP ...D..
	defb 0d8h,088h,004h,041h,03eh,0c4h,02ah,043h,088h,088h,050h,0c4h,020h,001h,047h,070h	; 3c78  ...A>.*C..P. .Gp
	defb 088h,098h,0a8h,0c8h,088h,070h,001h,042h,020h,060h,0c4h,020h,041h,070h,001h,047h	; 3c88  .....p.B `. Ap.G
	defb 070h,088h,008h,030h,040h,080h,0f8h,001h,047h,0f8h,008h,010h,030h,008h,088h,070h	; 3c98  p..0@...G...0..p
	defb 001h,047h,010h,030h,050h,090h,0f8h,010h,010h,001h,047h,0f8h,080h,0f0h,008h,008h	; 3ca8  .G.0P.....G.....
	defb 088h,070h,001h,047h,038h,040h,080h,0f0h,088h,088h,070h,001h,044h,0f8h,008h,010h	; 3cb8  .p.G8@....p.D...
	defb 020h,0c3h,040h,001h,047h,070h,088h,088h,070h,088h,088h,070h,001h,047h,070h,088h	; 3cc8   .@.Gp..p..p.Gp.
	defb 088h,078h,008h,010h,0e0h,003h,041h,020h,001h,041h,020h,009h,041h,020h,001h,000h	; 3cd8  .x....A .A .A ..

; ======================================================================
; CODIGO 0x3ce8..0x3d0d  (37 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
sonido_calla:		; Entrada 1 del sonido: callar
	jp calla		;3ce8
sonido_pide:		; Entrada 2: pedir el sonido A
	jp pide		;3ceb
sonido_cuadro:		; Entrada 3: un cuadro
	jp toca		;3cee
calla:		; Borra las variables del sonido y calla los tres canales
	ld hl,0e300h		;3cf1
	ld de,0e301h		;3cf4   ; desde 0xE300
	ld a,000h		;3cf7
	ld bc,00025h		;3cf9   ; 37 bytes mas
	ld (hl),a			;3cfc
	ldir		;3cfd
	ld a,0bfh		;3cff   ; 0xE31F: tonos y ruido apagados
	ld (0e31fh),a		;3d01   ; 0xBF
	ld hl,00101h		;3d04   ; volumenes y ritmo de partida
	ld (0e323h),hl		;3d07   ; envolvente
	jp manda_psg		;3d0a   ; y los manda al PSG

; ----------------------------------------------------------------------
; DATOS sin_uso_3D0D: Un `ret` suelto que no alcanza nadie
;   0x3d0d..0x3d0e  (1 bytes)
DATA_sin_uso_3D0D:
	defb 0c9h	; 3d0d

; ======================================================================
; CODIGO 0x3d0e..0x3dac  (158 bytes)
; ======================================================================


pide:		; Pone en marcha el sonido A, de 0 a 8, si en su canal no hay uno mas importante
	cp 009h		;3d0e   ; no hay mas
	ret nc			;3d10   ; no es un sonido
	push bc			;3d11
	push hl			;3d12
	push ix		;3d13
	ld hl,0e32ah		;3d15
	ld (hl),000h		;3d18   ; para el motor mientras lo cambia
	add a,a			;3d1a   ; dos bytes por sonido
	ld b,000h		;3d1b
	ld c,a			;3d1d
	ld hl,DATA_sonidos		;3d1e   ; la lista de sonidos
	add hl,bc			;3d21
	ld a,(hl)			;3d22
	inc hl			;3d23
	ld h,(hl)			;3d24
	ld l,a			;3d25   ; HL = el sonido
	ld a,(hl)			;3d26   ; el canal
	rlca			;3d27   ; ocho bytes por canal
	rlca			;3d28
	rlca			;3d29
	ld ix,0e300h		;3d2a   ; IX = 0xE300
	ld c,a			;3d2e
	add ix,bc		;3d2f   ; la ficha del canal
	inc hl			;3d31
	ld a,(hl)			;3d32   ; su importancia
	cp (ix+006h)		;3d33   ; el que suena vale mas
	jr c,pide_fin		;3d36
	ld (ix+006h),a		;3d38   ; desde ahora manda este
	inc hl			;3d3b
	ld (ix+002h),l		;3d3c   ; por donde va
	ld (ix+003h),h		;3d3f
	ld a,001h		;3d42   ; empieza en el cuadro siguiente
	ld (ix+004h),a		;3d44
pide_fin:		; Vuelve a poner en marcha el motor
	ld a,001h		;3d47
	ld (0e32ah),a		;3d49   ; 0xE32A
	pop ix		;3d4c
	pop hl			;3d4e
	pop bc			;3d4f
	ret			;3d50
toca:		; Un cuadro de sonido: tres canales y catorce registros
	ld a,(0e32ah)		;3d51   ; 0xE32A
	and a			;3d54   ; el motor esta parado
	ret z			;3d55   ; aun se esta pidiendo un sonido
	ld b,003h		;3d56   ; tres canales
	ld ix,0e300h		;3d58
	ld iy,0e318h		;3d5c   ; los periodos
	ld hl,0e320h		;3d60   ; y los volumenes
	ld (0e328h),hl		;3d63   ; 0xE328: el volumen de este canal; no lo lee nadie
toca_canal:		; Un canal: IX = su ficha, IY = su periodo
	push bc			;3d66
	ld a,(ix+003h)		;3d67   ; por donde va, byte alto
	and a			;3d6a   ; nada que tocar
	jr z,canal_siguiente		;3d6b
	ld a,(ix+004h)		;3d6d   ; cuadros que faltan
	dec a			;3d70
	jp z,lee_orden		;3d71
	ld (ix+004h),a		;3d74   ; un cuadro menos
	jr nz,canal_siguiente		;3d77
lee_orden:		; Lee ordenes hasta que una pida esperar
	ld d,(ix+003h)		;3d79   ; DE = la orden
	ld e,(ix+002h)		;3d7c
L_3D7F:
	ld a,(de)			;3d7f
	push af			;3d80   ; guarda la orden
	and 0f0h		;3d81
	cp 030h		;3d83   ; 0x30 a 0x3F: esperar
	jp z,espera		;3d85
	pop af			;3d88
	cp 014h		;3d89   ; 0x14 en adelante: se acabo
	jp nc,orden_acabar		;3d8b
	add a,a			;3d8e   ; dos bytes
	ld hl,DATA_ordenes_sonido		;3d8f   ; la tabla de ordenes
	ld b,000h		;3d92
	ld c,a			;3d94
	add hl,bc			;3d95   ; HL = la entrada
	ld a,(hl)			;3d96
	inc hl			;3d97
	ld h,(hl)			;3d98
	ld l,a			;3d99
	inc de			;3d9a
	ld a,(de)			;3d9b   ; A = el byte que sigue
	jp (hl)			;3d9c   ; la rutina de la orden
canal_siguiente:		; Pasa al canal que viene
	ld bc,00008h		;3d9d
	add ix,bc		;3da0   ; ocho bytes por ficha
	inc iy		;3da2   ; dos por periodo
	inc iy		;3da4
	pop bc			;3da6
	djnz toca_canal		;3da7
	jp manda_psg		;3da9   ; y manda los registros al PSG

; ----------------------------------------------------------------------
; DATOS ordenes_sonido: Las veinte ordenes, 0x00 a 0x13. 0x03, 0x07 y 0x0B no
;   se han escrito
;   0x3dac..0x3dd4  (40 bytes)
DATA_ordenes_sonido:
	defw 03e89h,03e92h,03e77h,03dd4h	; 3dac  -> nota_a mezcla_a volumen_a orden_vacia
	defw 03ea1h,03eaah,03e7dh,03dd4h	; 3db4  -> nota_b mezcla_b volumen_b orden_vacia
	defw 03eaeh,03eb7h,03e83h,03dd4h	; 3dbc  -> nota_c mezcla_c volumen_c orden_vacia
	defw 03e06h,03e21h,03e27h,03f02h	; 3dc4  -> orden_acabar orden_cuenta orden_bucle orden_rutina
	defw 03e4ah,03e5bh,03e6ch,03e55h	; 3dcc  -> orden_salta orden_forma orden_envolvente orden_ruido

; ======================================================================
; CODIGO 0x3dd4..0x3df7  (35 bytes)
; ======================================================================


orden_vacia:		; Ordenes 0x03, 0x07 y 0x0B: vuelve a leer la misma orden y se queda dando vueltas. Ningun sonido las usa
	jp L_3D7F		;3dd4
espera:		; 0x30 a 0x3E: una nota de duracion fija; 0x3F: los cuadros que diga el byte siguiente
	pop af			;3dd7
	and 00fh		;3dd8   ; cual de las quince
	cp 00fh		;3dda
	jr z,espera_n		;3ddc   ; 0x3F
	ld hl,DATA_duraciones		;3dde   ; la tabla de duraciones
	ld b,000h		;3de1
	ld c,a			;3de3
	add hl,bc			;3de4
	ld a,(hl)			;3de5   ; los cuadros
pone_espera:		; Apunta la espera y por donde seguir
	ld (ix+004h),a		;3de6
	inc de			;3de9
	ld (ix+002h),e		;3dea   ; la orden siguiente
	ld (ix+003h),d		;3ded
	jp canal_siguiente		;3df0
espera_n:		; 0x3F n: espera n cuadros
	inc de			;3df3
	ld a,(de)			;3df4   ; el byte que sigue
	jr pone_espera		;3df5

; ----------------------------------------------------------------------
; DATOS duraciones: De la redonda (96 cuadros) hacia abajo, con puntillos y
;   tresillos
;   0x3df7..0x3e06  (15 bytes)
DATA_duraciones:
	defb 060h,030h,018h,00ch,006h	; 3df7
	defb 020h,010h,008h,004h,002h	; 3dfc
	defb 09ah,048h,024h,012h,009h	; 3e01

; ======================================================================
; CODIGO 0x3e06..0x3e14  (14 bytes)
; ======================================================================


orden_acabar:		; Orden 0x0C, o de 0x14 en adelante: el canal queda libre
	ld a,000h		;3e06
	ld (ix+002h),a		;3e08   ; sin direccion no hay nada que tocar
	ld (ix+003h),a		;3e0b
	ld (ix+006h),a		;3e0e   ; y su importancia, a cero
	jp canal_siguiente		;3e11

; ----------------------------------------------------------------------
; DATOS sin_uso_3E14: Guarda una espera como 0x3DE6. No la alcanza nadie
;   0x3e14..0x3e21  (13 bytes)
DATA_sin_uso_3E14:
	defb 0ddh,077h,004h,013h,0ddh,073h,002h,0ddh,072h,003h,0c3h,09dh,03dh	; 3e14  .w...s..r...=

; ======================================================================
; CODIGO 0x3e21..0x3e3f  (30 bytes)
; ======================================================================


orden_cuenta:		; Orden 0x0D n: contador de vueltas
	ld (ix+005h),a		;3e21
	jp orden_siguiente		;3e24
orden_bucle:		; Orden 0x0E: vuelve a la direccion que sigue hasta gastar el contador
	ld c,(ix+005h)		;3e27   ; ix+5
	dec c			;3e2a
	jr nz,bucle_salta		;3e2b   ; aun quedan
	inc de			;3e2d   ; salta la direccion
	jp orden_siguiente		;3e2e
bucle_salta:		; Aun quedan vueltas
	ld (ix+005h),c		;3e31
	ld (ix+002h),a		;3e34   ; la direccion, byte bajo
	inc de			;3e37
	ld a,(de)			;3e38
	ld (ix+003h),a		;3e39   ; y alto
	jp lee_orden		;3e3c

; ----------------------------------------------------------------------
; DATOS sin_uso_3E3F: Un salto igual que el de la orden 0x10. No lo alcanza
;   nadie
;   0x3e3f..0x3e4a  (11 bytes)
DATA_sin_uso_3E3F:
	defb 0ddh,077h,002h,013h,01ah,0ddh,077h,003h,0c3h,079h,03dh	; 3e3f  .w....w..y=

; ======================================================================
; CODIGO 0x3e4a..0x3eea  (160 bytes)
; ======================================================================


orden_salta:		; Orden 0x10: sigue en otra direccion
	ld (ix+002h),a		;3e4a   ; la direccion, byte bajo
	inc de			;3e4d
	ld a,(de)			;3e4e
	ld (ix+003h),a		;3e4f   ; y alto
	jp lee_orden		;3e52
orden_ruido:		; Orden 0x13 n: periodo del ruido
	ld (0e31eh),a		;3e55   ; 0xE31E: registro 6
	jp orden_siguiente		;3e58
orden_forma:		; Orden 0x11 n: forma de la envolvente, y la vuelve a empezar
	ld (0e325h),a		;3e5b
	ld a,00dh		;3e5e   ; registro 13
	out (0a0h),a		;3e60   ; escribe directamente en el PSG
	ld a,(0e325h)		;3e62
	out (0a1h),a		;3e65   ; dos veces
	out (0a1h),a		;3e67
	jp orden_siguiente		;3e69
orden_envolvente:		; Orden 0x12: periodo de la envolvente
	ld (0e323h),a		;3e6c   ; 0xE323: byte bajo
	inc de			;3e6f
	ld a,(de)			;3e70
	ld (0e324h),a		;3e71   ; 0xE324: byte alto
	jp orden_siguiente		;3e74
volumen_a:		; Orden 0x02 n: volumen del canal A
	ld (0e320h),a		;3e77   ; 0xE320: registro 8
	jp orden_siguiente		;3e7a
volumen_b:		; Orden 0x06 n: el del B
	ld (0e321h),a		;3e7d   ; 0xE321: registro 9
	jp orden_siguiente		;3e80
volumen_c:		; Orden 0x0A n: el del C
	ld (0e322h),a		;3e83   ; 0xE322: registro 10
	jp orden_siguiente		;3e86
nota_a:		; Orden 0x00: nota del canal A
	call periodo		;3e89
	ld (0e318h),hl		;3e8c   ; registros 0 y 1
	jp orden_siguiente		;3e8f
mezcla_a:		; Orden 0x01 n: tono y ruido del canal A
	ld b,0f6h		;3e92   ; mascara del canal A: bits 0 y 3
mezcla:		; Cambia los dos bits de un canal en el registro 7
	ld a,(de)			;3e94
	ld c,a			;3e95
	ld a,(0e31fh)		;3e96
	and b			;3e99   ; los demas canales, como estan
	xor c			;3e9a   ; los dos bits: o lo que habia en esos sitios, que ya es cero
	ld (0e31fh),a		;3e9b
	jp orden_siguiente		;3e9e
nota_b:		; Orden 0x04: nota del canal B
	call periodo		;3ea1
	ld (0e31ah),hl		;3ea4   ; registros 2 y 3
	jp orden_siguiente		;3ea7
mezcla_b:		; Orden 0x05 n: tono y ruido del B
	ld b,0edh		;3eaa   ; mascara del canal B
	jr mezcla		;3eac
nota_c:		; Orden 0x08: nota del canal C
	call periodo		;3eae
	ld (0e31ch),hl		;3eb1   ; registros 4 y 5
	jp orden_siguiente		;3eb4
mezcla_c:		; Orden 0x09 n: tono y ruido del C
	ld b,0dbh		;3eb7   ; mascara del canal C
	jr mezcla		;3eb9
periodo:		; HL = periodo: nota en la mitad alta y octava en la baja. 0xFF: los dos bytes que siguen tal cual, pero ese camino vuelve mal
	push af			;3ebb
	cp 0ffh		;3ebc   ; 0xFF: un periodo suelto. Va por un camino que no saca AF de la pila
	jr z,periodo_directo		;3ebe
	and 00fh		;3ec0   ; octava
	ld b,a			;3ec2   ; B = la octava
	pop af			;3ec3
	and 0f0h		;3ec4   ; la nota
	srl a		;3ec6   ; nota, por dos
	srl a		;3ec8
	srl a		;3eca
	push bc			;3ecc
	ld b,000h		;3ecd
	ld c,a			;3ecf   ; la nota por dos
	ld hl,DATA_notas		;3ed0   ; doce palabras
	add hl,bc			;3ed3
	ld a,(hl)			;3ed4   ; byte alto
	inc hl			;3ed5
	ld l,(hl)			;3ed6   ; byte bajo
	ld h,a			;3ed7
	pop bc			;3ed8
	ld a,b			;3ed9
	or b			;3eda
	ret z			;3edb   ; octava cero
octava:		; Media por cada octava que sube
	srl h		;3edc
	rr l		;3ede   ; HL entre dos
	djnz octava		;3ee0
	ret			;3ee2
periodo_directo:		; Byte alto y byte bajo. Fallo: el `push af` de 0x3EBB no se deshace
	inc de			;3ee3   ; byte alto
	ld a,(de)			;3ee4
	ld h,a			;3ee5   ; H
	inc de			;3ee6
	ld a,(de)			;3ee7
	ld l,a			;3ee8   ; L
	ret			;3ee9   ; AF sigue en la pila: este `ret` no volveria a su sitio. Ninguno de los sonidos usa la nota 0xFF

; ----------------------------------------------------------------------
; DATOS notas: Periodos de las doce notas de la octava mas baja
;   0x3eea..0x3f02  (24 bytes)
DATA_notas:
	defb 00dh,05dh	; 3eea
	defb 00ch,09ch	; 3eec
	defb 00bh,0e7h	; 3eee
	defb 00bh,03ch	; 3ef0
	defb 00ah,09bh	; 3ef2
	defb 00ah,002h	; 3ef4
	defb 009h,073h	; 3ef6
	defb 008h,0ebh	; 3ef8
	defb 008h,06bh	; 3efa
	defb 007h,0f2h	; 3efc
	defb 007h,080h	; 3efe
	defb 007h,014h	; 3f00

; ======================================================================
; CODIGO 0x3f02..0x3f2f  (45 bytes)
; ======================================================================


orden_rutina:		; Orden 0x0F: llama a una rutina. La usa el sonido 1 para poner en marcha el 8
	ld l,a			;3f02   ; byte bajo
	inc de			;3f03
	ld a,(de)			;3f04
	ld h,a			;3f05   ; byte alto
	call llama_hl		;3f06
	jp orden_siguiente		;3f09   ; y sigue
llama_hl:		; `jp (hl)`
	jp (hl)			;3f0c
orden_siguiente:		; Avanza y lee otra orden
	inc de			;3f0d   ; la siguiente
	ld (ix+002h),e		;3f0e   ; ix+2 e ix+3: por donde va
	ld (ix+003h),d		;3f11
	jp lee_orden		;3f14
manda_psg:		; Los registros 12 a 0 del PSG, de arriba abajo
	ld hl,0e324h		;3f17   ; de 0xE324 hacia abajo
	ld b,00ch		;3f1a   ; del 12 al 1
L_3F1C:
	ld c,0a0h		;3f1c   ; numero de registro
	out (c),b		;3f1e   ; elige registro
	ld c,0a1h		;3f20   ; el puerto del valor
	outd		;3f22   ; y su valor
	jr nz,L_3F1C		;3f24   ; hasta el registro 1
	ld c,0a0h		;3f26
	out (c),b		;3f28   ; el registro 0, aparte
	ld c,0a1h		;3f2a   ; el registro 0
	outd		;3f2c
	ret			;3f2e

; ----------------------------------------------------------------------
; DATOS sonido_0: Canal C. Sus ordenes caen en la tabla que sigue, cuyo primer
;   byte (0x2F) lo acaba: solo sirve para callar el canal
;   0x3f2f..0x3f31  (2 bytes)
DATA_sonido_0:
	defb 002h,00ch	; 3f2f

; ----------------------------------------------------------------------
; DATOS sonidos: Donde esta cada sonido, del 0 al 8. El valor del 0 es 0x3F2F
;   0x3f31..0x3f43  (18 bytes)
DATA_sonidos:
	defw 03f2fh,03f66h,03f43h,03f52h,03fb7h,03feah,03f61h,03fd1h,03f97h	; 3f31

; ----------------------------------------------------------------------
; DATOS sonido_2: El pie del atleta 1: canal A, ruido
;   0x3f43..0x3f52  (15 bytes)
DATA_sonido_2:
	defb 000h,000h,013h,017h,001h,001h,002h,008h,03fh,001h,001h,009h,002h,000h,00ch	; 3f43  ........?......

; ----------------------------------------------------------------------
; DATOS sonido_3: El pie del atleta 2: canal B, ruido
;   0x3f52..0x3f61  (15 bytes)
DATA_sonido_3:
	defb 001h,000h,013h,01fh,005h,002h,006h,008h,03fh,001h,005h,012h,006h,000h,00ch	; 3f52  ........?......

; ----------------------------------------------------------------------
; DATOS sonido_6: Canal A: salta a mitad del sonido 1. Nadie lo pide
;   0x3f61..0x3f66  (5 bytes)
DATA_sonido_6:
	defb 000h,003h	; 3f61
	defb 010h	; 3f63
	defw 03f72h	; 3f64

; ----------------------------------------------------------------------
; DATOS sonido_1: 1000 puntos o mas, canal A: pone en marcha el sonido 8
;   (0x3FB2)
;   0x3f66..0x3f6b  (5 bytes)
DATA_sonido_1:
	defb 000h,003h	; 3f66
	defb 00fh	; 3f68
	defw 03fb2h	; 3f69  -> pide_sonido_8

; ----------------------------------------------------------------------
; DATOS sonido_1_sigue: La melodia y el ruido del publico
;   0x3f6b..0x3f97  (44 bytes)
DATA_sonido_1_sigue:
	defb 002h,00ah,001h,008h,000h,003h,037h,012h,0ffh,030h,011h,00eh,013h,01ah,00ah,010h	; 3f6b  ......7..0......
	defb 009h,004h,000h,023h,037h,000h,043h,037h,000h,073h,03dh,000h,043h,034h,000h,073h	; 3f7b  ...#7.C7.s=.C4.s
	defb 031h,001h,009h,002h,000h,03fh,05fh,009h,024h,00ah,000h,00ch	; 3f8b  1....?_.$...

; ----------------------------------------------------------------------
; DATOS sonido_8: La segunda voz, canal B. La pone en marcha el sonido 1
;   0x3f97..0x3fb2  (27 bytes)
DATA_sonido_8:
	defb 001h,003h,005h,010h,006h,008h,004h,072h,037h,004h,072h,037h,004h,003h,037h,004h	; 3f97  .......r7.r7..7.
	defb 043h,03dh,004h,003h,034h,004h,043h,031h,005h,012h,00ch	; 3fa7  C=..4.C1...

; ======================================================================
; CODIGO 0x3fb2..0x3fb7  (5 bytes)
; ======================================================================


pide_sonido_8:		; La llama la orden 0x0F del sonido 1
	ld a,008h		;3fb2
	jp pide		;3fb4

; ----------------------------------------------------------------------
; DATOS sonido_4: El peso, el disco o la jabalina tocan el suelo: canal A
;   0x3fb7..0x3fd1  (26 bytes)
DATA_sonido_4:
	defb 000h,003h,000h,010h,001h,008h,002h,00fh,039h,002h,000h,038h,002h,008h,039h,002h	; 3fb7  ........9..8..9.
	defb 000h,038h,002h,007h,039h,002h,000h,001h,009h,00ch	; 3fc7  .8..9.....

; ----------------------------------------------------------------------
; DATOS sonido_7: El liston al suelo: canal A con envolvente
;   0x3fd1..0x3fea  (25 bytes)
DATA_sonido_7:
	defb 000h,003h,000h,004h,001h,008h,002h,010h,012h,0ffh,001h,011h,000h,03eh,011h,000h	; 3fd1  .............>..
	defb 034h,011h,000h,038h,002h,000h,001h,009h,00ch	; 3fe1  4..8.....

; ----------------------------------------------------------------------
; DATOS sonido_5: El disparo de salida: canal C, ruido con envolvente. Acaba
;   en el ultimo byte del cartucho
;   0x3fea..0x4000  (22 bytes)
DATA_sonido_5:
	defb 002h,003h,013h,01fh,009h,000h,008h,002h,012h,0ffh,00bh,00ah,010h,011h,000h,03fh	; 3fea  ...............?
	defb 018h,00ah,000h,009h,024h,00ch	; 3ffa

; ----------------------------------------------------------------------
; DATOS sin identificar  0x4000..0x8000  (16384 bytes)
DATA_4000:
	defb 041h,042h,03bh,000h,018h,035h,000h,000h,03ah,0f6h,0e2h,0c9h,000h,000h,000h,000h	; 4000  AB;..5..:.......
	defb 0f7h,009h,07eh,023h,066h,06fh,0c9h,000h,021h,032h,0e0h,07eh,0c9h,000h,000h,000h	; 4010  ..~#fo..!2.~....
	defb 021h,033h,0e0h,07eh,0c9h,000h,000h,000h,021h,034h,0e0h,0cbh,07eh,0c9h,000h,000h	; 4020  !3.~....!4..~...
	defb 0cdh,0f7h,016h,009h,07eh,0c9h,000h,000h,0c3h,0f4h,001h,0f3h,031h,0c0h,0e3h,0cdh	; 4030  ....~.......1...
	defb 0e8h,03ch,026h,03fh,0afh,057h,05fh,047h,04fh,0cdh,05eh,02ah,0cdh,064h,02ah,025h	; 4040  .<&?.W_GO.^*.d*%
	defb 020h,0fah,021h,082h,000h,0cdh,0dbh,02ah,0cdh,0dbh,02ah,021h,000h,0e0h,011h,001h	; 4050   .!....*..*!....
	defb 0e0h,075h,001h,0ffh,003h,0edh,0b0h,0dbh,099h,0dbh,099h,017h,030h,0fbh,021h,000h	; 4060  .u..........0.!.
	defb 006h,02bh,07ch,0b5h,028h,005h,0dbh,099h,017h,030h,0f6h,07ch,032h,000h,0e0h,0c3h	; 4070  .+|.(....0.|2...
	defb 08eh,000h,000h,000h,080h,001h,000h,007h,006h,002h,036h,005h,007h,006h,001h,0c8h	; 4080  ..........6.....
	defb 002h,0cdh,0e8h,02ah,0cdh,0a3h,022h,0cdh,0aeh,017h,0cdh,082h,00fh,03eh,081h,032h	; 4090  ...*.."......>.2
	defb 02fh,0e0h,021h,0b5h,0e2h,036h,048h,021h,035h,0e0h,0cbh,0deh,021h,051h,001h,022h	; 40a0  /.!..6H!5...!Q."
	defb 0f9h,0e2h,022h,0fbh,0e2h,021h,0f1h,016h,0c3h,0bbh,000h,022h,0f2h,0e2h,031h,0c0h	; 40b0  .."..!....."..1.
	defb 0e3h,0cdh,0a7h,001h,0cdh,073h,00fh,0cdh,051h,017h,0fbh,02ah,0f2h,0e2h,0cdh,044h	; 40c0  .....s..Q..*...D
	defb 013h,0cdh,0dah,023h,0cdh,0e0h,029h,0cdh,04dh,015h,0cdh,0cbh,005h,0cdh,0e8h,000h	; 40d0  ...#..).M.......
	defb 0cdh,06bh,024h,0cdh,062h,017h,018h,0e2h,0dfh,0cbh,047h,0c8h,0e6h,064h,0c0h,03ah	; 40e0  .k$.b.....G..d.:
	defb 036h,0e0h,0e6h,030h,0c0h,0cbh,086h,0efh,028h,03bh,03ah,0deh,0e2h,0feh,005h,021h	; 40f0  6..0....(;:....!
	defb 02eh,0e0h,020h,008h,0cbh,046h,020h,00eh,0cbh,096h,018h,00ah,0feh,006h,020h,006h	; 4100  .. ..F ....... .
	defb 0cbh,04eh,020h,002h,0cbh,09eh,07eh,0e6h,00ch,028h,01ah,047h,07eh,017h,017h,0a8h	; 4110  .N ...~..(.G~...
	defb 0e6h,00ch,020h,00bh,032h,0deh,0e2h,0cbh,086h,0cbh,08eh,021h,0d7h,0e2h,034h,03eh	; 4120  .. .2......!..4>
	defb 006h,032h,04ch,0e0h,0c9h,021h,035h,0e0h,0cbh,0c6h,03ah,0f7h,0e2h,0a7h,020h,00eh	; 4130  .2L..!5...:... .
	defb 0cfh,0feh,00ah,038h,003h,0cbh,0e6h,0c9h,03eh,008h,032h,04bh,0e0h,0c9h,0cbh,0f6h	; 4140  ...8....>.2K....
	defb 0c9h,021h,06ah,001h,022h,0f9h,0e2h,021h,0f6h,0e2h,034h,07eh,0feh,00bh,038h,00ah	; 4150  .!j."..!..4~..8.
	defb 036h,000h,021h,02eh,0e0h,0cbh,0feh,0c3h,08eh,000h,0cdh,0a3h,022h,0afh,0cdh,0fdh	; 4160  6.!........."...
	defb 00eh,0cdh,0f2h,016h,03eh,004h,028h,002h,03eh,00ch,032h,02eh,0e0h,0cdh,0fch,00ch	; 4170  ....>.(.>.2.....
	defb 0cdh,082h,00fh,021h,07dh,001h,0cdh,0e9h,011h,021h,041h,024h,0d7h,022h,0cah,0e2h	; 4180  ...!}....!A$."..
	defb 0cdh,094h,017h,021h,055h,024h,0d7h,022h,0bch,0e2h,021h,019h,024h,0f7h,032h,0c2h	; 4190  ...!U$."..!.$.2.
	defb 0e2h,0cdh,055h,002h,0c3h,0bbh,000h,021h,02fh,0e0h,0cbh,076h,0c0h,0e5h,03ah,0bbh	; 41a0  ..U....!/..v..:.
	defb 0e2h,057h,0e6h,007h,03ch,047h,03eh,0e8h,0c6h,018h,010h,0fch,05fh,07ah,01fh,01fh	; 41b0  .W..<G>....._z..
	defb 01fh,0e6h,003h,04fh,021h,0f0h,001h,009h,04eh,021h,0e4h,010h,009h,04bh,011h,050h	; 41c0  ...O!...N!...K.P
	defb 0e0h,006h,006h,0c5h,03eh,008h,008h,006h,004h,0e5h,07eh,023h,081h,012h,013h,010h	; 41d0  ....>.....~#....
	defb 0f9h,0e1h,008h,03dh,020h,0f0h,00eh,007h,009h,0c1h,010h,0e7h,0e1h,0cbh,0f6h,0c9h	; 41e0  ...= ...........
	defb 000h,003h,002h,001h,0e5h,0f5h,0c5h,0d5h,008h,0d9h,0f5h,0c5h,0d5h,0e5h,0ddh,0e5h	; 41f0  ................
	defb 0fdh,0e5h,021h,0b9h,0e2h,034h,07eh,03dh,020h,03ch,03ah,034h,0e0h,01fh,038h,003h	; 4200  ..!..4~= <:4..8.
	defb 0dbh,099h,0fbh,0cdh,071h,006h,0cdh,031h,02ah,0cdh,0eeh,03ch,021h,02fh,0e0h,0cbh	; 4210  ....q..1*..<!/..
	defb 08eh,03ah,000h,0e0h,0a7h,020h,00dh,021h,001h,0e0h,034h,07eh,0feh,005h,020h,004h	; 4220  .:... .!..4~.. .
	defb 036h,000h,018h,0d6h,021h,0b9h,0e2h,035h,020h,0d0h,021h,02fh,0e0h,0cbh,0ceh,0f3h	; 4230  6...!..5 .!/....
	defb 0cdh,018h,029h,0dbh,099h,0fbh,0fdh,0e1h,0ddh,0e1h,0e1h,0d1h,0c1h,0f1h,0d9h,008h	; 4240  ..).............
	defb 0d1h,0c1h,0f1h,0e1h,0c9h,021h,07ch,002h,0cdh,0f7h,016h,009h,009h,05eh,023h,056h	; 4250  .....!|......^#V
	defb 0ebh,0c9h,021h,068h,002h,0c3h,03ah,013h,061h,002h,061h,002h,03ch,004h,0b1h,002h	; 4260  ..!h..:.a.a.<...
	defb 03ch,004h,061h,002h,020h,005h,0b1h,002h,04fh,005h,0b1h,002h,061h,002h,061h,002h	; 4270  <.a. ...O...a.a.
	defb 087h,003h,092h,002h,087h,003h,061h,002h,0cah,004h,092h,002h,087h,003h,092h,002h	; 4280  ......a.........
	defb 061h,002h,006h,01ch,0cdh,0a7h,002h,0c8h,0ddh,07eh,066h,0feh,0a6h,0d8h,0ddh,036h	; 4290  a........~f....6
	defb 064h,000h,0ddh,036h,063h,000h,0c9h,0dfh,0a0h,0c8h,0cdh,0a9h,029h,023h,0cbh,066h	; 42a0  d..6c.......)#.f
	defb 0c9h,0cdh,0bah,028h,0c8h,0cdh,0aeh,028h,0ddh,0cbh,000h,0c6h,02ah,0d1h,0e2h,011h	; 42b0  ...(...(....*...
	defb 000h,0ffh,019h,07ch,0feh,003h,038h,003h,021h,000h,003h,0ddh,075h,063h,0ddh,074h	; 42c0  ...|..8.!...uc.t
	defb 064h,0efh,0cbh,0aeh,02bh,0cbh,0feh,02bh,0cbh,0d6h,0cbh,0ceh,021h,02fh,0e0h,0cbh	; 42d0  d...+..+....!/..
	defb 0c6h,0ddh,07eh,006h,0ddh,077h,062h,03eh,080h,032h,0adh,0e2h,021h,000h,000h,022h	; 42e0  ..~..wb>.2..!.."
	defb 0d3h,0e2h,022h,0d5h,0e2h,001h,008h,000h,0cfh,0feh,003h,021h,060h,003h,028h,01ch	; 42f0  .."........!`.(.
	defb 0feh,007h,009h,028h,017h,0ddh,0cbh,05ch,0f6h,009h,0e5h,021h,078h,003h,0cdh,088h	; 4300  ...(...\...!x...
	defb 004h,021h,030h,0e0h,0cbh,0e6h,0e1h,03eh,015h,032h,0c2h,0e2h,07eh,0ddh,077h,05dh	; 4310  .!0....>.2..~.w]
	defb 023h,07eh,0ddh,077h,05fh,023h,07eh,0ddh,077h,060h,0e5h,021h,022h,024h,0d7h,0ddh	; 4320  #~.w_#~.w`.!"$..
	defb 05eh,012h,0ddh,056h,013h,0a7h,0edh,052h,07dh,0e1h,023h,096h,0c6h,010h,0edh,044h	; 4330  ^..V...R}.#....D
	defb 032h,0d0h,0e2h,023h,07eh,057h,01eh,000h,0d5h,0ddh,086h,00ah,0ddh,077h,066h,0e3h	; 4340  2..#~W.......wf.
	defb 0cdh,08bh,020h,0e1h,0cdh,092h,004h,0ddh,0cbh,05ch,0feh,023h,07eh,0c3h,099h,005h	; 4350  .. ......\.#~...
	defb 00ah,018h,0feh,000h,01ch,073h,000h,00ch,001h,089h,0ffh,00ch,030h,034h,001h,011h	; 4360  .....s......04..
	defb 002h,015h,0ffh,000h,018h,004h,001h,014h,005h,07dh,003h,082h,003h,004h,003h,002h	; 4370  .........}......
	defb 001h,000h,0e6h,0b8h,087h,05ch,02eh,006h,078h,0cdh,0a7h,002h,0c8h,0ddh,0cbh,000h	; 4380  .....\..x.......
	defb 06eh,0c0h,0cfh,0feh,002h,028h,071h,0feh,008h,016h,008h,001h,04dh,084h,020h,026h	; 4390  n....(q.....M. &
	defb 016h,00ah,001h,03bh,060h,0ddh,0cbh,050h,06eh,028h,01bh,03ah,0bah,0e2h,0a7h,020h	; 43a0  ...;`..Pn(.:... 
	defb 015h,021h,031h,0e0h,0cbh,0eeh,0cdh,0cdh,028h,03eh,003h,032h,039h,0e0h,03eh,00ah	; 43b0  .!1.....(>.29.>.
	defb 032h,0c3h,0e2h,0c3h,0edh,024h,0ddh,07eh,01bh,0bah,020h,006h,0ddh,07eh,00ah,0b8h	; 43c0  2....$.~.. ..~..
	defb 038h,044h,0ddh,0cbh,000h,05eh,020h,030h,0ddh,07eh,00ah,0b8h,038h,02ah,0ddh,0cbh	; 43d0  8D...^ 0.~..8*..
	defb 000h,0deh,03ah,0d7h,0e2h,05fh,091h,0ddh,086h,006h,038h,02ah,0cfh,0feh,004h,020h	; 43e0  ..:.._....8*... 
	defb 010h,016h,000h,021h,035h,004h,019h,0ddh,07eh,010h,0beh,038h,019h,03eh,007h,018h	; 43f0  ...!5...~..8.>..
	defb 002h,03eh,009h,0ddh,096h,01bh,020h,00eh,0cdh,08bh,005h,0c8h,078h,0a7h,0f0h,0d6h	; 4400  .>.... .....x...
	defb 087h,03ch,032h,0d6h,0e2h,0c9h,0e7h,0cbh,05fh,0c8h,02bh,02bh,0cbh,0deh,03eh,008h	; 4410  .<2....._.++..>.
	defb 032h,0feh,0e2h,0e7h,0cbh,09eh,021h,036h,0e0h,0ddh,0cbh,000h,076h,028h,003h,0cbh	; 4420  2.....!6....v(..
	defb 0eeh,0c8h,0cbh,0e6h,0c9h,046h,052h,05ah,062h,067h,06ah,07fh,0cdh,0bah,028h,0c8h	; 4430  .....FRZbgj...(.
	defb 0cdh,0aeh,028h,0cbh,0deh,001h,008h,000h,021h,0a4h,004h,0cfh,0feh,004h,028h,017h	; 4440  ..(.....!.....(.
	defb 009h,0edh,05bh,0d1h,0e2h,07ah,0feh,003h,038h,003h,011h,000h,003h,0ddh,073h,007h	; 4450  ..[..z..8.....s.
	defb 0ddh,072h,008h,0ddh,0cbh,01fh,0ceh,0ddh,07eh,01bh,032h,096h,0e2h,07eh,032h,0c2h	; 4460  .r......~.2..~2.
	defb 0e2h,023h,07eh,0ddh,077h,001h,0cdh,092h,004h,023h,05eh,023h,056h,0ddh,073h,003h	; 4470  .#~.w....#^#V.s.
	defb 0ddh,072h,004h,023h,05eh,023h,056h,0ebh,011h,0c4h,0e2h,001h,005h,000h,0edh,0b0h	; 4480  .r.#^#V.........
	defb 018h,00ch,023h,07eh,032h,0b1h,0e2h,023h,07eh,0a7h,03eh,00eh,020h,002h,03eh,006h	; 4490  ..#~2..#~.>. .>.
	defb 032h,039h,0e0h,0c9h,0b0h,00dh,039h,000h,060h,0feh,0b9h,004h,028h,00dh,032h,000h	; 44a0  29....9.`...(.2.
	defb 0bbh,0feh,0b4h,004h,003h,0beh,004h,0c4h,004h,003h,0c1h,004h,0c7h,004h,005h,004h	; 44b0  ................
	defb 003h,088h,087h,006h,019h,00ch,004h,038h,028h,010h,021h,046h,0e0h,00eh,000h,0ddh	; 44c0  .......8(.!F....
	defb 021h,080h,0e1h,0cdh,0e4h,004h,021h,047h,0e0h,00eh,000h,0ddh,021h,0f0h,0e1h,0cdh	; 44d0  !.....!G....!...
	defb 0f2h,016h,028h,02ah,0ddh,0cbh,05eh,07eh,0c8h,0ddh,07eh,05dh,0ddh,096h,00ah,0feh	; 44e0  ..(*..^~..~]....
	defb 018h,030h,016h,0ddh,0cbh,05eh,056h,0c0h,0ddh,07eh,01bh,0feh,00bh,0c8h,0ddh,0cbh	; 44f0  .0...^V..~......
	defb 05eh,0d6h,036h,028h,0ddh,0cbh,05eh,0deh,0c9h,0ddh,0cbh,05eh,096h,0c9h,0ddh,07eh	; 4500  ^.6(..^....^...~
	defb 05dh,0ddh,096h,00ah,0feh,028h,0d0h,03eh,00bh,0ddh,0beh,01bh,0c8h,0c3h,099h,005h	; 4510  ]....(.>........
	defb 03ah,048h,0e0h,0a7h,020h,00bh,0cdh,0d5h,028h,028h,006h,021h,046h,0e0h,0cdh,03dh	; 4520  :H.. ...((.!F..=
	defb 005h,03ah,049h,0e0h,0a7h,0c0h,0cdh,0f3h,028h,0c8h,021h,047h,0e0h,036h,005h,023h	; 4530  .:I.....(.!G.6.#
	defb 023h,036h,03ch,03eh,00bh,0c3h,099h,005h,0e7h,0cbh,066h,0c8h,0cbh,0d6h,0c9h,0cdh	; 4540  #6<>......f.....
	defb 0edh,016h,030h,007h,0cdh,0d5h,028h,028h,0efh,018h,005h,0cdh,0f3h,028h,028h,0e8h	; 4550  ..0...((.....((.
	defb 0cdh,0b2h,028h,0cbh,0f6h,03ah,0bah,0e2h,0a7h,028h,009h,0feh,009h,0d8h,0cbh,056h	; 4560  ..(..:...(.....V
	defb 0c8h,0cbh,0eeh,0c9h,021h,039h,0e0h,0cbh,0ceh,0cbh,07eh,0c0h,0cbh,0feh,021h,031h	; 4570  ....!9....~...!1
	defb 0e0h,0cbh,0f6h,03eh,017h,032h,096h,0e2h,0c3h,099h,005h,03ah,096h,0e2h,047h,0e6h	; 4580  ...>.2.....:..G.
	defb 07fh,0ddh,0beh,01dh,0c8h,0ddh,0cbh,01fh,08eh,0ddh,0cbh,01fh,0c6h,0ddh,077h,01dh	; 4590  ..............w.
	defb 0ddh,0cbh,01fh,0eeh,0ddh,036h,01eh,000h,0c9h,021h,031h,0e0h,0cbh,0d6h,021h,0b3h	; 45a0  .....6...!1...!.
	defb 0e2h,034h,07eh,0feh,004h,0c8h,0feh,003h,03eh,03ch,020h,002h,03eh,01eh,032h,044h	; 45b0  .4~.....>< .>.2D
	defb 0e0h,0c0h,03eh,006h,032h,0feh,0e2h,0efh,046h,018h,030h,0dfh,017h,0d0h,0efh,046h	; 45c0  ..>.2...F.0....F
	defb 020h,00fh,0cdh,0e6h,005h,0cdh,0f2h,016h,0c8h,03ah,0c2h,0e3h,0e6h,00fh,0c8h,018h	; 45d0   ........:......
	defb 00bh,0cdh,0edh,016h,030h,0f3h,03ah,0c1h,0e3h,0e6h,00fh,0c8h,011h,010h,051h,0cdh	; 45e0  ....0.:.......Q.
	defb 0edh,016h,038h,002h,011h,020h,029h,0cbh,078h,020h,003h,011h,030h,079h,0dfh,0e6h	; 45f0  ..8.. ).x ..0y..
	defb 07fh,0b2h,077h,03eh,00ah,032h,090h,0e1h,032h,000h,0e2h,0cbh,070h,028h,002h,0cbh	; 4600  ..w>.2..2...p(..
	defb 0ceh,021h,02eh,0e0h,0cbh,0eeh,0cbh,050h,020h,003h,023h,0cbh,0c6h,021h,038h,0e0h	; 4610  .!.....P .#..!8.
	defb 07eh,0b3h,077h,0cbh,078h,020h,009h,03eh,001h,032h,043h,0e0h,0cbh,0f6h,0cbh,0feh	; 4620  ~.w.x .>.2C.....
	defb 0cbh,060h,028h,003h,0e7h,0cbh,0f6h,0c5h,021h,05bh,006h,0f7h,0c1h,0f5h,0ddh,021h	; 4630  .`(.....![.....!
	defb 080h,0e1h,0cdh,066h,006h,0f1h,0ddh,021h,0f0h,0e1h,0cdh,066h,006h,03ah,0b2h,0e2h	; 4640  ...f...!...f.:..
	defb 01fh,0f5h,0dch,0f8h,026h,0f1h,01fh,0dch,0f1h,026h,0c9h,001h,001h,001h,00dh,001h	; 4650  ....&....&......
	defb 001h,001h,010h,016h,013h,001h,0cbh,060h,020h,004h,0ddh,0cbh,000h,08eh,0c3h,099h	; 4660  .......` .......
	defb 005h,03ah,0c0h,0e3h,01fh,038h,019h,03eh,004h,0cdh,056h,00fh,0cdh,066h,01fh,0cdh	; 4670  .:...8.>..V..f..
	defb 05ch,008h,0cdh,03fh,00ch,0cdh,035h,01fh,0cdh,062h,002h,0cdh,0a7h,001h,018h,020h	; 4680  \..?..5..b..... 
	defb 03eh,0ffh,0cdh,056h,00fh,0cdh,066h,01fh,0cdh,05ch,008h,0cdh,03fh,00ch,0cdh,035h	; 4690  >..V..f..\..?..5
	defb 01fh,0cdh,0fdh,008h,0cdh,018h,00ah,0cdh,05eh,014h,0cdh,0efh,00eh,0cdh,0ddh,006h	; 46a0  ........^.......
	defb 0cdh,09bh,00ah,0cdh,0c2h,009h,0cdh,0e6h,01fh,0cdh,002h,007h,0cdh,0fah,017h,0cdh	; 46b0  ................
	defb 0c8h,020h,0cdh,093h,021h,0cdh,011h,00bh,0dfh,0e6h,07ch,028h,004h,021h,0afh,0e2h	; 46c0  . ..!.....|(.!..
	defb 034h,0cdh,07dh,00ch,0cdh,061h,007h,0cdh,088h,017h,0c3h,031h,012h,0efh,0c0h,0cdh	; 46d0  4.}..a.....1....
	defb 0f2h,016h,0c0h,021h,0ffh,023h,0f7h,04fh,03ah,000h,0e2h,0a7h,0c8h,047h,021h,0b8h	; 46e0  ...!.#.O:....G!.
	defb 0e2h,07eh,0b9h,030h,003h,0c6h,004h,077h,0b8h,0d8h,021h,0c2h,0e3h,07eh,0eeh,004h	; 46f0  .~.0...w..!..~..
	defb 077h,0c9h,021h,039h,0e0h,0cbh,046h,0c0h,011h,0b1h,0e2h,01ah,0a7h,020h,005h,0cbh	; 4700  w.!9..F...... ..
	defb 05eh,0c8h,0cbh,09eh,03dh,012h,020h,004h,0cbh,05eh,028h,01bh,0cbh,056h,0c8h,03ah	; 4710  ^...=. ..^(..V.:
	defb 0c4h,0e2h,0a7h,0c8h,04fh,006h,000h,02ah,0c7h,0e2h,01ah,0edh,0b1h,0c0h,02ah,0c5h	; 4720  ....O..*......*.
	defb 0e2h,009h,07eh,032h,096h,0e2h,0c9h,0dfh,0cbh,096h,02bh,0cbh,0c6h,021h,02eh,0e0h	; 4730  ..~2......+..!..
	defb 0cbh,0aeh,021h,080h,0e1h,0cbh,0eeh,021h,0f0h,0e1h,0cbh,0eeh,0efh,0cbh,05eh,0c8h	; 4740  ..!....!......^.
	defb 03eh,005h,032h,0feh,0e2h,0c9h,0d7h,0ebh,0ddh,06eh,012h,0ddh,066h,013h,0edh,052h	; 4750  >.2......n..f..R
	defb 0c9h,021h,038h,0e0h,0cbh,06eh,028h,032h,0cbh,04eh,020h,02eh,0e5h,021h,09dh,0e2h	; 4760  .!8..n(2.N ..!..
	defb 03ah,0c2h,0e3h,057h,03ah,047h,0e0h,0cdh,0c9h,007h,0ddh,021h,0f0h,0e1h,0cdh,0d8h	; 4770  :..W:G.....!....
	defb 007h,021h,013h,0e1h,011h,035h,03dh,0cdh,015h,008h,0efh,021h,092h,01ah,028h,003h	; 4780  .!...5=....!..(.
	defb 021h,083h,01ah,009h,022h,099h,0e2h,0e1h,0cbh,0ceh,0cbh,066h,0c8h,0cbh,046h,0c0h	; 4790  !..."......f..F.
	defb 0e5h,021h,09bh,0e2h,03ah,0c1h,0e3h,057h,03ah,046h,0e0h,0cdh,0c9h,007h,0ddh,021h	; 47a0  .!..:..W:F.....!
	defb 080h,0e1h,0cdh,0d8h,007h,021h,010h,0e1h,011h,02dh,035h,0cdh,015h,008h,021h,083h	; 47b0  .....!...-5...!.
	defb 01ah,009h,022h,097h,0e2h,0e1h,0cbh,0c6h,0c9h,0a7h,020h,00ah,07ah,0e6h,00ch,05eh	; 47c0  .."....... .z..^
	defb 077h,023h,0bbh,0c8h,0a7h,0c9h,0afh,0c9h,0ddh,046h,010h,028h,019h,03eh,087h,090h	; 47d0  w#.......F.(.>..
	defb 01fh,01fh,01fh,0e6h,01fh,0feh,00ah,038h,002h,03eh,00ah,080h,0feh,07fh,038h,002h	; 47e0  .......8.>....8.
	defb 03eh,07eh,0ddh,077h,010h,0c9h,078h,0feh,00ah,0d8h,03ah,039h,0e0h,017h,03eh,0ffh	; 47f0  >~.w..x...:9..>.
	defb 030h,001h,087h,0ddh,0cbh,000h,066h,028h,0e2h,035h,0f2h,011h,008h,036h,006h,0c3h	; 4800  0.....f(.5...6..
	defb 0ebh,007h,0afh,018h,0d6h,047h,0cbh,038h,0cbh,038h,090h,047h,00fh,00fh,00fh,0e6h	; 4810  .....G.8.8.G....
	defb 01fh,03ch,04fh,00dh,036h,02bh,028h,001h,072h,023h,078h,0e6h,007h,036h,02dh,028h	; 4820  .<O.6+(.r#x..6-(
	defb 002h,083h,077h,006h,000h,023h,079h,0feh,00bh,036h,02dh,0d8h,036h,02ch,0c9h,0cbh	; 4830  ..w..#y..6-.6,..
	defb 08eh,021h,04ah,0e1h,018h,005h,0cbh,086h,021h,032h,0e1h,006h,004h,0c5h,05eh,023h	; 4840  .!J.....!2....^#
	defb 056h,023h,001h,004h,000h,0cdh,07ah,02ah,0c1h,010h,0f2h,0c9h,021h,030h,0e0h,07eh	; 4850  V#....z*....!0.~
	defb 0e6h,07fh,0c8h,011h,05ch,008h,0d5h,01fh,038h,0dch,01fh,038h,0d2h,01fh,038h,04bh	; 4860  ....\...8..8..8K
	defb 01fh,038h,060h,01fh,038h,031h,01fh,038h,011h,0cbh,0b6h,0cbh,07eh,0c0h,0cbh,0feh	; 4870  .8`.81.8....~...
	defb 011h,018h,003h,021h,024h,018h,0afh,0c3h,06ah,02ah,0cbh,0aeh,011h,000h,00eh,0cdh	; 4880  ...!$...j*......
	defb 0eeh,008h,011h,000h,016h,0cdh,0eeh,008h,011h,000h,02eh,0cdh,0a1h,008h,011h,000h	; 4890  ................
	defb 036h,021h,0adh,039h,0c3h,06ch,023h,0cbh,0a6h,011h,0a3h,019h,0cdh,0b2h,008h,011h	; 48a0  6!.9.l#.........
	defb 085h,019h,021h,0d3h,0e2h,001h,003h,000h,0c3h,07ah,02ah,0cbh,096h,021h,04dh,0e1h	; 48b0  ..!......z*..!M.
	defb 0d9h,02ah,090h,0e2h,001h,007h,003h,0e5h,0c5h,0cdh,087h,02ah,021h,0fah,008h,0d9h	; 48c0  .*.........*!...
	defb 0c1h,018h,018h,0cbh,09eh,021h,032h,0e1h,0d9h,02ah,092h,0e2h,001h,003h,009h,0e5h	; 48d0  .....!2..*......
	defb 0c5h,0cdh,087h,02ah,021h,0f5h,008h,0d9h,0c1h,006h,006h,0c3h,06fh,00ch,048h,0cdh	; 48e0  ...*!.......o.H.
	defb 05eh,02ah,0c3h,064h,02ah,000h,000h,000h,000h,006h,026h,026h,026h,021h,036h,0e0h	; 48f0  ^*.d*.....&&&!6.
	defb 07eh,0a7h,0c8h,006h,000h,017h,038h,039h,017h,038h,04fh,017h,038h,06ah,017h,038h	; 4900  ~.....89.8O.8j.8
	defb 06bh,017h,038h,06fh,017h,038h,01dh,017h,038h,00bh,0cbh,086h,021h,0b5h,011h,0d9h	; 4910  k.8o.8..8...!...
	defb 001h,017h,002h,018h,009h,0cbh,08eh,021h,099h,011h,0d9h,001h,00eh,002h,021h,0a2h	; 4920  .......!......!.
	defb 01ah,0c3h,087h,02ah,0cbh,096h,021h,08bh,011h,011h,094h,01ah,00eh,007h,0c3h,07ah	; 4930  ...*..!........z
	defb 02ah,0cbh,0beh,02ah,0c0h,0e2h,0e5h,0cdh,087h,009h,011h,060h,03eh,0cdh,071h,009h	; 4940  *..*.......`>.q.
	defb 0e1h,07dh,0cdh,095h,009h,011h,040h,03eh,018h,017h,0cbh,0b6h,02ah,0beh,0e2h,0e5h	; 4950  .}....@>....*...
	defb 0cdh,087h,009h,011h,020h,03eh,0cdh,071h,009h,0e1h,07dh,0cdh,095h,009h,011h,000h	; 4960  .... >.q..}.....
	defb 03eh,021h,038h,0e3h,00eh,020h,018h,0c6h,0cbh,0aeh,018h,002h,0cbh,0a6h,021h,092h	; 4970  >!8.. ........!.
	defb 011h,018h,0b6h,0cbh,09eh,018h,0afh,0afh,0edh,047h,07ch,021h,038h,0e3h,001h,000h	; 4980  .........G|!8...
	defb 020h,071h,023h,010h,0fch,0f5h,01fh,011h,040h,0e3h,0cdh,0a4h,009h,0f1h,017h,017h	; 4990   q#.....@.......
	defb 017h,011h,050h,0e3h,0e6h,078h,04fh,020h,004h,0edh,057h,0a7h,0c8h,0edh,047h,021h	; 49a0  ..P..xO ..W...G!
	defb 0cch,039h,009h,00eh,008h,0edh,0b0h,0c9h,03ah,0cfh,0e2h,00fh,00fh,00fh,00fh,0e6h	; 49b0  .9......:.......
	defb 00fh,0c9h,03ah,038h,0e0h,0e6h,0c0h,0c8h,021h,0cfh,0e2h,07eh,0c6h,01ah,0feh,09fh	; 49c0  ..:8....!..~....
	defb 038h,001h,0afh,077h,03ah,038h,0e0h,017h,030h,009h,0cdh,0b8h,009h,0c6h,01ah,04fh	; 49d0  8..w:8..0......O
	defb 0cdh,0f7h,009h,03ah,038h,0e0h,0cbh,077h,0c8h,0cdh,0b8h,009h,0c6h,01ah,04fh,011h	; 49e0  ...:8..w......O.
	defb 0c8h,01ah,006h,001h,0c3h,05eh,02ah,0efh,020h,0f5h,011h,0d8h,01ah,018h,0f3h,0cbh	; 49f0  .....^*. .......
	defb 0aeh,0efh,021h,028h,0e1h,020h,00ah,011h,0dbh,01ah,018h,008h,0cbh,0a6h,021h,024h	; 4a00  ..!(. ........!$
	defb 0e1h,011h,0cbh,01ah,00eh,004h,018h,04dh,021h,037h,0e0h,07eh,0a7h,0c8h,006h,000h	; 4a10  .......M!7.~....
	defb 017h,038h,045h,017h,038h,04bh,017h,038h,0d6h,017h,038h,0e0h,04fh,03ah,030h,0e0h	; 4a20  .8E.8K.8..8.O:0.
	defb 0cbh,077h,0c0h,079h,017h,038h,047h,017h,038h,016h,017h,038h,007h,0cbh,086h,011h	; 4a30  .w.y.8G.8..8....
	defb 0a6h,01ah,018h,005h,0cbh,08eh,011h,0b6h,01ah,021h,0e3h,011h,00eh,006h,018h,015h	; 4a40  .........!......
	defb 0cbh,096h,021h,00eh,011h,011h,047h,018h,00eh,002h,0cdh,07ah,02ah,021h,0e0h,0e2h	; 4a50  ..!...G....z*!..
	defb 011h,049h,018h,00eh,006h,0c3h,07ah,02ah,0cbh,0beh,00eh,01ah,0cdh,0f7h,009h,018h	; 4a60  .I....z*........
	defb 007h,0cbh,0b6h,00eh,01ah,0cdh,0efh,009h,001h,000h,007h,0c3h,063h,02ah,0e5h,0cbh	; 4a70  ............c*..
	defb 09eh,021h,010h,011h,011h,052h,018h,00eh,002h,0cdh,07ah,02ah,021h,0e6h,0e2h,011h	; 4a80  .!...R....z*!...
	defb 054h,018h,0cdh,063h,00ah,0e1h,0cbh,046h,0c8h,018h,0b5h,021h,038h,0e0h,07eh,0e6h	; 4a90  T..c...F...!8.~.
	defb 00fh,0c8h,011h,09bh,00ah,0d5h,01fh,038h,032h,01fh,038h,024h,01fh,038h,00dh,0cbh	; 4aa0  .......82.8$.8..
	defb 09eh,0efh,021h,01dh,0e1h,020h,00ah,011h,0d1h,01ah,018h,008h,0cbh,096h,021h,016h	; 4ab0  ..!.. ........!.
	defb 0e1h,011h,0c1h,01ah,001h,007h,000h,03ah,034h,0e0h,017h,030h,001h,01ch,018h,017h	; 4ac0  .......:4..0....
	defb 0cbh,08eh,021h,013h,0e1h,0edh,05bh,099h,0e2h,018h,009h,0cbh,086h,021h,010h,0e1h	; 4ad0  ..!...[......!..
	defb 0edh,05bh,097h,0e2h,001h,003h,000h,0c3h,07ah,02ah,0ddh,0cbh,05eh,0e6h,0ddh,07eh	; 4ae0  .[......z*..^..~
	defb 05ch,0c6h,010h,0ddh,077h,05ch,0cdh,0feh,00ah,0ddh,0cbh,05eh,0f6h,0c9h,0ddh,0cbh	; 4af0  \...w\.....^....
	defb 05eh,08eh,0ddh,0e5h,0e1h,011h,061h,000h,019h,001h,09bh,00ch,071h,023h,010h,0fch	; 4b00  ^.....a.....q#..
	defb 0c9h,0efh,0cbh,05eh,0c2h,012h,016h,0ddh,021h,080h,0e1h,0cdh,022h,00bh,0ddh,021h	; 4b10  ...^....!..."..!
	defb 0f0h,0e1h,0ddh,07eh,05eh,04fh,0e6h,0c0h,0feh,080h,0c0h,079h,0e6h,018h,0e2h,0eah	; 4b20  ...~^O.....y....
	defb 00ah,0cbh,061h,028h,004h,0ddh,0cbh,05eh,0eeh,0cbh,049h,020h,0c1h,0cdh,00ah,017h	; 4b30  ..a(...^..I ....
	defb 015h,0c8h,07bh,014h,053h,0f5h,008h,0f1h,028h,009h,0feh,0dch,030h,01eh,0ddh,036h	; 4b40  ..{.S...(...0..6
	defb 05eh,000h,0c9h,0ddh,073h,05dh,0ddh,06eh,05ch,026h,000h,029h,029h,001h,000h,018h	; 4b50  ^...s].n\&.))...
	defb 009h,01eh,0e8h,0cdh,0d0h,00bh,0ddh,075h,05fh,0ddh,074h,060h,0ddh,0cbh,05eh,066h	; 4b60  .......u_.t`..^f
	defb 01eh,00ah,020h,002h,01eh,00ch,0cdh,0ddh,00bh,0d9h,0ddh,0e5h,0e1h,0ddh,0cbh,05eh	; 4b70  .. ............^
	defb 066h,020h,018h,011h,013h,00ch,001h,004h,002h,0cdh,0b9h,00bh,001h,063h,000h,009h	; 4b80  f ...........c..
	defb 006h,002h,0cdh,009h,00ch,03eh,004h,006h,003h,018h,016h,011h,02bh,00ch,001h,002h	; 4b90  .....>......+...
	defb 004h,0cdh,0b9h,00bh,001h,065h,000h,009h,006h,004h,0cdh,009h,00ch,03eh,002h,006h	; 4ba0  .....e.......>..
	defb 005h,0cdh,0ebh,00bh,0ddh,0cbh,05eh,0f6h,0c9h,008h,0c8h,02fh,01fh,01fh,01fh,0e6h	; 4bb0  ......^..../....
	defb 01fh,0b8h,038h,001h,078h,0ebh,006h,000h,009h,03dh,0f2h,0c8h,00bh,0ebh,0afh,0c9h	; 4bc0  ..8.x....=......
	defb 07ah,0bbh,038h,001h,07bh,01fh,01fh,01fh,0e6h,01fh,085h,06fh,0c9h,07ah,01fh,0e6h	; 4bd0  z.8.{......o.z..
	defb 003h,03ch,047h,07bh,0edh,044h,083h,010h,0fdh,04fh,0c9h,0edh,047h,079h,048h,006h	; 4be0  .<G{.D...O..GyH.
	defb 000h,0d9h,047h,0d9h,0e5h,0edh,057h,008h,01ah,013h,0d9h,081h,0d9h,077h,009h,008h	; 4bf0  ..G...W......w..
	defb 03dh,020h,0f4h,0e1h,023h,0d9h,010h,0ebh,0c9h,00eh,001h,0c6h,008h,0d8h,02bh,00ch	; 4c00  = ..#.........+.
	defb 010h,0f9h,0c9h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,09bh	; 4c10  ................
	defb 09bh,09bh,09bh,09bh,09bh,09bh,09bh,09bh,09bh,09bh,09bh,0c8h,0c9h,0cah,0cbh,0cch	; 4c20  ................
	defb 0cdh,0ceh,0cfh,0d0h,0d1h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0efh	; 4c30  ................
	defb 0cbh,05eh,0c2h,0d0h,016h,021h,0deh,0e1h,0cdh,04eh,00ch,021h,04eh,0e2h,0cbh,076h	; 4c40  .^...!...N.!N..v
	defb 0c8h,0cbh,0b6h,0cbh,06eh,023h,05eh,023h,056h,023h,0d5h,0d9h,0e1h,001h,003h,004h	; 4c50  ....n#^#V#......
	defb 028h,003h,001h,005h,002h,0e5h,0c5h,0cdh,087h,02ah,021h,01fh,00ch,0d9h,0c1h,0e1h	; 4c60  (........*!.....
	defb 07dh,081h,05fh,0adh,0e6h,020h,0c0h,06bh,00eh,001h,0c3h,087h,02ah,0cdh,0a9h,029h	; 4c70  }._.. .k....*..)
	defb 0ddh,0cbh,050h,046h,0c8h,03ah,030h,0e0h,0cbh,05fh,0c0h,0cdh,00ah,017h,015h,0c8h	; 4c80  ..PF.:0.._......
	defb 0cfh,0feh,004h,001h,004h,080h,028h,003h,001h,002h,070h,07bh,057h,0b8h,0f5h,030h	; 4c90  ......(...p{W..0
	defb 00ch,079h,032h,0c3h,0e2h,0cdh,0a1h,027h,050h,0ddh,036h,050h,026h,0ddh,072h,052h	; 4ca0  .y2....'P.6P&.rR
	defb 01eh,01bh,0cdh,0ddh,00bh,021h,040h,019h,01eh,0e8h,0cdh,0d0h,00bh,022h,092h,0e2h	; 4cb0  .....!@......"..
	defb 07ah,0d9h,021h,034h,0e1h,006h,002h,0cdh,009h,00ch,03eh,009h,006h,003h,011h,0e1h	; 4cc0  z.!4......>.....
	defb 00ch,0cdh,0ebh,00bh,0cdh,0eeh,012h,021h,030h,0e0h,0cbh,0deh,0f1h,0d0h,0cbh,0eeh	; 4cd0  .......!0.......
	defb 0c9h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0a1h,0a2h	; 4ce0  ................
	defb 0a3h,0a4h,0a5h,0a6h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh,021h,000h,00dh,0c3h	; 4cf0  ............!...
	defb 03ah,013h,0f1h,016h,0f1h,016h,0f9h,015h,0f0h,00dh,0f1h,016h,016h,00dh,0f4h,015h	; 4d00  :...............
	defb 04ah,013h,095h,00dh,0f1h,016h,011h,0c0h,00ch,0cdh,01fh,00dh,011h,0c0h,014h,0cdh	; 4d10  J...............
	defb 0beh,02ah,0cdh,002h,015h,021h,02fh,03bh,0cdh,080h,023h,0e5h,006h,003h,0d9h,0cdh	; 4d20  .*...!/;..#.....
	defb 054h,00dh,0cdh,07bh,00dh,0d9h,010h,0f6h,0d9h,0cdh,054h,00dh,0cdh,002h,015h,0e1h	; 4d30  T..{......T.....
	defb 0cdh,080h,023h,006h,003h,0d9h,0cdh,050h,00dh,0cdh,059h,00dh,0d9h,010h,0f6h,0d9h	; 4d40  ..#....P..Y.....
	defb 006h,050h,018h,002h,006h,060h,0c3h,0c7h,02ah,0cdh,05ch,00dh,0ddh,021h,050h,0e0h	; 4d50  .P...`..*.\..!P.
	defb 006h,010h,0ddh,0cbh,000h,03eh,0ddh,0cbh,010h,01eh,0ddh,0cbh,020h,01eh,0ddh,0cbh	; 4d60  .....>...... ...
	defb 030h,01eh,0ddh,0cbh,040h,01eh,0ddh,023h,010h,0e8h,0c9h,0cdh,07eh,00dh,0ddh,021h	; 4d70  0...@..#....~..!
	defb 050h,0e0h,006h,020h,0ddh,0cbh,000h,03eh,0ddh,0cbh,020h,01eh,0ddh,0cbh,040h,01eh	; 4d80  P.. ...>.. ...@.
	defb 0ddh,023h,010h,0f0h,0c9h,021h,0b8h,00dh,011h,0d3h,0e2h,00eh,003h,0edh,0b0h,021h	; 4d90  .#...!.........!
	defb 030h,0e0h,0cbh,0e6h,021h,0bbh,00dh,0e5h,011h,0ddh,00bh,0cdh,0b2h,00dh,0e1h,011h	; 4da0  0...!...........
	defb 060h,03fh,0cdh,0beh,02ah,0c3h,0b4h,01fh,07eh,07dh,07fh,00bh,045h,003h,00eh,038h	; 4db0  `?..*...~}..E..8
	defb 0e0h,080h,007h,045h,003h,00eh,038h,0e0h,080h,00eh,043h,00fh,0fch,0c0h,00bh,043h	; 4dc0  ...E..8...C....C
	defb 00fh,0fch,0c0h,009h,081h,00fh,081h,013h,043h,0f0h,03fh,003h,00fh,043h,0f0h,03fh	; 4dd0  ........C.?..C.?
	defb 003h,00ah,045h,0c0h,070h,01ch,007h,001h,00fh,045h,0c0h,070h,01ch,007h,001h,000h	; 4de0  ..E.p....E.p....
	defb 021h,032h,0e1h,001h,000h,00ch,0cdh,00ch,00bh,001h,006h,003h,0cdh,00ch,00bh,001h	; 4df0  !2..............
	defb 026h,00ch,0cdh,00ch,00bh,021h,0a0h,039h,011h,0a0h,02ch,001h,0a0h,034h,0cdh,0d3h	; 4e00  &....!.9..,..4..
	defb 00eh,011h,0c0h,02ch,006h,00ch,0c5h,0d5h,021h,0e7h,00eh,001h,008h,000h,0cdh,07ah	; 4e10  ...,....!......z
	defb 02ah,0d1h,021h,048h,000h,019h,0ebh,0c1h,010h,0ech,0cdh,091h,012h,011h,0a0h,00ch	; 4e20  *.!H............
	defb 0cdh,036h,00eh,011h,0a0h,014h,0cdh,0beh,02ah,006h,0d8h,0cdh,002h,015h,021h,024h	; 4e30  .6......*.....!$
	defb 03ah,011h,080h,0e0h,0cdh,083h,023h,011h,0c8h,0e0h,0cdh,083h,023h,011h,010h,0e1h	; 4e40  :.....#.....#...
	defb 0cdh,083h,023h,021h,0c2h,039h,011h,050h,0e0h,0cdh,0bfh,00eh,0d5h,00eh,00ah,0edh	; 4e50  ..#!.9.P........
	defb 0b0h,021h,0bah,039h,011h,0a0h,0e0h,0cdh,0bfh,00eh,0d5h,00eh,010h,0edh,0b0h,0e1h	; 4e60  .!.9............
	defb 00eh,006h,009h,0cfh,0feh,004h,028h,002h,006h,010h,03ah,0d7h,0e2h,080h,0c6h,017h	; 4e70  ......(...:.....
	defb 0f5h,047h,07eh,0f6h,01ch,077h,023h,010h,0f9h,0c1h,0d1h,01bh,01bh,01ah,0f6h,0e0h	; 4e80  .G~..w#.........
	defb 012h,013h,010h,0f9h,006h,003h,0d9h,0cdh,0a0h,00eh,0cdh,0a5h,00eh,0d9h,010h,0f6h	; 4e90  ................
	defb 006h,0d8h,0c3h,0c7h,02ah,0cdh,0a8h,00eh,006h,048h,0ddh,021h,098h,0e0h,0ddh,0cbh	; 4ea0  ....*....H.!....
	defb 0b8h,03eh,0ddh,0cbh,000h,01eh,0ddh,0cbh,048h,01eh,0ddh,023h,010h,0f0h,0c9h,0cfh	; 4eb0  .>......H..#....
	defb 0d6h,008h,00eh,00eh,020h,001h,04fh,03ah,0d7h,0e2h,0d6h,00eh,091h,02fh,04fh,0ebh	; 4ec0  .... .O:...../O.
	defb 009h,0ebh,0c9h,0c5h,0cdh,0d8h,00eh,0d1h,0cdh,0beh,02ah,006h,004h,0c5h,0e5h,0cdh	; 4ed0  ..........*.....
	defb 06fh,023h,0e1h,0c1h,010h,0f7h,0c9h,0ach,0ach,0ach,0ach,0ach,0ach,0afh,0afh,03ah	; 4ee0  o#.............:
	defb 02fh,0e0h,017h,0d0h,021h,0b5h,0e2h,035h,07eh,020h,002h,036h,078h,047h,0e6h,003h	; 4ef0  /...!..5~ .6xG..
	defb 0c0h,078h,00fh,00fh,0e6h,01fh,0feh,00fh,0d0h,0feh,009h,038h,002h,03eh,008h,011h	; 4f00  .x.........8.>..
	defb 0f0h,011h,021h,06bh,03bh,0cdh,033h,00fh,011h,0a0h,03eh,021h,04dh,00fh,0cdh,033h	; 4f10  ..!k;.3...>!M..3
	defb 00fh,011h,0f8h,031h,021h,03fh,00fh,0cdh,033h,00fh,0cdh,02dh,00fh,021h,03fh,00fh	; 4f20  ...1!?..3..-.!?.
	defb 0c3h,0b4h,01fh,0f5h,083h,05fh,07ah,0ceh,000h,057h,0cdh,0b2h,00dh,0f1h,0c9h,0c8h	; 4f30  ....._z..W......
	defb 0f1h,048h,011h,0f8h,0f8h,0fbh,0fbh,0f3h,0f3h,0f5h,0c8h,0f1h,000h,003h,041h,010h	; 4f40  .H............A.
	defb 002h,042h,078h,0f8h,016h,000h,021h,02fh,0e0h,0cbh,046h,0c8h,0cbh,076h,0c8h,0a6h	; 4f50  .Bx...!/..F..v..
	defb 0c8h,0cbh,0d6h,0cbh,04eh,0c8h,0cbh,096h,0cbh,0b6h,0cbh,06eh,021h,0bbh,0e2h,028h	; 4f60  ....N......n!..(
	defb 001h,035h,035h,011h,000h,018h,021h,050h,0e0h,001h,098h,0c0h,0cdh,0beh,02ah,0edh	; 4f70  .55...!P......*.
	defb 0b3h,0c9h,021h,038h,024h,0f7h,0efh,077h,0cdh,0e8h,03ch,001h,026h,040h,011h,0c0h	; 4f80  ..!8$..w..<.&@..
	defb 018h,0cdh,05eh,02ah,011h,000h,019h,0afh,0cdh,064h,02ah,006h,0e0h,0cdh,064h,02ah	; 4f90  ..^*.....d*...d*
	defb 001h,02dh,020h,011h,0e0h,01ah,0cdh,05eh,02ah,021h,04bh,011h,011h,0e2h,01ah,00eh	; 4fa0  .- ....^*!K.....
	defb 008h,0cdh,07ah,02ah,021h,056h,010h,011h,078h,01bh,00eh,004h,0cdh,07ah,02ah,021h	; 4fb0  ..z*!V..x....z*!
	defb 0dfh,0e2h,0cbh,046h,020h,009h,0cdh,05ah,010h,011h,0c2h,01ah,0cdh,07ah,02ah,011h	; 4fc0  ...F ..Z.....z*.
	defb 0c0h,019h,0cdh,01bh,010h,011h,063h,01ah,001h,01bh,001h,0cdh,0feh,00fh,011h,038h	; 4fd0  ......c........8
	defb 031h,021h,04bh,010h,006h,004h,0cdh,03ch,010h,0efh,0c0h,011h,000h,019h,0cdh,01bh	; 4fe0  1!K....<........
	defb 010h,011h,072h,01ah,001h,01ch,001h,0cdh,0f2h,016h,020h,002h,00eh,003h,0cfh,0a7h	; 4ff0  ..r....... .....
	defb 0c8h,0c5h,0d5h,021h,02fh,011h,001h,00eh,000h,0cdh,07ah,02ah,0d1h,0ebh,00eh,01fh	; 5000  ...!/.....z*....
	defb 009h,0ebh,0c1h,0cdh,05eh,02ah,006h,00eh,0c3h,0cah,02ah,001h,006h,020h,0cdh,05eh	; 5010  ....^*....*.. .^
	defb 02ah,001h,026h,080h,0cdh,063h,02ah,001h,002h,020h,0c3h,063h,02ah,011h,000h,02fh	; 5020  *.&..c*.. .c*../
	defb 006h,008h,018h,005h,011h,0b0h,02ah,006h,003h,021h,04eh,010h,0cdh,0beh,02ah,0e5h	; 5030  ......*..!N...*.
	defb 0d9h,0e1h,006h,008h,0cdh,0cah,02ah,0d9h,010h,0f5h,0c9h,00fh,00fh,00fh,01ch,01ch	; 5040  ......*.........
	defb 01ch,01ch,01ch,01ch,01fh,01fh,0b7h,020h,0d4h,001h,021h,06bh,010h,0cfh,03ch,047h	; 5050  ....... ..!k..<G
	defb 07eh,023h,0a7h,0f2h,060h,010h,010h,0f8h,02fh,04fh,0c9h,0f6h,004h,005h,003h,001h	; 5060  ~#..`.../O......
	defb 014h,008h,00ch,00fh,00eh,0f6h,01bh,01ah,01ah,018h,000h,004h,001h,013h,008h,0f6h	; 5070  ................
	defb 00ch,00fh,00eh,007h,000h,00ah,015h,00dh,010h,0f7h,013h,008h,00fh,014h,000h,010h	; 5080  ................
	defb 015h,014h,0f6h,008h,009h,007h,008h,000h,00ah,015h,00dh,010h,0f6h,01eh,01ah,01ah	; 5090  ................
	defb 018h,000h,012h,001h,003h,005h,0f3h,01bh,01bh,01ah,018h,000h,008h,015h,012h,004h	; 50a0  ................
	defb 00ch,005h,013h,0f3h,004h,009h,013h,003h,015h,013h,000h,014h,008h,012h,00fh,017h	; 50b0  ................
	defb 0f5h,010h,00fh,00ch,005h,000h,016h,001h,015h,00ch,014h,0f2h,00ah,001h,016h,005h	; 50c0  ................
	defb 00ch,009h,00eh,000h,014h,008h,012h,00fh,017h,0f5h,01bh,01fh,01ah,01ah,018h,000h	; 50d0  ................
	defb 012h,001h,003h,005h,040h,046h,04ch,052h,040h,046h,04ch,041h,047h,04dh,053h,041h	; 50e0  ....@FLR@FLAGMSA
	defb 047h,04dh,042h,048h,04eh,054h,042h,048h,04eh,043h,049h,04fh,055h,043h,049h,04fh	; 50f0  GMBHNTBHNCIOUCIO
	defb 044h,04ah,050h,056h,044h,04ah,050h,045h,04bh,051h,057h,045h,04bh,051h,01bh,024h	; 5100  DJPVDJPEKQWEKQ.$
	defb 01ch,024h,007h,001h,00dh,005h,026h,00fh,016h,005h,012h,012h,005h,001h,004h,019h	; 5110  .$....&.........
	defb 026h,013h,005h,014h,026h,026h,026h,007h,00fh,026h,026h,026h,026h,026h,026h,028h	; 5120  &...&&&..&&&&&&(
	defb 029h,029h,027h,029h,027h,029h,027h,029h,027h,029h,027h,029h,02ah,02bh,02dh,02dh	; 5130  ))')')')')')*+--
	defb 02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02ch,040h,043h,046h,049h,04ch	; 5140  ----------,@CFIL
	defb 04fh,052h,055h,05bh,05ah,059h,05bh,05ah,059h,058h,057h,056h,05eh,05dh,05ch,056h	; 5150  ORU[ZY[ZYXWV^]\V
	defb 057h,058h,05ch,05dh,05eh,05ch,05dh,05eh,05ch,05dh,05eh,000h,000h,000h,000h,000h	; 5160  WX\]^\]^\]^.....
	defb 000h,006h,006h,006h,026h,026h,026h,006h,006h,006h,026h,026h,026h,026h,026h,026h	; 5170  ....&&&...&&&&&&
	defb 026h,026h,026h,001h,014h,014h,005h,00dh,010h,014h,000h,013h,003h,012h,001h,014h	; 5180  &&&.............
	defb 003h,008h,000h,00dh,009h,013h,013h,005h,004h,013h,005h,00ch,005h,003h,014h,000h	; 5190  ................
	defb 010h,00ch,001h,019h,005h,012h,013h,000h,010h,012h,005h,013h,013h,000h,01bh,000h	; 51a0  ................
	defb 00fh,012h,000h,01ch,000h,013h,005h,00ch,005h,003h,014h,000h,007h,001h,00dh,005h	; 51b0  ................
	defb 000h,00fh,012h,000h,010h,012h,001h,003h,014h,009h,003h,005h,010h,012h,005h,013h	; 51c0  ................
	defb 013h,000h,012h,005h,014h,015h,012h,00eh,000h,00fh,012h,000h,013h,005h,00ch,005h	; 51d0  ................
	defb 003h,014h,000h,013h,010h,012h,009h,00eh,014h,022h,0dch,0e2h,0efh,0c8h,021h,0deh	; 51e0  ........."....!.
	defb 0e2h,0cbh,046h,020h,00eh,046h,034h,03ah,02eh,0e0h,0e6h,005h,0eah,003h,012h,00eh	; 51f0  ..F .F4:........
	defb 01bh,018h,011h,046h,034h,0cdh,0f2h,016h,028h,0ebh,03ah,02eh,0e0h,0e6h,00ah,0eah	; 5200  ...F4...(.:.....
	defb 0f5h,011h,00eh,01ch,0c5h,011h,094h,01ah,021h,083h,011h,001h,008h,000h,0cdh,07ah	; 5210  ........!......z
	defb 02ah,0c1h,078h,0cbh,03fh,0c6h,01bh,0d3h,098h,006h,001h,011h,082h,01ah,0c3h,05eh	; 5220  *.x.?..........^
	defb 02ah,0ddh,021h,080h,0e1h,0dfh,0e6h,014h,0c4h,043h,012h,0ddh,021h,0f0h,0e1h,0dfh	; 5230  *.!......C..!...
	defb 0e6h,00ch,0c8h,0ddh,07eh,053h,0e6h,0c0h,0feh,080h,0c0h,0cdh,00ah,017h,021h,0ech	; 5240  ....~S........!.
	defb 0ffh,0cfh,0feh,009h,020h,003h,021h,004h,000h,019h,0ebh,07ah,03dh,0c8h,014h,07bh	; 5250  .... .!....z=..{
	defb 020h,00ch,0c6h,020h,030h,01ah,0ddh,0cbh,057h,0feh,0ddh,0cbh,05bh,0feh,0ddh,077h	; 5260   .. 0...W...[..w
	defb 055h,0c6h,010h,038h,017h,0ddh,077h,059h,0ddh,07eh,054h,0ddh,077h,058h,018h,00ch	; 5270  U..8..wY.~T.wX..
	defb 0ddh,0cbh,053h,0beh,03eh,0c0h,0ddh,077h,054h,0ddh,077h,058h,0ddh,0cbh,053h,0f6h	; 5280  ..S.>..wT.wX..S.
	defb 0c9h,021h,04dh,0e1h,001h,026h,015h,0cdh,00ch,00bh,021h,0b2h,039h,011h,0a0h,02bh	; 5290  .!M..&....!.9..+
	defb 001h,0a0h,033h,0cdh,0d3h,00eh,011h,0a0h,00bh,0cdh,0afh,012h,011h,0a0h,013h,0cdh	; 52a0  ..3.............
	defb 0beh,02ah,006h,0c0h,0cdh,002h,015h,021h,048h,03ah,0cdh,080h,023h,0cdh,083h,023h	; 52b0  .*.....!H:..#..#
	defb 006h,003h,0d9h,0cdh,0cch,012h,0cdh,0d1h,012h,0d9h,010h,0f6h,006h,040h,0c3h,0c7h	; 52c0  .............@..
	defb 02ah,0cdh,0d4h,012h,0ddh,021h,060h,0e0h,006h,018h,0ddh,07eh,000h,0a7h,028h,009h	; 52d0  *....!`....~..(.
	defb 037h,0ddh,0cbh,000h,01eh,0ddh,0cbh,018h,01eh,0ddh,023h,010h,0edh,0c9h,03ah,030h	; 52e0  7.........#...:0
	defb 0e0h,0cbh,057h,0c0h,0ddh,07eh,052h,0d6h,0e8h,0d0h,057h,01eh,008h,0cdh,0ddh,00bh	; 52f0  ..W..~R...W.....
	defb 021h,000h,01ah,01eh,0c8h,0cdh,0d0h,00bh,022h,090h,0e2h,07ah,0d9h,021h,053h,0e1h	; 5300  !......."..z.!S.
	defb 006h,006h,0cdh,009h,00ch,03eh,003h,006h,007h,011h,025h,013h,0cdh,0ebh,00bh,021h	; 5310  .....>....%....!
	defb 030h,0e0h,0cbh,0d6h,0c9h,074h,075h,076h,074h,075h,076h,074h,075h,076h,074h,075h	; 5320  0....tuvtuvtuvtu
	defb 076h,074h,075h,076h,077h,078h,076h,07ah,07bh,079h,0cfh,04fh,006h,000h,009h,009h	; 5330  vtuvwxvz{y.O....
	defb 07eh,023h,066h,06fh,0e9h,021h,09fh,013h,018h,01fh,0cdh,0f0h,00dh,0cdh,034h,010h	; 5340  ~#fo.!........4.
	defb 021h,031h,0e0h,0cbh,0feh,021h,0b5h,039h,0e5h,011h,0c8h,02ah,0cdh,06ch,023h,0e1h	; 5350  !1...!.9...*.l#.
	defb 011h,0c8h,032h,0cdh,06ch,023h,021h,0a4h,013h,0d9h,006h,020h,0cdh,002h,015h,011h	; 5360  ..2.l#!.... ....
	defb 050h,0e0h,0d9h,006h,003h,0e5h,0d9h,0e1h,001h,005h,000h,0edh,0b0h,0ebh,00eh,007h	; 5370  P...............
	defb 009h,0ebh,0d9h,010h,0f0h,011h,0b0h,00ah,0cdh,08eh,013h,011h,0b0h,012h,0cdh,0beh	; 5380  ................
	defb 02ah,0cdh,097h,013h,0cdh,097h,013h,021h,054h,0e0h,006h,018h,0c3h,0cah,02ah,0c0h	; 5390  *......!T.....*.
	defb 070h,01ch,007h,001h,003h,00eh,038h,0e0h,080h,0cbh,096h,02ah,094h,0e2h,011h,0eeh	; 53a0  p.....8....*....
	defb 018h,001h,005h,000h,0cdh,07ah,02ah,022h,094h,0e2h,0c9h,0cbh,09eh,011h,0a0h,00ch	; 53b0  .....z*"........
	defb 0cdh,0c6h,013h,011h,0a0h,014h,0d5h,006h,090h,021h,050h,0e0h,0e5h,0e5h,07bh,0d3h	; 53c0  .........!P...{.
	defb 099h,07ah,0d3h,099h,0e3h,0e3h,00eh,098h,0edh,0a2h,020h,0fah,0e1h,006h,030h,07eh	; 53d0  .z........ ...0~
	defb 0e6h,0e0h,077h,023h,010h,0f9h,021h,09ch,0e0h,006h,030h,07eh,0e6h,01ch,077h,023h	; 53e0  ..w#..!...0~..w#
	defb 010h,0f9h,0e1h,00eh,090h,0d1h,0c3h,07ah,02ah,0cbh,0aeh,021h,077h,011h,0cdh,03ah	; 53f0  .......z*..!w..:
	defb 014h,0cdh,02dh,010h,021h,046h,019h,011h,008h,008h,03eh,0bfh,008h,0c3h,0a3h,02ah	; 5400  ..-.!F....>....*
	defb 0cbh,0beh,021h,053h,011h,011h,08bh,019h,006h,004h,0c5h,0d5h,001h,003h,000h,0cdh	; 5410  ..!S............
	defb 07ah,02ah,0d1h,0ebh,00eh,01eh,009h,0ebh,0c1h,010h,0efh,0c9h,0cbh,0b6h,0cdh,045h	; 5420  z*.............E
	defb 013h,021h,06bh,011h,0cdh,015h,014h,021h,05fh,011h,011h,0c5h,019h,006h,004h,0c5h	; 5430  .!k....!_.......
	defb 0d5h,001h,003h,000h,0cdh,07ah,02ah,0d1h,0ebh,00eh,022h,009h,0ebh,0c1h,010h,0efh	; 5440  .....z*...".....
	defb 0c9h,0cbh,0a6h,021h,012h,011h,011h,0f4h,018h,001h,009h,000h,018h,098h,021h,031h	; 5450  ...!..........!1
	defb 0e0h,07eh,0a7h,0c8h,017h,038h,0a9h,017h,038h,0c2h,017h,038h,08ch,017h,038h,0e1h	; 5460  .~...8..8..8..8.
	defb 017h,0dah,0bbh,013h,017h,0dah,0a9h,013h,0cbh,04eh,0c8h,0cbh,08eh,006h,045h,0cdh	; 5470  .........N....E.
	defb 002h,015h,02ah,090h,0e0h,0edh,05bh,02ch,0e1h,019h,022h,090h,0e0h,054h,02ah,092h	; 5480  ..*...[,.."..T*.
	defb 0e0h,0edh,04bh,02eh,0e1h,009h,022h,092h,0e0h,05ch,021h,094h,0e0h,07bh,01fh,01fh	; 5490  ..K..."..\!..{..
	defb 01fh,0e6h,01fh,0beh,028h,008h,0d5h,0cdh,0dbh,014h,0cdh,000h,015h,0d1h,03eh,037h	; 54a0  ....(.........>7
	defb 092h,057h,0e6h,0f8h,047h,07bh,02fh,0e6h,007h,080h,04fh,07ah,02fh,0e6h,007h,03ch	; 54b0  .W..G{/...Oz/..<
	defb 047h,0afh,037h,017h,010h,0fdh,021h,050h,0e0h,009h,0b6h,077h,021h,030h,0e1h,035h	; 54c0  G.7...!P...w!0.5
	defb 020h,0b0h,0cdh,0d8h,014h,0cdh,000h,015h,021h,094h,0e0h,034h,07eh,0d6h,009h,0c8h	; 54d0   .......!..4~...
	defb 02fh,06fh,026h,000h,006h,006h,029h,010h,0fdh,0ebh,021h,000h,00eh,019h,0e5h,021h	; 54e0  /o&...)...!....!
	defb 000h,016h,019h,0ebh,0cdh,0f8h,014h,0d1h,021h,050h,0e0h,00eh,040h,0c3h,07ah,02ah	; 54f0  ........!P..@.z*
	defb 006h,040h,021h,050h,0e0h,0afh,077h,023h,010h,0fch,0c9h,02ah,0f9h,0e2h,018h,003h	; 5500  .@!P..w#...*....
	defb 02ah,0fbh,0e2h,03ah,0f7h,0e2h,0a7h,001h,0b0h,002h,028h,002h,00eh,0c2h,0e3h,0cdh	; 5510  *..:......(.....
	defb 0e8h,02ah,0cdh,0b5h,02ah,011h,000h,01bh,001h,0c0h,080h,0c3h,05eh,02ah,02ah,0dch	; 5520  .*..*.......^**.
	defb 0e2h,001h,0a7h,002h,018h,0e8h,0cdh,0a9h,015h,0c0h,02ah,0fbh,0e2h,001h,0c8h,002h	; 5530  ..........*.....
	defb 038h,0dch,0c7h,0cdh,0a9h,015h,0c0h,0d0h,0cbh,096h,0c3h,0c6h,015h,021h,035h,0e0h	; 5540  8............!5.
	defb 0cbh,066h,020h,0e2h,03ah,02eh,0e0h,017h,038h,01eh,0cbh,056h,020h,0e5h,0cbh,05eh	; 5550  .f .:...8..V ..^
	defb 0c8h,0cbh,07eh,020h,00fh,0cdh,0a9h,015h,047h,0cdh,09eh,015h,0b0h,0c8h,0cbh,0feh	; 5560  ..~ ....G.......
	defb 023h,0cbh,0ceh,0c9h,0cbh,06eh,028h,00fh,0cbh,06eh,028h,01ch,0cdh,0a9h,015h,0c0h	; 5570  #....n(..n(.....
	defb 038h,089h,032h,0f7h,0e2h,018h,089h,0cdh,0a9h,015h,0feh,002h,006h,001h,028h,004h	; 5580  8.2...........(.
	defb 0feh,008h,0c0h,004h,078h,032h,0fdh,0e2h,0cbh,0eeh,023h,0cbh,0c6h,0c9h,0d9h,021h	; 5590  ....x2....#....!
	defb 0c1h,0e3h,07eh,023h,0b6h,0e6h,03fh,0d9h,0c9h,0d9h,021h,09fh,0e2h,03ah,0a0h,0e2h	; 55a0  ..~#..?...!..:..
	defb 0b6h,0d9h,0feh,009h,0c8h,0feh,006h,037h,0c9h,03ah,0f7h,0e2h,0a7h,028h,007h,0efh	; 55b0  .......7.:...(..
	defb 020h,004h,023h,0cbh,0d6h,0c9h,03eh,001h,032h,044h,0e0h,021h,01bh,011h,022h,094h	; 55c0   .#...>.2D.!..".
	defb 0e2h,021h,0b2h,0e2h,036h,003h,018h,011h,021h,0b2h,0e2h,0cbh,0c6h,018h,005h,021h	; 55d0  .!..6...!......!
	defb 0b2h,0e2h,0cbh,0ceh,021h,032h,0e0h,0cbh,0feh,021h,0dfh,0e2h,0cbh,046h,0cbh,0c6h	; 55e0  ....!2...!...F..
	defb 0c4h,04dh,006h,0c9h,021h,002h,016h,018h,003h,021h,00ah,016h,011h,0c0h,03fh,0c3h	; 55f0  .M..!....!....?.
	defb 0b2h,00dh,045h,018h,07eh,0ffh,07eh,018h,01bh,000h,045h,060h,0f0h,0f0h,0f0h,060h	; 5600  ..E.~.~...E`...`
	defb 01bh,000h,0cdh,0a9h,029h,0ddh,0cbh,05ch,07eh,0c8h,03ah,0b1h,0e2h,0a7h,0c8h,0ddh	; 5610  ....)..\~.:.....
	defb 07eh,068h,0e6h,0c0h,0c0h,011h,05ch,000h,0ddh,019h,00eh,000h,0cdh,079h,016h,00dh	; 5620  ~h....\......y..
	defb 0fah,074h,016h,0cdh,0fch,016h,0ddh,06eh,00ah,0ddh,066h,006h,03ah,096h,0e2h,0f5h	; 5630  .t.....n..f.:...
	defb 0c6h,03bh,007h,007h,04fh,0f1h,0d6h,002h,017h,017h,0e6h,0fch,047h,03eh,002h,008h	; 5640  .;..O.......G>..
	defb 0fdh,074h,00dh,078h,084h,067h,0fdh,075h,00eh,07dh,0c6h,010h,06fh,0ddh,0cbh,000h	; 5650  .t.x.g.u.}..o...
	defb 076h,028h,007h,0fdh,071h,00fh,0fdh,036h,010h,00fh,0fdh,019h,008h,03dh,020h,0dfh	; 5660  v(..q..6.....= .
	defb 0ddh,0cbh,00ch,0f6h,0ddh,0cbh,00ch,0feh,0c9h,0ddh,05eh,001h,0ddh,056h,002h,0ddh	; 5670  ..........^..V..
	defb 06eh,003h,0ddh,066h,004h,019h,0ddh,075h,003h,0ddh,074h,004h,0ddh,05eh,005h,0ddh	; 5680  n..f...u..t..^..
	defb 056h,006h,019h,07ch,0ddh,0beh,006h,0c4h,0cdh,016h,0ddh,075h,005h,0ddh,074h,006h	; 5690  V..|.......u..t.
	defb 0ddh,05eh,007h,0ddh,056h,008h,0ddh,06eh,009h,0ddh,066h,00ah,019h,0ddh,0cbh,000h	; 56a0  .^..V..n..f.....
	defb 046h,028h,00ch,07ch,0c6h,020h,0f2h,0bfh,016h,026h,0e0h,0ddh,0cbh,000h,0d6h,0ddh	; 56b0  F(.|. ...&......
	defb 075h,009h,0ddh,074h,00ah,07ch,0ddh,0beh,00bh,0c8h,0ddh,077h,00bh,0cbh,0c1h,0c9h	; 56c0  u..t.|.....w....
	defb 021h,0e8h,0e1h,0cdh,0d9h,016h,021h,058h,0e2h,0cbh,07eh,0c8h,0cbh,0beh,0cbh,076h	; 56d0  !.....!X..~....v
	defb 0c8h,0cbh,0b6h,023h,001h,008h,000h,011h,000h,01bh,0c3h,07ah,02ah,03ah,0deh,0e2h	; 56e0  ...#.......z*:..
	defb 01fh,0c9h,03ah,0fdh,0e2h,03dh,0c9h,0cfh,04fh,006h,000h,0c9h,011h,004h,000h,006h	; 56f0  ..:..=..O.......
	defb 00ch,0ddh,0cbh,000h,076h,0ddh,0e5h,0fdh,0e1h,0c9h,0ddh,05eh,016h,0ddh,056h,017h	; 5700  ....v......^..V.
	defb 0c9h,03eh,03ch,032h,04ah,0e0h,021h,0f8h,0e2h,035h,0c0h,0cdh,0b5h,02ah,021h,000h	; 5710  .><2J.!..5...*!.
	defb 000h,022h,09fh,0e2h,021h,000h,020h,02bh,07ch,0b5h,020h,0fbh,0cdh,018h,029h,0cdh	; 5720  ."..!. +|. ...).
	defb 09eh,015h,020h,01dh,0cdh,0a9h,015h,0feh,005h,020h,0e9h,001h,0c2h,001h,0cdh,0d2h	; 5730  .. ...... ......
	defb 02ah,0cdh,018h,029h,021h,0c3h,0e3h,03ah,0c4h,0e3h,0b6h,0e6h,00fh,0feh,005h,028h	; 5740  *..)!..:.......(
	defb 0f0h,001h,0e2h,001h,0cdh,0d2h,02ah,0dbh,099h,03eh,03ch,032h,04ah,0e0h,032h,0f8h	; 5750  ......*..><2J.2.
	defb 0e2h,0c9h,0cdh,0a9h,015h,028h,00fh,0feh,005h,028h,0b0h,0feh,00fh,0cah,000h,000h	; 5760  .....(...(......
	defb 0cdh,09eh,015h,020h,0e4h,0c9h,008h,03ah,0f7h,0e2h,0a7h,0c8h,008h,0d2h,010h,015h	; 5770  ... ...:........
	defb 03ah,035h,0e0h,01fh,0d0h,0c3h,00bh,015h,021h,0feh,0e2h,07eh,0a7h,0c8h,036h,000h	; 5780  :5......!..~..6.
	defb 03dh,0c3h,0ebh,03ch,021h,098h,017h,0c3h,03ah,013h,017h,01bh,02dh,01dh,066h,01dh	; 5790  =..<!...:...-.f.
	defb 0c5h,01dh,017h,01bh,017h,01bh,05fh,01dh,0c0h,01dh,075h,01eh,017h,01bh,03eh,001h	; 57a0  ......_...u...>.
	defb 0cdh,0d9h,017h,03eh,001h,0cdh,0e0h,017h,021h,0f3h,01ah,011h,080h,0e1h,00eh,00fh	; 57b0  ...>....!.......
	defb 0edh,0b0h,021h,002h,01bh,011h,0f0h,0e1h,0d5h,00eh,00fh,0edh,0b0h,0e1h,0cbh,0f6h	; 57c0  ..!.............
	defb 03eh,050h,032h,090h,0e1h,032h,000h,0e2h,0c9h,021h,09bh,0e1h,00eh,030h,018h,005h	; 57d0  >P2..2...!...0..
	defb 021h,00bh,0e2h,00eh,090h,077h,0afh,006h,004h,023h,077h,010h,0fch,006h,00ch,079h	; 57e0  !....w...#w....y
	defb 023h,023h,023h,077h,0c6h,004h,023h,010h,0f7h,0c9h,0ddh,021h,080h,0e1h,0cdh,0a7h	; 57f0  ###w..#....!....
	defb 01eh,0cdh,00bh,018h,0ddh,021h,0f0h,0e1h,0cdh,0a7h,01eh,00eh,000h,0cdh,0fch,016h	; 5800  .....!..........
	defb 0ddh,0cbh,000h,07eh,0c8h,0ddh,07eh,01fh,0e6h,0c0h,0c0h,0cdh,07bh,018h,0ddh,0cbh	; 5810  ...~..~.....{...
	defb 000h,056h,020h,007h,0cdh,079h,016h,079h,0a7h,028h,03fh,0ddh,07eh,01ah,007h,007h	; 5820  .V ..y.y.(?.~...
	defb 007h,05fh,016h,000h,021h,078h,01ah,019h,019h,019h,0d9h,03ah,0d6h,0e2h,04fh,006h	; 5830  ._..!x.....:..O.
	defb 000h,021h,0d8h,01ah,009h,009h,05eh,023h,056h,0d9h,0cdh,0fch,016h,03ah,0aeh,0e2h	; 5840  .!....^#V....:..
	defb 0ddh,086h,00ah,086h,023h,0d9h,083h,0d9h,0fdh,077h,021h,0ddh,07eh,006h,086h,023h	; 5850  ....#....w!.~..#
	defb 0d9h,082h,0d9h,0fdh,077h,020h,0fdh,019h,010h,0e3h,0cbh,049h,020h,008h,0cbh,041h	; 5860  ....w .....I ..A
	defb 0c8h,0ddh,0cbh,01fh,0f6h,0c9h,0ddh,0cbh,01fh,0feh,0c9h,0ddh,07eh,01eh,0a7h,0c0h	; 5870  ............~...
	defb 0ddh,0cbh,01fh,04eh,0c0h,0ddh,0cbh,01fh,056h,028h,004h,0ddh,0cbh,000h,0beh,0ddh	; 5880  ...N....V(......
	defb 0cbh,000h,04eh,020h,01ch,0ddh,06eh,012h,05dh,0ddh,066h,013h,054h,0ddh,04eh,018h	; 5890  ..N ..n.].f.T.N.
	defb 0ddh,046h,019h,0edh,042h,001h,008h,000h,0edh,042h,0d8h,0ddh,073h,018h,0ddh,072h	; 58a0  .F..B....B..s..r
	defb 019h,0ddh,05eh,01bh,021h,0f4h,037h,016h,000h,019h,019h,07eh,023h,066h,06fh,0e5h	; 58b0  ..^.!.7....~#fo.
	defb 0ddh,05eh,01ch,019h,019h,019h,019h,019h,01ch,07eh,0ddh,0cbh,01fh,046h,028h,006h	; 58c0  .^.......~...F(.
	defb 0ddh,0cbh,01fh,086h,03eh,0ffh,0feh,0fdh,038h,025h,020h,004h,006h,001h,018h,010h	; 58d0  ....>...8% .....
	defb 0ddh,0cbh,01fh,06eh,028h,010h,0ddh,0cbh,01fh,0aeh,0ddh,072h,01ch,0ddh,046h,01dh	; 58e0  ...n(......r..F.
	defb 0ddh,070h,01bh,0e1h,018h,0bbh,01eh,001h,0feh,0ffh,0c2h,0cch,019h,0e3h,07eh,0ddh	; 58f0  .p............~.
	defb 073h,01ch,00eh,002h,0d9h,0ddh,0cbh,000h,04eh,028h,023h,04fh,0ddh,07eh,010h,01fh	; 5900  s.......N(#O.~..
	defb 01fh,01fh,01fh,0e6h,00fh,067h,02eh,007h,03ah,034h,0e0h,0cbh,06fh,006h,006h,028h	; 5910  .....g..:4..o..(
	defb 003h,029h,006h,00fh,079h,085h,094h,0b8h,038h,001h,078h,0ddh,077h,01eh,011h,0a1h	; 5920  .)..y...8.x.w...
	defb 0e2h,0d5h,0ddh,0e5h,0ddh,0cbh,000h,076h,0ddh,021h,00ch,01ah,0fdh,021h,080h,0e2h	; 5930  .......v.!...!..
	defb 03eh,003h,028h,009h,0ddh,021h,012h,01ah,0fdh,021h,088h,0e2h,03ch,008h,021h,064h	; 5940  >.(..!...!..<.!d
	defb 02bh,0cdh,0ceh,019h,0cdh,0f0h,019h,0d9h,07eh,0e6h,0c0h,028h,002h,03eh,001h,047h	; 5950  +.......~..(.>.G
	defb 0d9h,021h,012h,02bh,0cdh,0ceh,019h,0d9h,07eh,0feh,03fh,028h,00ah,07bh,0e6h,0fdh	; 5960  .!.+....~.?(.{..
	defb 0feh,004h,006h,002h,020h,001h,004h,0d9h,021h,030h,02bh,0cdh,0ceh,019h,0cdh,0f0h	; 5970  .... ...!0+.....
	defb 019h,021h,08eh,02bh,0cdh,0ceh,019h,0cdh,0f0h,019h,0cfh,0a7h,028h,00ch,0d9h,07eh	; 5980  .!.+........(..~
	defb 0d9h,02fh,0e6h,0c0h,020h,004h,008h,032h,0feh,0e2h,0ddh,0e1h,0d9h,0ddh,070h,01ah	; 5990  ./.. ..2......p.
	defb 0d9h,0cdh,0fch,016h,0ddh,0cbh,01fh,066h,00eh,030h,020h,002h,00eh,0d0h,0e1h,0fdh	; 59a0  .......f.0 .....
	defb 07eh,022h,081h,0fdh,077h,022h,03ah,0adh,0e2h,0b6h,023h,0fdh,077h,023h,0fdh,019h	; 59b0  ~"..w":...#.w#..
	defb 010h,0edh,0d9h,0cbh,07fh,028h,005h,03eh,020h,032h,0aeh,0e2h,0e1h,0c9h,0d9h,023h	; 59c0  .....(.> 2.....#
	defb 07eh,0e6h,03fh,05ah,057h,0d9h,04fh,006h,000h,009h,009h,0feh,03fh,020h,003h,021h	; 59d0  ~.?ZW.O.....? .!
	defb 00ah,01ah,07eh,0fdh,077h,000h,0fdh,023h,023h,07eh,0fdh,077h,000h,0fdh,023h,0c9h	; 59e0  ..~.w..##~.w..#.
	defb 0ddh,06eh,000h,0ddh,066h,001h,0ddh,023h,0ddh,023h,0d9h,07eh,0d9h,00fh,00fh,00fh	; 59f0  .n..f..#.#.~....
	defb 00fh,0e6h,00ch,04fh,009h,00eh,004h,0edh,0b0h,0c9h,0e5h,019h,018h,01ah,038h,01ah	; 5a00  ...O..........8.
	defb 058h,01ah,028h,01ah,048h,01ah,068h,01ah,007h,00bh,001h,000h,00bh,001h,00bh,001h	; 5a10  X.(.H.h.........
	defb 007h,00bh,007h,00bh,00bh,001h,007h,00bh,003h,00bh,001h,000h,00bh,001h,00bh,001h	; 5a20  ................
	defb 003h,00bh,003h,00bh,00bh,001h,003h,00bh,007h,00bh,007h,00bh,007h,00bh,00bh,001h	; 5a30  ................
	defb 00bh,001h,007h,00bh,00bh,00bh,007h,007h,003h,00bh,003h,00bh,003h,00bh,00bh,001h	; 5a40  ................
	defb 00bh,001h,003h,00bh,00bh,00bh,003h,003h,007h,00bh,007h,00bh,007h,00bh,00bh,001h	; 5a50  ................
	defb 00bh,001h,007h,00bh,007h,00bh,007h,00bh,003h,00bh,003h,00bh,003h,00bh,00bh,001h	; 5a60  ................
	defb 00bh,001h,003h,00bh,003h,00bh,003h,00bh,008h,000h,008h,000h,008h,000h,000h,000h	; 5a70  ................
	defb 000h,010h,000h,010h,010h,010h,010h,010h,000h,020h,000h,020h,010h,020h,010h,020h	; 5a80  ......... . . . 
	defb 000h,000h,000h,000h,010h,000h,010h,000h,000h,010h,000h,010h,010h,010h,010h,010h	; 5a90  ................
	defb 000h,020h,000h,020h,010h,020h,010h,020h,008h,000h,008h,000h,008h,000h,000h,000h	; 5aa0  . . . . ........
	defb 000h,010h,010h,010h,000h,010h,010h,010h,000h,020h,000h,020h,010h,020h,010h,020h	; 5ab0  ......... . . . 
	defb 000h,000h,000h,000h,010h,000h,010h,000h,000h,010h,010h,010h,000h,010h,010h,010h	; 5ac0  ................
	defb 000h,020h,000h,020h,010h,020h,010h,020h,000h,000h,000h,0f8h,000h,003h,006h,001h	; 5ad0  . . . . ........
	defb 000h,0f6h,000h,008h,0a2h,000h,000h,000h,000h,000h,061h,000h,000h,000h,01eh,000h	; 5ae0  ..........a.....
	defb 016h,01bh,040h,0a2h,000h,000h,000h,000h,000h,061h,000h,000h,000h,01eh,000h,016h	; 5af0  ..@......a......
	defb 01bh,000h,0a2h,000h,000h,000h,000h,000h,02fh,000h,000h,000h,01eh,000h,016h,01bh	; 5b00  ......../.......
	defb 000h,080h,048h,080h,078h,001h,000h,011h,040h,01bh,0cdh,0d7h,01ch,021h,046h,0e0h	; 5b10  ..H.x...@....!F.
	defb 0cdh,035h,01bh,0cdh,09dh,01bh,011h,04ah,01bh,0cdh,00ah,01dh,021h,047h,0e0h,0cdh	; 5b20  .5.....J....!G..
	defb 035h,01bh,0c3h,013h,01ch,0cfh,0feh,00ah,0c0h,0ddh,0cbh,000h,0e6h,036h,001h,0c9h	; 5b30  5............6..
	defb 003h,0b9h,015h,001h,002h,002h,003h,075h,027h,000h,001h,002h,002h,003h,08eh,027h	; 5b40  .......u'......'
	defb 000h,021h,054h,01bh,018h,053h,077h,01bh,093h,01bh,08eh,01bh,0c5h,01bh,07fh,01bh	; 5b50  .!T..Sw.........
	defb 06ah,01bh,08eh,01bh,0c5h,01bh,093h,01bh,07bh,01bh,0cdh,036h,01ch,028h,02eh,011h	; 5b60  j.......{..6.(..
	defb 0dch,0e1h,021h,0c4h,01ch,018h,066h,00eh,001h,018h,002h,00eh,015h,018h,002h,00eh	; 5b70  ..!...f.........
	defb 004h,0cdh,040h,01ch,028h,017h,021h,0a9h,01ch,011h,0d3h,0e1h,018h,06dh,0cdh,040h	; 5b80  ..@.(.!......m.@
	defb 01ch,018h,0f3h,0e7h,0cbh,067h,020h,0f6h,0cdh,02ch,01ch,020h,0e9h,021h,013h,01bh	; 5b90  .....g ..,. .!..
	defb 0cdh,0cdh,01bh,0c3h,0b9h,021h,021h,0afh,01bh,03eh,030h,032h,045h,0e0h,0c3h,03ah	; 5ba0  .....!!..>02E..:
	defb 013h,0e1h,01bh,004h,01ch,0ffh,01bh,01ch,01ch,0e9h,01bh,0d2h,01bh,0ffh,01bh,01ch	; 5bb0  ................
	defb 01ch,004h,01ch,0e5h,01bh,0cdh,02ch,01ch,020h,0bch,021h,015h,01bh,011h,0d0h,0e1h	; 5bc0  ......,. .!.....
	defb 018h,055h,0cdh,064h,01ch,028h,03ch,011h,04ch,0e2h,021h,0c7h,01ch,00eh,004h,018h	; 5bd0  .U.d.(<.L.!.....
	defb 048h,00eh,001h,018h,002h,00eh,015h,018h,002h,00eh,004h,0cdh,06eh,01ch,028h,023h	; 5be0  H...........n.(#
	defb 021h,0b2h,01ch,018h,003h,021h,0bbh,01ch,011h,043h,0e2h,00eh,009h,018h,02ah,0cdh	; 5bf0  !....!...C....*.
	defb 06eh,01ch,018h,0f1h,0e7h,0cbh,067h,020h,0f6h,0cdh,05ah,01ch,020h,0e7h,021h,013h	; 5c00  n.....g ..Z. .!.
	defb 01bh,018h,003h,021h,011h,01bh,0cdh,024h,01ch,0c3h,09ah,021h,0cdh,05ah,01ch,020h	; 5c10  ...!...$...!.Z. 
	defb 0d4h,021h,015h,01bh,011h,040h,0e2h,00eh,003h,0edh,0b0h,0c9h,021h,0beh,0e2h,07eh	; 5c20  .!...@......!..~
	defb 0d6h,010h,077h,0c8h,018h,01eh,021h,0beh,0e2h,034h,07eh,0feh,00bh,0c8h,018h,014h	; 5c30  ..w...!..4~.....
	defb 02ah,0beh,0e2h,0cdh,097h,01ch,022h,0beh,0e2h,07ch,0feh,013h,021h,080h,0e1h,0cch	; 5c40  *....."..|..!...
	defb 088h,01ch,0b9h,0c8h,021h,036h,0e0h,0cbh,0f6h,0c9h,021h,0c0h,0e2h,07eh,0d6h,010h	; 5c50  ....!6....!..~..
	defb 077h,0c8h,018h,01eh,021h,0c0h,0e2h,034h,07eh,0feh,00bh,0c8h,018h,014h,02ah,0c0h	; 5c60  w...!..4~.....*.
	defb 0e2h,0cdh,097h,01ch,022h,0c0h,0e2h,07ch,0feh,013h,021h,0f0h,0e1h,0cch,088h,01ch	; 5c70  ...."..|..!.....
	defb 0b9h,0c8h,021h,036h,0e0h,0cbh,0feh,0c9h,0cbh,0a6h,0cbh,076h,021h,037h,0e0h,020h	; 5c80  ..!6.......v!7. 
	defb 003h,0cbh,0c6h,0c9h,0cbh,0ceh,0c9h,07dh,0c6h,010h,027h,06fh,07ch,088h,027h,067h	; 5c90  .......}..'o|.'g
	defb 0feh,013h,0c0h,03eh,02fh,032h,0c2h,0e2h,0c9h,080h,088h,000h,0c4h,00fh,0c0h,000h	; 5ca0  ...>/2..........
	defb 0c0h,00fh,080h,057h,000h,0cch,00fh,0c0h,000h,0c8h,00fh,080h,088h,000h,0cch,00fh	; 5cb0  ...W............
	defb 0c0h,000h,0c8h,00fh,078h,000h,082h,048h,000h,082h,021h,0e4h,01ah,018h,003h,021h	; 5cc0  ....x..H..!....!
	defb 0f3h,01ah,0cdh,0dch,01ch,018h,020h,03eh,000h,021h,0f3h,01ah,0f5h,0d5h,011h,080h	; 5cd0  ...... >.!......
	defb 0e1h,0cdh,023h,01dh,0e1h,022h,08ch,0e1h,0f1h,0c3h,0d9h,017h,021h,0e4h,01ah,018h	; 5ce0  ..#.."......!...
	defb 003h,021h,0f3h,01ah,0cdh,00fh,01dh,021h,0ffh,023h,0f7h,06fh,026h,000h,022h,0beh	; 5cf0  .!.....!.#.o&.".
	defb 0e2h,022h,0c0h,0e2h,0c9h,021h,0f3h,01ah,018h,003h,021h,002h,01bh,03eh,000h,0f5h	; 5d00  ."...!....!..>..
	defb 0d5h,011h,0f0h,0e1h,0cdh,023h,01dh,0ddh,0cbh,000h,0f6h,0e1h,022h,0fch,0e1h,0f1h	; 5d10  .....#......"...
	defb 0c3h,0e0h,017h,0d5h,00eh,00fh,0edh,0b0h,0ddh,0e1h,0c3h,0f8h,020h,0cdh,0edh,016h	; 5d20  ............ ...
	defb 030h,008h,03eh,000h,011h,042h,01dh,0c3h,0cfh,01ch,03eh,000h,011h,04ch,01dh,0c3h	; 5d30  0.>..B....>..L..
	defb 0f1h,01ch,003h,0d8h,015h,007h,056h,01dh,003h,06dh,027h,000h,003h,0dfh,015h,007h	; 5d40  ......V..m'.....
	defb 056h,01dh,003h,086h,027h,000h,001h,004h,05ch,01dh,001h,008h,002h,002h,008h,03eh	; 5d50  V...'...\......>
	defb 001h,032h,0b4h,0e2h,018h,005h,03eh,005h,032h,0d6h,0e2h,0cdh,0edh,016h,030h,01ch	; 5d60  .2....>.2.....0.
	defb 0cdh,082h,01dh,011h,09eh,01dh,0cdh,0cah,01ch,021h,0f8h,001h,022h,0ebh,0e1h,0c3h	; 5d70  .........!.."...
	defb 09dh,01bh,03ah,0b4h,0e2h,0a7h,03eh,00eh,0c8h,03eh,00fh,0c9h,0cdh,082h,01dh,011h	; 5d80  ..:...>..>......
	defb 0a8h,01dh,0cdh,0ech,01ch,021h,0f8h,001h,022h,05bh,0e2h,0c3h,00eh,01ch,003h,0d8h	; 5d90  .....!.."[......
	defb 015h,007h,0b2h,01dh,003h,06dh,027h,000h,003h,0dfh,015h,007h,0b2h,01dh,003h,086h	; 5da0  .....m'.........
	defb 027h,000h,001h,004h,0b8h,01dh,001h,008h,002h,00eh,006h,0bfh,01dh,002h,00fh,008h	; 5db0  '...............
	defb 03eh,001h,032h,0b4h,0e2h,03eh,001h,032h,0c3h,0e2h,0cdh,00ch,01eh,0cdh,0edh,016h	; 5dc0  >.2..>.2........
	defb 030h,013h,0cdh,0dbh,01dh,011h,0eeh,01dh,0c3h,0cfh,01ch,03ah,0b4h,0e2h,0a7h,03eh	; 5dd0  0..........:...>
	defb 000h,0c8h,03eh,015h,0c9h,0cdh,0dbh,01dh,011h,0fdh,01dh,0c3h,0f1h,01ch,003h,0d8h	; 5de0  ..>.............
	defb 015h,001h,004h,0f6h,01dh,001h,003h,03bh,01eh,003h,06dh,027h,000h,003h,0dfh,015h	; 5df0  .......;..m'....
	defb 001h,004h,005h,01eh,001h,003h,045h,01eh,003h,086h,027h,000h,0cfh,0feh,004h,011h	; 5e00  ......E...'.....
	defb 04fh,01eh,026h,010h,028h,005h,011h,05dh,01eh,026h,028h,03ah,0d7h,0e2h,04fh,03ch	; 5e10  O.&.(..].&(:..O<
	defb 047h,07ch,0c6h,002h,027h,010h,0fbh,06fh,060h,029h,029h,029h,029h,022h,0cch,0e2h	; 5e20  G|..'..o`))))"..
	defb 0ebh,009h,009h,05eh,023h,056h,0edh,053h,0cah,0e2h,0c9h,0e7h,0cbh,05fh,0c8h,021h	; 5e30  ...^#V.S....._.!
	defb 02eh,0e0h,0cbh,0c6h,0c9h,0e7h,0cbh,05fh,0c8h,021h,02eh,0e0h,0cbh,0ceh,0c9h,079h	; 5e40  ......._.!.....y
	defb 000h,093h,002h,093h,004h,080h,006h,057h,008h,025h,010h,086h,011h,028h,005h,087h	; 5e50  .......W.%...(..
	defb 005h,044h,006h,000h,007h,054h,007h,007h,008h,059h,008h,009h,009h,057h,009h,005h	; 5e60  .D...T...Y...W..
	defb 010h,052h,010h,098h,010h,0cdh,0edh,016h,030h,008h,03eh,012h,011h,08ah,01eh,0c3h	; 5e70  .R......0.>.....
	defb 0cfh,01ch,03eh,012h,011h,094h,01eh,0c3h,0f1h,01ch,003h,0d8h,015h,007h,09eh,01eh	; 5e80  ..>.............
	defb 003h,06dh,027h,000h,003h,0dfh,015h,007h,09eh,01eh,003h,086h,027h,000h,001h,004h	; 5e90  .m'.........'...
	defb 0a4h,01eh,001h,008h,002h,012h,008h,0ddh,07eh,000h,0e6h,0a0h,0feh,0a0h,0c0h,0ddh	; 5ea0  ........~.......
	defb 05eh,00ch,0ddh,056h,00dh,01ah,013h,021h,023h,01fh,0c3h,03bh,013h,0cdh,011h,01fh	; 5eb0  ^..V...!#..;....
	defb 0cdh,01ch,01fh,0cdh,044h,013h,018h,0e7h,0ddh,0cbh,01fh,09eh,01ah,013h,0ddh,077h	; 5ec0  ....D..........w
	defb 01bh,0ddh,070h,01ch,0ddh,077h,01dh,0cdh,01ch,01fh,018h,0d9h,0cdh,011h,01fh,0ddh	; 5ed0  ..p..w..........
	defb 073h,014h,0ddh,072h,015h,0ebh,018h,0cdh,0ddh,05eh,014h,0ddh,056h,015h,018h,0c5h	; 5ee0  s..r.....^..V...
	defb 0cdh,011h,01fh,03ah,033h,0e0h,0cbh,067h,020h,001h,0ebh,018h,0dah,0cdh,011h,01fh	; 5ef0  ...:3..g .......
	defb 03ah,0b4h,0e2h,0a7h,028h,0d1h,018h,0b8h,0cdh,011h,01fh,03ah,0b4h,0e2h,0a7h,018h	; 5f00  :...(......:....
	defb 0e7h,01ah,013h,06fh,01ah,013h,067h,0c9h,0ddh,0cbh,000h,0aeh,0ddh,073h,00ch,0ddh	; 5f10  ...o..g......s..
	defb 072h,00dh,0c9h,022h,01fh,018h,01fh,0c8h,01eh,0bdh,01eh,0f0h,01eh,0fdh,01eh,008h	; 5f20  r.."............
	defb 01fh,0dch,01eh,0e8h,01eh,021h,0d3h,0e1h,011h,070h,01bh,0cdh,0dch,01fh,021h,09eh	; 5f30  .....!...p....!.
	defb 0e1h,07eh,0a7h,028h,001h,035h,023h,0cbh,07eh,028h,016h,0cbh,066h,011h,000h,038h	; 5f40  .~.(.5#.~(..f..8
	defb 028h,003h,011h,080h,039h,07eh,0eeh,0d0h,077h,0e5h,021h,080h,0e2h,0cdh,0a1h,01fh	; 5f50  (...9~..w.!.....
	defb 0e1h,011h,040h,01bh,018h,02fh,021h,043h,0e2h,011h,038h,01bh,0cdh,0dch,01fh,021h	; 5f60  ..@../!C..8....!
	defb 00eh,0e2h,07eh,0a7h,028h,001h,035h,023h,0cbh,07eh,028h,016h,0cbh,066h,011h,000h	; 5f70  ..~.(.5#.~(..f..
	defb 03bh,028h,003h,011h,080h,03ch,07eh,0eeh,0d0h,077h,0e5h,021h,088h,0e2h,0cdh,0a1h	; 5f80  ;(...<~..w.!....
	defb 01fh,0e1h,011h,008h,01bh,0cbh,076h,0c8h,0cbh,0b6h,001h,030h,000h,023h,0c3h,07ah	; 5f90  ......v....0.#.z
	defb 02ah,0cdh,0beh,02ah,0ebh,0cdh,0aeh,01fh,0cdh,0aeh,01fh,0cdh,0aeh,01fh,0ebh,05eh	; 5fa0  *..*...........^
	defb 023h,056h,023h,0ebh,07eh,0e6h,03fh,047h,07eh,023h,0c8h,0e6h,0c0h,028h,016h,0e2h	; 5fb0  #V#.~.?G~#...(..
	defb 0c6h,01fh,07eh,023h,018h,00fh,0fah,0d3h,01fh,00eh,098h,000h,0edh,0a3h,0c2h,0cbh	; 5fc0  ..~#............
	defb 01fh,018h,0e1h,03eh,0ffh,000h,0d3h,098h,010h,0fbh,018h,0d8h,0cbh,076h,0c8h,0cbh	; 5fd0  ...>.........v..
	defb 0b6h,001h,008h,000h,018h,0b7h,0dfh,0e6h,054h,0feh,005h,038h,015h,0ddh,021h,080h	; 5fe0  ........T..8..!.
	defb 0e1h,0cdh,03ah,020h,03ah,0c3h,0e2h,01fh,030h,008h,0d9h,022h,001h,0e2h,078h,032h	; 5ff0  ..: :...0.."..x2
	defb 003h,0e2h,0dfh,0e6h,02ch,0feh,005h,038h,015h,0ddh,021h,0f0h,0e1h,0cdh,03ah,020h	; 6000  ....,..8..!...: 
	defb 03ah,0c3h,0e2h,01fh,030h,008h,0d9h,022h,091h,0e1h,078h,032h,093h,0e1h,021h,024h	; 6010  :...0.."..x2..!$
	defb 020h,0c3h,03ah,013h,01ch,021h,01dh,021h,01ch,021h,01ch,021h,01dh,021h,01dh,021h	; 6020   .:..!.!.!.!.!.!
	defb 01dh,021h,01ch,021h,01dh,021h,01ch,021h,01dh,021h,03ah,0c3h,0e2h,0e6h,008h,0c0h	; 6030  .!.!.!.!.!:.....
	defb 0ddh,07eh,010h,0a7h,0c8h,06fh,026h,000h,006h,004h,029h,010h,0fdh,03ah,0c2h,0e2h	; 6040  .~...o&...)..:..
	defb 0ebh,04fh,021h,000h,000h,044h,03eh,010h,0ebh,029h,0ebh,0edh,06ah,0e5h,0a7h,0edh	; 6050  .O!..D>..)..j...
	defb 042h,038h,002h,0e3h,013h,0e1h,03dh,020h,0efh,0ebh,006h,005h,029h,010h,0fdh,0ebh	; 6060  B8....= ....)...
	defb 021h,000h,0ffh,019h,0ebh,038h,003h,021h,000h,001h,022h,0d1h,0e2h,03ah,034h,0e0h	; 6070  !....8.!.."..:4.
	defb 0cbh,06fh,028h,007h,006h,005h,029h,010h,0fdh,06ch,060h,0ddh,07eh,011h,085h,0ddh	; 6080  .o(...)..l`.~...
	defb 077h,011h,06fh,0ddh,07eh,012h,08ch,0ddh,077h,012h,067h,0ddh,07eh,013h,0ceh,000h	; 6090  w.o.~...w.g.~...
	defb 0ddh,077h,013h,047h,0d9h,03ah,039h,0e0h,0cbh,04fh,0c0h,0dfh,0e6h,01ch,0c8h,0ddh	; 60a0  .w.G.:9..O......
	defb 0cbh,000h,06eh,0c0h,021h,022h,024h,0cdh,056h,007h,0d8h,0ddh,07eh,000h,0f6h,026h	; 60b0  ..n.!"$.V...~..&
	defb 0ddh,077h,000h,0ddh,036h,011h,000h,0c9h,0ddh,021h,080h,0e1h,0cdh,0ddh,020h,0fch	; 60c0  .w..6....!.... .
	defb 051h,01bh,0ddh,021h,0f0h,0e1h,0cdh,0ddh,020h,0fch,0a6h,01bh,0c9h,0ddh,07eh,000h	; 60d0  Q..!.... .....~.
	defb 0e6h,080h,0c8h,0cdh,0f8h,020h,044h,04dh,021h,030h,000h,0edh,04ah,0f0h,021h,040h	; 60e0  ..... DM!0..J.!@
	defb 001h,019h,0ddh,075h,00eh,0ddh,074h,00fh,008h,0ddh,04eh,012h,0ddh,046h,013h,0e7h	; 60f0  ...u..t...N..F..
	defb 0cbh,07fh,0ddh,06eh,00ah,028h,003h,0ddh,06eh,066h,0afh,067h,0edh,042h,0ddh,05eh	; 6100  ...n.(..nf.g.B.^
	defb 00eh,0ddh,056h,00fh,019h,0ddh,075h,016h,0ddh,074h,017h,008h,0c9h,0ddh,021h,080h	; 6110  ..V...u..t....!.
	defb 0e1h,0fdh,021h,0f0h,0e1h,0cdh,02fh,021h,0ddh,070h,00ah,0fdh,071h,00ah,0c9h,0ddh	; 6120  ..!.../!.p..q...
	defb 07eh,011h,0fdh,096h,011h,0ddh,06eh,012h,0ddh,066h,013h,0fdh,05eh,012h,0fdh,056h	; 6130  ~.....n..f..^..V
	defb 013h,0edh,052h,0ddh,046h,00ah,0fdh,04eh,00ah,0c8h,011h,010h,070h,03ah,0c3h,0e2h	; 6140  ..R.F..N....p:..
	defb 0cbh,04fh,0c0h,0cbh,057h,028h,003h,011h,01eh,0ffh,038h,019h,07ch,0a7h,0c0h,07ah	; 6150  .O..W(....8.|..z
	defb 093h,0bdh,0d8h,07dh,081h,0bah,030h,008h,078h,095h,04fh,0bbh,0d0h,07bh,018h,01fh	; 6160  ...}..0.x.O..{..
	defb 07ah,047h,095h,04fh,0c9h,07ch,03ch,0c0h,07dh,0edh,044h,0c8h,067h,07ah,093h,0bch	; 6170  zG.O.|<.}.D.gz..
	defb 0d8h,07ch,080h,0bah,030h,008h,079h,085h,047h,0bbh,0d0h,07bh,018h,0e3h,07ah,04fh	; 6180  .|..0.y.G..{..zO
	defb 085h,047h,0c9h,0dfh,0cbh,04fh,0c8h,0cdh,0b9h,021h,0ddh,021h,0f0h,0e1h,0ddh,0cbh	; 6190  .G...O...!.!....
	defb 050h,07eh,0c8h,0efh,020h,01ch,021h,030h,0e0h,0cbh,04eh,0c0h,0e5h,0fdh,021h,04ah	; 61a0  P~.. .!0..N...!J
	defb 0e1h,0cdh,0dbh,021h,0e1h,0d0h,0cbh,0ceh,0c9h,0ddh,021h,080h,0e1h,0ddh,0cbh,050h	; 61b0  ...!......!....P
	defb 07eh,0c8h,021h,030h,0e0h,0cbh,046h,0c0h,0e5h,0fdh,021h,032h,0e1h,0cdh,0dbh,021h	; 61c0  ~.!0..F...!2...!
	defb 0e1h,0d0h,0cbh,0c6h,0c9h,0ddh,0cbh,050h,0beh,0afh,0c9h,0cdh,00ah,017h,021h,00ch	; 61d0  .......P......!.
	defb 000h,019h,0ebh,0dfh,0cbh,057h,028h,007h,03ah,0d0h,0e2h,083h,0ddh,077h,00ah,015h	; 61e0  .....W(.:....w..
	defb 028h,0e7h,014h,028h,00ah,07bh,0feh,0e8h,030h,005h,01eh,0e8h,0cdh,0d5h,021h,0d9h	; 61f0  (..(.{..0.....!.
	defb 0ddh,056h,051h,001h,000h,018h,0d9h,0ebh,006h,004h,03eh,026h,0edh,047h,0e5h,0d9h	; 6200  .VQ.......>&.G..
	defb 0e1h,07ch,05dh,0a7h,028h,015h,03dh,028h,01eh,0afh,0cdh,07bh,022h,0cdh,08fh,022h	; 6210  .|].(.=(...{".."
	defb 0feh,0f8h,07dh,02eh,026h,065h,038h,001h,067h,018h,02fh,07bh,0feh,0e0h,038h,002h	; 6220  ..}.&e8.g./{..8.
	defb 03eh,0e0h,0cdh,07bh,022h,018h,00bh,03eh,0e0h,0cdh,07bh,022h,03eh,026h,067h,06fh	; 6230  >..{"..>..{">&go
	defb 018h,01ah,03eh,026h,008h,0cdh,08fh,022h,0feh,0e8h,0d4h,09ah,022h,0feh,0f0h,0d4h	; 6240  ..>&..."...."...
	defb 09ah,022h,0feh,0f8h,0d4h,09ah,022h,008h,018h,002h,03eh,026h,0fdh,074h,002h,0fdh	; 6250  ."...."...>&.t..
	defb 075h,003h,0fdh,077h,004h,0edh,057h,0fdh,077h,005h,07ah,0c6h,008h,057h,0d9h,011h	; 6260  u..w..W.w.z..W..
	defb 004h,000h,019h,01eh,006h,0fdh,019h,010h,091h,037h,0c9h,06ah,026h,000h,029h,029h	; 6270  .........7.j&.))
	defb 00fh,00fh,00fh,0e6h,01fh,0b5h,06fh,009h,0fdh,075h,000h,0fdh,074h,001h,0c9h,07bh	; 6280  ......o..u..t..{
	defb 0e6h,007h,087h,0c6h,0f0h,067h,03ch,06fh,07bh,0c9h,008h,0edh,047h,07dh,06ch,026h	; 6290  .....g<o{...G}l&
	defb 026h,008h,0c9h,021h,0d2h,023h,0cdh,0dbh,02ah,011h,008h,010h,0cdh,0a5h,023h,011h	; 62a0  &..!.#..*.....#.
	defb 008h,008h,0cdh,0a5h,023h,011h,008h,000h,0cdh,0a5h,023h,021h,0d8h,023h,0cdh,0b4h	; 62b0  ....#.....#!.#..
	defb 01fh,001h,0a7h,002h,0cdh,0e8h,02ah,021h,01ch,03ah,011h,050h,0e0h,0d5h,00eh,008h	; 62c0  ......*!.:.P....
	defb 0c5h,0edh,0b0h,0d1h,0ddh,0e1h,00eh,007h,006h,008h,0ddh,07eh,000h,0cbh,03fh,0ddh	; 62d0  ...........~..?.
	defb 077h,010h,0ddh,07eh,008h,01fh,0ddh,077h,018h,0ddh,023h,010h,0edh,0ddh,019h,00dh	; 62e0  w..~...w..#.....
	defb 020h,0e6h,011h,080h,00fh,0cdh,0aeh,023h,011h,080h,017h,0cdh,0aeh,023h,011h,038h	; 62f0   ......#.....#.8
	defb 011h,021h,05eh,03ah,0cdh,0b2h,00dh,0e5h,0cdh,0b6h,023h,0e1h,0cdh,080h,023h,011h	; 6300  .!^:......#...#.
	defb 000h,002h,0cdh,0beh,02ah,016h,008h,006h,0c0h,0cdh,0c7h,02ah,0ddh,021h,0b0h,0e0h	; 6310  ....*......*.!..
	defb 006h,030h,0ddh,0cbh,0a0h,03eh,0ddh,0cbh,0d0h,01eh,0ddh,0cbh,000h,01eh,0ddh,0cbh	; 6320  .0...>..........
	defb 030h,01eh,030h,004h,0ddh,0cbh,0a0h,0feh,0ddh,023h,010h,0e6h,015h,020h,0d8h,011h	; 6330  0.0......#... ..
	defb 000h,022h,0cdh,0beh,02ah,006h,020h,0c5h,021h,07bh,039h,0cdh,06fh,023h,0c1h,010h	; 6340  ."..*. .!{9.o#..
	defb 0f6h,011h,000h,020h,0cdh,06ch,023h,011h,000h,028h,0cdh,06ch,023h,011h,000h,030h	; 6350  ... .l#..(.l#..0
	defb 0cdh,06ch,023h,011h,000h,02ch,001h,000h,034h,0c3h,0d3h,00eh,0cdh,0beh,02ah,07eh	; 6360  .l#..,..4.....*~
	defb 0a7h,023h,0c8h,05fh,07eh,023h,006h,008h,0cdh,064h,02ah,01dh,020h,0f8h,018h,0efh	; 6370  .#._~#...d*. ...
	defb 011h,050h,0e0h,07eh,0e6h,03fh,04fh,07eh,023h,0c8h,0e6h,0c0h,028h,010h,0e2h,095h	; 6380  .P.~.?O~#...(...
	defb 023h,07eh,023h,018h,009h,0fah,09ch,023h,0edh,0b0h,018h,0e7h,03eh,0ffh,012h,013h	; 6390  #~#....#....>...
	defb 00dh,020h,0fbh,018h,0deh,0cdh,0beh,02ah,021h,0d8h,03bh,0c3h,0b4h,01fh,021h,050h	; 63a0  . .....*!.;...!P
	defb 0e0h,00eh,080h,0c3h,07ah,02ah,021h,050h,0e0h,03eh,080h,036h,000h,023h,006h,006h	; 63b0  ....z*!P.>.6.#..
	defb 077h,023h,010h,0fch,070h,023h,0cbh,02fh,030h,0f1h,0cdh,0cdh,023h,006h,040h,0c3h	; 63c0  w#..p#./0...#.@.
	defb 0c7h,02ah,002h,000h,0ffh,003h,003h,004h,008h,000h,0dfh,0e6h,07ch,0c8h,017h,038h	; 63d0  .*..........|..8
	defb 00ah,0cdh,0f2h,016h,028h,00ah,03ah,000h,0e2h,018h,008h,0cdh,0edh,016h,030h,0f6h	; 63e0  ....(.:.......0.
	defb 03ah,090h,0e1h,021h,02fh,0e0h,0feh,040h,038h,003h,0cbh,0eeh,0c9h,0cbh,0aeh,0c9h	; 63f0  :..!/..@8.......
	defb 062h,030h,000h,020h,060h,060h,000h,020h,020h,071h,020h,003h,004h,000h,040h,002h	; 6400  b0. ``.  q ...@.
	defb 000h,000h,000h,000h,004h,000h,000h,000h,0e0h,001h,026h,02ch,029h,03ch,02bh,02eh	; 6410  ..........&,)<+.
	defb 024h,03ch,02ch,045h,07eh,00ch,0beh,003h,042h,000h,070h,002h,0feh,031h,0beh,00dh	; 6420  $<,E~...B.p..1..
	defb 03eh,000h,033h,002h,07eh,002h,07eh,0bbh,000h,040h,0c0h,0feh,0c1h,040h,050h,0feh	; 6430  >.3.~.~..@...@P.
	defb 0d1h,0c8h,040h,083h,037h,0cch,0fdh,0cfh,0ffh,000h,000h,039h,033h,051h,026h,017h	; 6440  ..@.7......93Q&.
	defb 000h,000h,000h,06dh,000h,016h,031h,052h,004h,000h,0c6h,001h,06dh,000h,000h,084h	; 6450  ...m..1R....m...
	defb 000h,001h,002h,000h,011h,000h,000h,000h,00bh,016h,000h,0efh,0cbh,046h,0c0h,021h	; 6460  .............F.!
	defb 0afh,0e2h,07eh,0a7h,0c8h,035h,021h,06bh,024h,0e5h,0efh,028h,01eh,0cdh,0a9h,029h	; 6470  ..~..5!k$..(...)
	defb 0ddh,0cbh,000h,06eh,0c0h,021h,022h,024h,0d7h,0ebh,0cdh,0f3h,025h,0edh,053h,0b6h	; 6480  ...n.!"$....%.S.
	defb 0e2h,0ddh,0cbh,000h,076h,0cah,000h,027h,0c3h,0dfh,026h,0edh,05bh,0bch,0e2h,021h	; 6490  ....v..'..&.[..!
	defb 0c9h,0e2h,07eh,093h,027h,077h,023h,07eh,09ah,027h,077h,023h,07eh,0deh,000h,027h	; 64a0  ..~.'w#~.'w#~..'
	defb 077h,0d0h,021h,000h,000h,022h,0cah,0e2h,022h,0bch,0e2h,0c9h,032h,042h,0e0h,0e7h	; 64b0  w.!..".."...2B..
	defb 0cbh,06fh,0c0h,0cdh,0aeh,028h,0cbh,0a6h,0c3h,023h,004h,0cdh,0d1h,024h,0c3h,016h	; 64c0  .o...(...#...$..
	defb 004h,021h,0dch,025h,001h,068h,000h,0cdh,067h,004h,0ddh,06eh,010h,026h,000h,0e5h	; 64d0  .!.%.h..g..n.&..
	defb 029h,029h,0d1h,019h,0ddh,075h,007h,0ddh,074h,008h,0c3h,0aeh,028h,03ah,031h,0e0h	; 64e0  ))...u..t...(:1.
	defb 0cbh,047h,0c0h,0cbh,04fh,028h,006h,03eh,001h,032h,042h,0e0h,0c9h,0cdh,0a9h,029h	; 64f0  .G..O(.>.2B....)
	defb 011h,0bah,0e2h,01ah,0feh,00ch,028h,0c3h,0e7h,0cbh,06fh,028h,009h,0cbh,077h,0d5h	; 6500  ......(...o(..w.
	defb 0c4h,0d1h,024h,0d1h,018h,009h,0ddh,07eh,010h,0d6h,004h,006h,001h,030h,004h,006h	; 6510  ..$....~.....0..
	defb 0ffh,03eh,003h,0ddh,077h,010h,01fh,01fh,01fh,01fh,0e6h,007h,0d6h,009h,02fh,032h	; 6520  .>..w........./2
	defb 042h,0e0h,01ah,080h,028h,086h,012h,007h,007h,007h,04fh,006h,000h,021h,074h,025h	; 6530  B...(.....O..!t%
	defb 009h,05eh,023h,056h,0edh,053h,02ch,0e1h,023h,05eh,023h,056h,0edh,053h,02eh,0e1h	; 6540  .^#V.S,.#^#V.S..
	defb 023h,07eh,032h,030h,0e1h,023h,05eh,023h,056h,023h,046h,021h,031h,0e0h,0cbh,0ceh	; 6550  #~20.#^#V#F!1...
	defb 0e7h,0cbh,06fh,0c0h,0ddh,073h,00ah,0ddh,072h,006h,078h,032h,096h,0e2h,0cdh,08bh	; 6560  ..o..s..r.x2....
	defb 005h,078h,0e6h,080h,028h,002h,03eh,003h,032h,0d6h,0e2h,0c9h,000h,001h,094h,000h	; 6570  .x..(.>.2.......
	defb 037h,01eh,05fh,018h,000h,001h,0bah,000h,034h,022h,05ch,018h,000h,001h,0e7h,000h	; 6580  7._.....4"\.....
	defb 030h,029h,058h,018h,0e7h,000h,000h,001h,030h,02eh,055h,018h,0bah,000h,000h,001h	; 6590  0)X.....0.U.....
	defb 034h,032h,052h,018h,094h,000h,000h,001h,037h,038h,050h,018h,072h,000h,000h,001h	; 65a0  42R.....78P.r...
	defb 03ah,041h,036h,019h,053h,000h,000h,001h,03dh,047h,033h,019h,036h,000h,000h,001h	; 65b0  :A6.S...=G3.6...
	defb 03fh,04bh,032h,019h,01bh,000h,000h,001h,040h,050h,032h,019h,000h,000h,000h,001h	; 65c0  ?K2.....@P2.....
	defb 040h,054h,031h,019h,0e5h,0ffh,000h,001h,040h,059h,032h,019h,050h,00dh,033h,000h	; 65d0  @T1.....@Y2.P.3.
	defb 0bbh,0ffh,0e4h,025h,003h,0e9h,025h,0ech,025h,08ah,01ah,089h,032h,01ah,008h,021h	; 65e0  ...%..%.%...2..!
	defb 000h,000h,0c9h,0ddh,06eh,012h,0ddh,066h,013h,0afh,0edh,052h,038h,0f1h,006h,003h	; 65f0  ....n..f...R8...
	defb 0ddh,07eh,011h,017h,0edh,06ah,010h,0fbh,0e5h,07ch,0cdh,027h,026h,04fh,0cdh,01eh	; 6600  .~...j...|.'&O..
	defb 026h,07ch,007h,007h,007h,007h,0cdh,01eh,026h,0b4h,06fh,061h,0d1h,0c9h,026h,000h	; 6610  &|......&.oa..&.
	defb 054h,05dh,029h,029h,019h,029h,0c9h,00eh,0ffh,00ch,0d6h,00ah,030h,0fbh,0c6h,00ah	; 6620  T])).)......0...
	defb 0cbh,021h,0cbh,021h,0cbh,021h,0cbh,021h,0b1h,0c9h,011h,000h,000h,0c9h,0efh,0edh	; 6630  .!.!.!.!........
	defb 05bh,0cah,0e2h,0c8h,03ah,033h,0e0h,0cbh,05fh,028h,0efh,0cbh,046h,0c0h,0cfh,0feh	; 6640  [...:3.._(..F...
	defb 002h,020h,00ch,0ddh,05eh,012h,0ddh,056h,013h,021h,000h,0fch,019h,030h,0dbh,021h	; 6650  . ..^..V.!...0.!
	defb 041h,024h,0d7h,0e5h,021h,055h,024h,0d7h,044h,04dh,0e1h,0edh,05bh,0b6h,0e2h,0e5h	; 6660  A$..!U$.DM..[...
	defb 0afh,067h,06fh,019h,0ceh,000h,010h,0fbh,06ch,067h,0d1h,0edh,05ah,0fah,03ah,026h	; 6670  .go.....lg..Z.:&
	defb 00dh,020h,004h,0cbh,02ch,0cbh,01dh,011h,064h,000h,0afh,03dh,03ch,0edh,052h,030h	; 6680  . ..,...d..=<.R0
	defb 0fbh,019h,0cdh,027h,026h,057h,07dh,0cdh,027h,026h,05fh,0c9h,0dfh,0e6h,018h,0c8h	; 6690  ...'&W}.'&_.....
	defb 0afh,032h,0cfh,0e2h,02ah,0cch,0e2h,07dh,0c6h,001h,027h,06fh,07ch,0ceh,000h,027h	; 66a0  .2..*..}..'o|..'
	defb 067h,0e6h,00fh,0feh,006h,038h,00fh,07ch,0c6h,00ah,067h,027h,030h,008h,021h,038h	; 66b0  g....8.|..g'0.!8
	defb 0e0h,0cbh,0beh,0cbh,0b6h,0c9h,022h,0cch,0e2h,03eh,006h,032h,043h,0e0h,03ah,038h	; 66c0  ......"..>.2C.:8
	defb 0e0h,0cbh,077h,0c4h,0fdh,026h,03ah,038h,0e0h,0cbh,07fh,0c8h,02ah,0cch,0e2h,011h	; 66d0  ..w..&:8....*...
	defb 01dh,0e1h,006h,01ah,0d9h,011h,024h,025h,0cdh,012h,027h,021h,038h,0e0h,0cbh,0deh	; 66e0  ......$%..'!8...
	defb 0c9h,021h,037h,0e0h,0cbh,0feh,018h,0e4h,021h,037h,0e0h,0cbh,0f6h,02ah,0cch,0e2h	; 66f0  .!7.....!7...*..
	defb 011h,016h,0e1h,006h,01ah,0d9h,011h,024h,025h,0cdh,012h,027h,021h,038h,0e0h,0cbh	; 6700  .......$%..'!8..
	defb 0d6h,0c9h,0d9h,0afh,012h,013h,00eh,000h,03ah,034h,0e0h,017h,038h,020h,07ch,0cdh	; 6710  ........:4..8 |.
	defb 057h,027h,0afh,0cbh,041h,028h,003h,0d9h,07bh,0d9h,012h,013h,07ch,0cdh,05bh,027h	; 6720  W'..A(..{...|.['
	defb 00eh,001h,07dh,0cdh,057h,027h,0d9h,07ah,0d9h,012h,013h,07dh,018h,01dh,0afh,012h	; 6730  ..}.W'.z...}....
	defb 013h,07ch,0cdh,057h,027h,00eh,001h,07ch,0cdh,05bh,027h,0d9h,07ah,0d9h,012h,013h	; 6740  .|.W'..|.['.z...
	defb 07dh,0cdh,057h,027h,07dh,018h,004h,00fh,00fh,00fh,00fh,0e6h,00fh,020h,008h,0cbh	; 6750  }.W'}........ ..
	defb 041h,020h,004h,0afh,012h,013h,0c9h,00eh,001h,080h,012h,013h,0c9h,0e7h,0cbh,067h	; 6760  A .............g
	defb 006h,004h,0cch,0a7h,027h,0dfh,0cbh,0b6h,0cbh,0a6h,021h,038h,0e0h,0cbh,0a6h,0cbh	; 6770  ....'.....!8....
	defb 0b6h,0cdh,0b4h,027h,018h,017h,0e7h,0cbh,067h,006h,008h,0cch,0a7h,027h,0dfh,0cbh	; 6780  ...'....g....'..
	defb 0aeh,0cbh,09eh,021h,038h,0e0h,0cbh,0beh,0cbh,0aeh,0cdh,0d8h,027h,0ddh,0cbh,01fh	; 6790  ...!8.......'...
	defb 0d6h,021h,02fh,0e0h,0cbh,086h,0c9h,0efh,0cbh,046h,023h,023h,078h,028h,002h,007h	; 67a0  .!/......F##x(..
	defb 007h,0b6h,077h,0c9h,0cdh,03eh,026h,0d5h,021h,024h,0e1h,0cdh,014h,028h,03eh,03ch	; 67b0  ..w..>&.!$...(><
	defb 032h,048h,0e0h,0d1h,02ah,0d8h,0e2h,0cdh,00eh,028h,030h,001h,0ebh,022h,0d8h,0e2h	; 67c0  2H..*....(0.."..
	defb 011h,0eeh,0e2h,001h,005h,001h,018h,022h,0cdh,03eh,026h,0d5h,021h,028h,0e1h,0cdh	; 67d0  .......".>&.!(..
	defb 014h,028h,03eh,03ch,032h,049h,0e0h,0d1h,02ah,0dah,0e2h,0cdh,00eh,028h,030h,001h	; 67e0  .(><2I..*....(0.
	defb 0ebh,022h,0dah,0e2h,011h,0f1h,0e2h,001h,006h,002h,0cdh,036h,028h,0c0h,01ah,085h	; 67f0  .".........6(...
	defb 027h,012h,01bh,01ah,08ch,027h,012h,01bh,01ah,0ceh,000h,027h,012h,0c9h,07ch,0bah	; 6800  '....'.....'..|.
	defb 0c0h,07dh,0bbh,0c9h,00eh,000h,07ah,0feh,010h,0f5h,0cdh,097h,028h,07ah,0cdh,09bh	; 6810  .}....z.....(z..
	defb 028h,07bh,0cdh,097h,028h,00eh,001h,07bh,0cdh,09bh,028h,0f1h,0ddh,0cbh,000h,0a6h	; 6820  ({..(..{..(.....
	defb 0d8h,0ddh,0cbh,000h,0e6h,0c9h,03ah,02eh,0e0h,0a0h,0c0h,03ah,034h,0e0h,0cbh,07fh	; 6830  ......:....:4...
	defb 0c8h,03ah,0deh,0e2h,0b9h,0c9h,021h,035h,0e0h,0cbh,046h,0c8h,0cbh,066h,028h,009h	; 6840  .:....!5..F..f(.
	defb 021h,031h,0e0h,0cbh,0e6h,02bh,02bh,0cbh,0feh,021h,030h,0e0h,0cbh,0f6h,011h,0ech	; 6850  !1...++..!0.....
	defb 0e2h,021h,0e0h,0e2h,0cdh,07fh,028h,021h,037h,0e0h,0cbh,0d6h,0cdh,0f2h,016h,0c8h	; 6860  .!....(!7.......
	defb 011h,0efh,0e2h,021h,0e6h,0e2h,0cdh,07fh,028h,021h,037h,0e0h,0cbh,0deh,0c9h,00eh	; 6870  ...!....(!7.....
	defb 000h,0cdh,096h,028h,0cdh,092h,028h,0cdh,096h,028h,0cdh,092h,028h,0cdh,096h,028h	; 6880  ...(..(..(..(..(
	defb 00eh,001h,01ah,013h,018h,005h,01ah,00fh,00fh,00fh,00fh,0e6h,00fh,020h,008h,0cbh	; 6890  ............. ..
	defb 041h,020h,004h,036h,000h,023h,0c9h,00eh,001h,0c6h,01ah,077h,023h,0c9h,0ddh,0cbh	; 68a0  A .6.#.....w#...
	defb 000h,0eeh,0e7h,0cbh,0deh,0cbh,0e6h,0cbh,0b6h,0c9h,0cdh,0edh,016h,030h,008h,0cdh	; 68b0  .............0..
	defb 0d5h,028h,0c8h,0cbh,0a6h,018h,006h,0cdh,0f3h,028h,0c8h,0cbh,09eh,021h,038h,0e0h	; 68c0  .(.......(...!8.
	defb 0cbh,0a6h,0cbh,0aeh,0c9h,0e7h,0cbh,077h,0c8h,0dfh,0cbh,066h,0c8h,03ah,0c1h,0e3h	; 68d0  .......w...f.:..
	defb 0e6h,030h,0c8h,0ddh,021h,080h,0e1h,0cdh,00fh,029h,038h,005h,0ddh,07eh,010h,0a7h	; 68e0  .0..!....)8..~..
	defb 0c9h,0afh,0c9h,0e7h,0cbh,077h,0c8h,0dfh,0cbh,05eh,0c8h,03ah,0c2h,0e3h,0e6h,030h	; 68f0  .....w...^.:...0
	defb 0c8h,0ddh,021h,0f0h,0e1h,0cdh,00fh,029h,038h,0e7h,0ddh,07eh,010h,0a7h,0c9h,0e5h	; 6900  ..!....)8..~....
	defb 021h,006h,024h,0cdh,056h,007h,0e1h,0c9h,0cdh,03fh,029h,032h,0c3h,0e3h,021h,0f4h	; 6910  !.$.V....?)2..!.
	defb 0e2h,011h,0c3h,0e3h,001h,09fh,0e2h,0cdh,0a1h,029h,006h,000h,0cdh,06ah,029h,032h	; 6920  .........)...j)2
	defb 0c1h,0e3h,0cdh,0f2h,016h,0c8h,006h,040h,0cdh,06ah,029h,032h,0c2h,0e3h,0c9h,021h	; 6930  .......@.j)2...!
	defb 058h,029h,006h,006h,0dbh,0aah,0e6h,0f0h,0b6h,023h,0d3h,0aah,0dbh,0a9h,02fh,0a6h	; 6940  X).......#..../.
	defb 023h,07eh,023h,0c0h,010h,0eeh,0afh,0c9h,000h,001h,005h,000h,002h,002h,000h,004h	; 6950  #~#.............
	defb 008h,007h,080h,006h,007h,040h,009h,007h,010h,00fh,03eh,00fh,0d3h,0a0h,0dbh,0a2h	; 6960  .....@....>.....
	defb 0e6h,08fh,0b0h,0d3h,0a1h,03eh,00eh,0d3h,0a0h,0dbh,0a2h,02fh,0e6h,03fh,021h,02eh	; 6970  .....>...../.?!.
	defb 0e0h,028h,003h,0cbh,0e6h,0c9h,0cbh,066h,0c0h,0dbh,0aah,0e6h,0f0h,0f6h,008h,0d3h	; 6980  .(.....f........
	defb 0aah,0dbh,0a9h,02fh,00fh,00fh,047h,00fh,00fh,0e6h,018h,04fh,078h,0e6h,004h,0b1h	; 6990  .../..G....Ox...
	defb 0c9h,01ah,0e6h,00fh,0beh,077h,0c8h,002h,0c9h,0cdh,0edh,016h,0ddh,021h,080h,0e1h	; 69a0  .....w.......!..
	defb 0d8h,0ddh,021h,0f0h,0e1h,0c9h,021h,033h,0e0h,0cbh,0f6h,0c9h,03ah,080h,0e1h,0cbh	; 69b0  ..!...!3....:...
	defb 06fh,0c8h,021h,037h,0e0h,0cbh,0e6h,018h,00bh,03ah,0f0h,0e1h,0cbh,06fh,0c8h,021h	; 69c0  o.!7.....:...o.!
	defb 037h,0e0h,0cbh,0eeh,0cbh,067h,028h,005h,03eh,002h,032h,0feh,0e2h,0c3h,046h,028h	; 69d0  7....g(.>.2...F(
	defb 021h,041h,0e0h,07eh,0a7h,028h,012h,036h,000h,01fh,0f5h,0dch,02eh,015h,0f1h,01fh	; 69e0  !A.~.(.6........
	defb 0f5h,0dch,010h,015h,0f1h,01fh,0dch,011h,017h,021h,040h,0e0h,07eh,0a7h,028h,030h	; 69f0  .........!@.~.(0
	defb 036h,000h,01fh,0f5h,0dch,0c9h,029h,0f1h,01fh,0f5h,0dch,0bch,029h,0f1h,01fh,0f5h	; 6a00  6.....).....)...
	defb 0dch,0bbh,029h,0f1h,01fh,0f5h,0dch,0bbh,029h,0f1h,01fh,0f5h,0dch,0b6h,029h,0f1h	; 6a10  ..).....).....).
	defb 01fh,0f5h,0dch,0a9h,005h,0f1h,01fh,0f5h,0dch,09ch,026h,0f1h,01fh,0dch,0edh,024h	; 6a20  ..........&....$
	defb 0c9h,011h,040h,0e0h,021h,042h,0e0h,01ah,0a7h,006h,008h,0cch,04eh,02ah,013h,01ah	; 6a30  ..@.!B......N*..
	defb 0a7h,0c0h,021h,0c0h,0e3h,035h,0c0h,036h,03ch,021h,04ah,0e0h,006h,003h,07eh,0a7h	; 6a40  ..!..5.6<!J...~.
	defb 028h,004h,035h,020h,001h,037h,0cbh,011h,023h,010h,0f3h,079h,012h,0c9h,0cdh,0beh	; 6a50  (.5 .7..#..y....
	defb 02ah,018h,000h,079h,000h,0d3h,098h,010h,0fbh,0c9h,00eh,020h,008h,0cdh,09ah,02ah	; 6a60  *..y....... ...*
	defb 008h,043h,0cdh,064h,02ah,009h,015h,020h,0f3h,0c9h,0cdh,0beh,02ah,050h,041h,0cdh	; 6a70  .C.d*.. ....*PA.
	defb 0cah,02ah,015h,0f2h,07fh,02ah,0c9h,011h,020h,000h,0cdh,09ah,02ah,019h,079h,0d9h	; 6a80  .*...*.. ...*.y.
	defb 00eh,098h,047h,0cdh,0cah,02ah,0d9h,010h,0f1h,0c9h,07dh,0d3h,099h,07ch,0f6h,040h	; 6a90  ..G..*....}..|.@
	defb 0d3h,099h,0c9h,00eh,020h,0cdh,09ah,02ah,043h,008h,03ch,0d3h,098h,010h,0fbh,008h	; 6aa0  .... ..*C.<.....
	defb 009h,015h,020h,0f1h,0c9h,001h,082h,001h,0cdh,0d2h,02ah,0c3h,0e8h,03ch,07bh,0d3h	; 6ab0  .. .......*..<{.
	defb 099h,07ah,0f6h,040h,0d3h,099h,0c9h,021h,050h,0e0h,00eh,098h,0edh,0a3h,0c2h,0cah	; 6ac0  .z.@...!P.......
	defb 02ah,0c9h,079h,0d3h,099h,078h,0f6h,080h,0d3h,099h,0c9h,016h,003h,04eh,023h,046h	; 6ad0  *.y..x.......N#F
	defb 023h,0cdh,0d2h,02ah,015h,020h,0f6h,0c9h,021h,02fh,0e0h,011h,030h,0e0h,036h,000h	; 6ae0  #..*. ..!/..0.6.
	defb 0edh,0b0h,0c9h,0cdh,0dch,02ch,0cdh,09ah,026h,021h,03bh,02dh,0c3h,03bh,02ch,0cdh	; 6af0  .....,..&!;-.;,.
	defb 071h,02eh,0c8h,0fah,05ah,047h,0cdh,04dh,02ch,03ah,0f6h,0f7h,0b7h,01fh,0ceh,020h	; 6b00  q...ZG.M,:..... 
	defb 032h,047h,0c4h,02bh,0dch,02bh,0feh,02bh,01ah,02ch,03dh,02ch,063h,02ch,0c3h,036h	; 6b10  2G.+.+.+.,=,c,.6
	defb 0e7h,036h,024h,036h,013h,036h,07eh,02ch,092h,02ch,0a2h,036h,035h,036h,049h,036h	; 6b20  .6$6.6~,.,.656I6
	defb 000h,000h,0a3h,02ch,008h,037h,0d2h,02ch,0f0h,02ch,022h,02dh,052h,02dh,076h,02dh	; 6b30  ...,.7.,.,"-R-v-
	defb 0c6h,02dh,0f8h,02dh,01bh,02eh,050h,02eh,074h,02eh,0a5h,02eh,0e2h,02eh,03ch,02fh	; 6b40  .-.-..P.t.....</
	defb 079h,02fh,0b6h,02fh,0ech,02fh,03ch,037h,0e2h,035h,0ach,037h,0f1h,035h,0c3h,037h	; 6b50  y/././<7.5.7.5.7
	defb 004h,036h,0ddh,037h,012h,030h,016h,030h,02ch,030h,044h,030h,05ah,036h,05bh,030h	; 6b60  .6.7.0.0,0D0Z6[0
	defb 06eh,030h,08fh,030h,0adh,030h,0d3h,030h,0eah,030h,015h,031h,033h,031h,063h,031h	; 6b70  n0.0.0.0.0.131c1
	defb 084h,031h,09eh,031h,07ch,036h,0b2h,031h,0c3h,031h,05ah,037h,073h,037h,0ebh,031h	; 6b80  .1.1|6.1.1Z7s7.1
	defb 018h,032h,041h,032h,07ch,032h,0b1h,032h,0e4h,032h,017h,033h,000h,000h,03dh,033h	; 6b90  .2A2|2.2.2.3..=3
	defb 084h,037h,06bh,033h,096h,033h,0b7h,033h,009h,034h,051h,034h,061h,034h,098h,034h	; 6ba0  .7k3.3.3.4Q4a4.4
	defb 0d5h,034h,0f0h,034h,018h,035h,02eh,035h,054h,035h,05ah,035h,076h,035h,09eh,035h	; 6bb0  .4.4.5.5T5Z5v5.5
	defb 0cch,035h,093h,037h,010h,0c9h,001h,007h,047h,0ech,0e4h,0e0h,0e0h,0c0h,0c1h,0c3h	; 6bc0  .5.7....G.......
	defb 081h,042h,0fch,0f0h,005h,041h,00ch,005h,0c2h,080h,009h,000h,011h,042h,001h,003h	; 6bd0  .B...A.......B..
	defb 0c2h,007h,0c3h,003h,0c3h,001h,005h,049h,0f0h,0f0h,078h,078h,038h,03fh,03fh,01eh	; 6be0  .......I..xx8??.
	defb 008h,006h,041h,001h,003h,043h,060h,0e0h,0e0h,008h,042h,0c0h,0e0h,000h,011h,046h	; 6bf0  ..A..C`...B....F
	defb 001h,003h,007h,007h,007h,003h,009h,0c4h,078h,048h,070h,070h,078h,03ch,00ch,007h	; 6c00  ........xHppx<..
	defb 003h,001h,003h,041h,002h,00ah,0c2h,080h,004h,000h,010h,0c2h,001h,0c3h,003h,043h	; 6c10  ...A...........C
	defb 007h,006h,006h,0c3h,007h,0c4h,003h,001h,045h,0e8h,0e0h,0e0h,0e0h,0c0h,003h,043h	; 6c20  ........E......C
	defb 006h,007h,001h,002h,043h,080h,080h,00ch,009h,0c2h,080h,005h,000h,010h,044h,003h	; 6c30  ....C.........D.
	defb 007h,00fh,00eh,0c4h,00ch,0c2h,004h,0c3h,00ch,003h,043h,0f0h,0f0h,0e0h,003h,043h	; 6c40  ..........C....C
	defb 003h,003h,006h,005h,042h,001h,003h,004h,044h,030h,070h,0e0h,080h,005h,043h,080h	; 6c50  ....B...D0p...C.
	defb 0c0h,0e0h,000h,012h,0c2h,001h,0c3h,003h,041h,001h,008h,04dh,0f8h,0f8h,0e0h,0c0h	; 6c60  ........A..M....
	defb 0c0h,080h,087h,0c7h,0c5h,060h,060h,038h,01ch,002h,041h,002h,010h,000h,010h,044h	; 6c70  .....``8..A....D
	defb 03fh,00fh,001h,001h,00ch,082h,041h,07fh,00ch,043h,00fh,080h,080h,00ch,042h,0c0h	; 6c80  ?.....A..C....B.
	defb 0e0h,000h,010h,044h,03fh,00fh,001h,001h,00ch,082h,041h,07fh,00ch,043h,006h,080h	; 6c90  ...D?.....A..C..
	defb 080h,00eh,000h,03fh,041h,001h,008h,041h,010h,0c4h,01fh,0c3h,03fh,009h,050h,080h	; 6ca0  ...?A..A....?.P.
	defb 0e0h,0f0h,0f0h,0e0h,0e0h,0c0h,003h,003h,007h,007h,00fh,02fh,03fh,03fh,02fh,0c3h	; 6cb0  .........../??/.
	defb 060h,041h,0e0h,0c3h,0c0h,0c3h,08eh,048h,01ch,03ch,03ch,07ch,078h,0f8h,070h,010h	; 6cc0  `A.....H.<<|x.p.
	defb 005h,000h,015h,0c2h,007h,016h,0c3h,001h,007h,049h,006h,00ch,01ch,078h,0f0h,0f0h	; 6cd0  .........I...x..
	defb 0e0h,0e0h,0c0h,005h,0c2h,0c0h,032h,047h,018h,058h,070h,030h,030h,070h,070h,000h	; 6ce0  ......2G.Xp00pp.
	defb 005h,0c2h,001h,0c2h,003h,0c2h,007h,0c4h,00fh,045h,007h,018h,038h,078h,07fh,081h	; 6cf0  .........E..8x..
	defb 04bh,0feh,0feh,0fch,0fch,0f8h,0f0h,0f0h,0e0h,0e0h,0e0h,0c0h,010h,0c3h,007h,004h	; 6d00  K...............
	defb 043h,003h,003h,006h,004h,042h,010h,030h,020h,041h,080h,005h,043h,070h,0f0h,0e0h	; 6d10  C....B.0 A..Cp..
	defb 017h,000h,001h,0c6h,001h,002h,0c4h,001h,003h,043h,0c4h,0feh,0feh,082h,0c4h,0feh	; 6d20  .........C......
	defb 084h,041h,03eh,002h,041h,001h,00ch,0c3h,001h,043h,03bh,001h,001h,004h,0c2h,001h	; 6d30  .A>.A....C;.....
	defb 004h,043h,0c1h,0f3h,0f1h,00ah,0c2h,080h,014h,0c2h,080h,00ah,041h,080h,0c3h,0c0h	; 6d40  .C..........A...
	defb 010h,000h,006h,041h,0c0h,0c3h,0e0h,0c2h,0c0h,01eh,046h,030h,03ch,01eh,00fh,007h	; 6d50  ...A......F0<...
	defb 007h,00eh,042h,0c0h,0e0h,02ah,046h,001h,003h,003h,007h,01eh,03ch,00ah,046h,080h	; 6d60  ..B..*F.....<.F.
	defb 080h,004h,00ch,00ch,004h,000h,046h,002h,004h,00ch,01ch,03fh,03fh,0c3h,07fh,0c2h	; 6d70  ......F....??...
	defb 0feh,0c2h,0f8h,0c3h,0f0h,002h,046h,020h,020h,0e0h,0e0h,0c0h,080h,008h,041h,001h	; 6d80  ......F  .....A.
	defb 0c3h,003h,006h,046h,001h,007h,007h,00fh,00fh,00ch,082h,043h,0d3h,0d0h,010h,004h	; 6d90  ...F.......C....
	defb 041h,01fh,083h,043h,0e3h,083h,003h,00dh,043h,003h,003h,006h,00ch,042h,0c0h,080h	; 6da0  A..C....C....B..
	defb 002h,042h,080h,0f0h,081h,041h,07fh,006h,046h,080h,0e0h,0f0h,0fch,08ch,080h,001h	; 6db0  .B...A..F.......
	defb 043h,080h,0e0h,0e0h,00ch,000h,00ah,046h,001h,003h,007h,00fh,00fh,01fh,006h,04ah	; 6dc0  C......F.......J
	defb 00fh,03eh,07eh,0feh,0fch,0fch,0feh,0feh,0f0h,0e0h,017h,0c3h,001h,0c2h,003h,0c2h	; 6dd0  .>~.............
	defb 001h,0c2h,003h,006h,04ah,0c0h,0e0h,0f8h,0f8h,0e0h,0e0h,0c0h,0c0h,080h,080h,014h	; 6de0  ....J...........
	defb 045h,078h,0fch,03ch,01ch,004h,017h,000h,00ch,044h,003h,00fh,03fh,03fh,00bh,041h	; 6df0  Ex.<.....D..??.A
	defb 07fh,081h,043h,0feh,0fch,0fch,01dh,043h,001h,003h,003h,00ch,044h,080h,080h,0c0h	; 6e00  ..C....C....D...
	defb 0e0h,01ah,046h,040h,0f0h,078h,078h,038h,010h,010h,000h,017h,041h,001h,018h,043h	; 6e10  ..F@.xx8....A..C
	defb 03eh,03ch,030h,005h,045h,003h,007h,00fh,00fh,01fh,0c3h,01ch,0c2h,0feh,081h,0c3h	; 6e20  ><0.E...........
	defb 07fh,082h,043h,0feh,03ch,010h,009h,043h,080h,0c0h,0c0h,011h,044h,001h,0c3h,0e0h	; 6e30  ..C.<..C....D...
	defb 0c0h,001h,0c3h,001h,007h,049h,0e0h,0e0h,0f0h,0f0h,070h,0f0h,0e0h,0c0h,0c0h,000h	; 6e40  .....I....p.....
	defb 011h,0c4h,007h,042h,003h,001h,019h,041h,003h,004h,043h,004h,006h,007h,008h,043h	; 6e50  ...B...A..C....C
	defb 0c0h,0c0h,0e0h,0c5h,0f8h,0c6h,0fch,041h,044h,011h,043h,038h,038h,018h,00bh,042h	; 6e60  .......AD.C88..B
	defb 038h,07ch,010h,000h,030h,042h,01ch,018h,004h,0c2h,001h,0c2h,003h,0c6h,007h,0c2h	; 6e70  8|..0B..........
	defb 07eh,0c3h,07fh,082h,042h,07fh,032h,00ah,044h,080h,080h,0c0h,080h,010h,049h,080h	; 6e80  ~...B.2.D.....I.
	defb 0c1h,0e0h,0c0h,080h,001h,001h,003h,003h,006h,049h,060h,0f0h,0f0h,0f0h,070h,0e0h	; 6e90  .........I`...p.
	defb 0e0h,0c0h,080h,001h,000h,011h,048h,006h,00fh,00fh,01fh,01fh,00fh,01fh,070h,0c4h	; 6ea0  ......H.......p.
	defb 0e0h,003h,0c6h,001h,00ah,058h,0dfh,0c1h,0c0h,0c0h,080h,080h,0f0h,0e0h,00fh,01fh	; 6eb0  .....X..........
	defb 01fh,01fh,01eh,07ch,07ch,0f8h,012h,01eh,03ch,0fch,0f8h,0f0h,0e0h,080h,018h,043h	; 6ec0  ...||...<......C
	defb 0edh,0e0h,0c0h,005h,041h,0feh,082h,046h,0c7h,007h,007h,003h,001h,0c0h,00bh,0c4h	; 6ed0  ....A..F........
	defb 080h,000h,00ah,042h,031h,020h,0c3h,060h,003h,04bh,00fh,01fh,03fh,07fh,07fh,07fh	; 6ee0  ...B1 .`.K..?...
	defb 070h,060h,0e0h,0e0h,060h,006h,047h,001h,001h,003h,003h,002h,002h,003h,001h,044h	; 6ef0  p`..`.G........D
	defb 01fh,01fh,007h,001h,001h,046h,01fh,03fh,0f0h,0e0h,0c0h,080h,002h,04eh,08fh,09fh	; 6f00  .....F.?.....N..
	defb 01fh,01fh,09fh,0f8h,0f8h,078h,028h,0f8h,0f8h,0f0h,0e0h,080h,017h,047h,002h,00eh	; 6f10  .....x(......G..
	defb 00ch,0d6h,006h,007h,007h,004h,042h,0fch,0feh,081h,043h,0efh,007h,003h,004h,044h	; 6f20  ......B...C....D
	defb 080h,0c0h,0fch,01ch,005h,045h,080h,0c0h,0e0h,0f0h,030h,000h,00ah,0c4h,001h,002h	; 6f30  .....E....0.....
	defb 046h,003h,00fh,01fh,03fh,07fh,07fh,082h,048h,0feh,0fch,0fch,0feh,0feh,0feh,0f0h	; 6f40  F...?...H.......
	defb 040h,018h,04ah,001h,003h,003h,001h,001h,001h,00eh,03fh,0c0h,080h,002h,043h,080h	; 6f50  @.J.......?...C.
	defb 0c0h,080h,019h,04dh,038h,070h,0f0h,0f8h,07ch,03eh,01fh,07fh,0fbh,0f8h,0f0h,0e0h	; 6f60  ...M8p..|>......
	defb 080h,008h,044h,00eh,0feh,0f0h,0e0h,007h,000h,012h,047h,010h,018h,00ch,00fh,007h	; 6f70  ..D.......G.....
	defb 007h,001h,00bh,045h,01ch,01ah,007h,003h,002h,007h,082h,046h,06fh,007h,013h,070h	; 6f80  ...E.......Fo..p
	defb 0f8h,0f8h,004h,044h,001h,003h,007h,00fh,003h,045h,020h,030h,0f8h,0fch,0feh,082h	; 6f90  ...D.....E 0....
	defb 041h,07fh,082h,042h,07fh,01fh,00bh,0c4h,080h,002h,042h,0f8h,0e0h,0c3h,0c0h,008h	; 6fa0  A..B......B.....
	defb 043h,080h,0e0h,0efh,010h,000h,003h,044h,003h,00fh,01ch,008h,009h,043h,001h,00fh	; 6fb0  C......D.....C..
	defb 07fh,081h,041h,0e0h,00fh,045h,010h,022h,076h,07ch,038h,017h,0cah,07fh,041h,0feh	; 6fc0  ..A..E."v|8...A.
	defb 083h,042h,0fch,0f8h,00ch,041h,080h,003h,0c4h,080h,00ah,04ah,003h,007h,080h,0c0h	; 6fd0  .B...A.....J....
	defb 0c0h,0e0h,0e0h,070h,070h,030h,005h,043h,080h,0c0h,0e0h,000h,002h,0c5h,001h,002h	; 6fe0  ...pp0.C........
	defb 0c5h,001h,002h,041h,01eh,08ch,041h,08fh,002h,043h,07fh,07fh,038h,00dh,041h,0e1h	; 6ff0  ...A..A..C..8.A.
	defb 00ch,041h,070h,082h,001h,0c2h,080h,006h,0c5h,080h,012h,041h,080h,00dh,0c2h,080h	; 7000  .Ap........A....
	defb 010h,000h,03fh,03fh,002h,000h,01fh,041h,020h,019h,047h,00eh,00ch,02eh,03eh,03eh	; 7010  ..??...A .G...>>
	defb 038h,0d8h,017h,046h,07ch,0feh,0f0h,0f2h,0d0h,040h,023h,000h,01eh,042h,010h,008h	; 7020  8..F|....@#..B..
	defb 018h,048h,00eh,00ch,02eh,03eh,03eh,038h,068h,0f0h,016h,046h,07ch,0feh,0f0h,0f2h	; 7030  .H...>>8h..F|...
	defb 0d0h,040h,024h,000h,01fh,041h,080h,018h,048h,00eh,00ch,02eh,03eh,03eh,038h,078h	; 7040  .@$..A..H...>>8x
	defb 078h,016h,046h,07ch,0feh,0f0h,0f2h,0d0h,040h,024h,000h,03fh,018h,046h,0c0h,0c3h	; 7050  x.F|....@$.?.F..
	defb 0c3h,0e7h,0eeh,00ch,011h,0c2h,001h,00ch,044h,0c2h,0c6h,0c6h,086h,000h,009h,043h	; 7060  ........D......C
	defb 006h,007h,007h,00fh,045h,080h,0c0h,0e0h,077h,07fh,029h,045h,01ch,034h,03ch,07ch	; 7070  ....E...w.)E.4<|
	defb 07ch,082h,00fh,041h,080h,007h,046h,078h,0fch,0e0h,0c8h,0c0h,080h,013h,000h,01eh	; 7080  |..A..Fx........
	defb 042h,003h,00fh,01ah,045h,003h,00fh,00fh,00fh,00ch,00bh,046h,003h,01fh,0feh,0f8h	; 7090  B...E......F....
	defb 0e0h,0c0h,009h,043h,070h,0f0h,0c0h,00eh,042h,080h,0c0h,014h,000h,00eh,0c2h,001h	; 70a0  ...Cp...B.......
	defb 00ah,041h,003h,001h,044h,040h,080h,081h,087h,01bh,045h,01eh,03fh,07fh,07eh,038h	; 70b0  .A..D@....E.?.~8
	defb 008h,048h,001h,0c7h,00fh,03eh,07ch,0f0h,0e0h,0c0h,005h,045h,018h,030h,040h,0c0h	; 70c0  .H...>|....E.0@.
	defb 080h,026h,000h,01eh,041h,003h,081h,01bh,042h,01eh,07fh,081h,041h,0fch,00ah,045h	; 70d0  .&..A...B...A..E
	defb 002h,007h,07fh,0f8h,0e0h,00ch,0c2h,0c0h,024h,000h,017h,045h,00ch,03ch,01fh,01fh	; 70e0  ........$..E.<..
	defb 00ch,002h,042h,001h,01fh,015h,044h,01eh,03fh,033h,003h,002h,044h,003h,00fh,00fh	; 70f0  ..B...D.?3..D...
	defb 00eh,00ah,0c3h,040h,044h,060h,07eh,0feh,0feh,016h,048h,070h,070h,0b8h,0b8h,0bch	; 7100  ...@D`~...Hpp...
	defb 0bch,09ch,080h,012h,000h,03bh,045h,007h,00fh,00fh,00fh,007h,00ah,046h,001h,007h	; 7110  .....;E......F..
	defb 00fh,01fh,03eh,0fch,004h,048h,004h,01eh,00ch,01eh,078h,0f0h,0e0h,0c0h,00fh,0c4h	; 7120  ..>..H....x.....
	defb 0c0h,011h,000h,015h,045h,00ch,03dh,01fh,01fh,00ch,002h,044h,001h,00fh,00eh,01ch	; 7130  ....E.=....D....
	defb 013h,044h,01eh,03fh,033h,002h,002h,044h,003h,00fh,00fh,00eh,00ah,049h,040h,040h	; 7140  .D.?3..D.....I@@
	defb 060h,0e0h,0f2h,0feh,0feh,0feh,07eh,014h,048h,070h,070h,0b0h,0b8h,0bch,09ch,01eh	; 7150  `.....~.Hpp.....
	defb 00ch,014h,000h,00fh,041h,001h,00dh,041h,003h,082h,029h,045h,00eh,01ch,00eh,03eh	; 7160  ....A..A..)E...>
	defb 0feh,082h,00ah,046h,010h,038h,018h,01ch,0fch,0fch,007h,046h,078h,0feh,0f0h,0e2h	; 7170  ...F.8.....Fx...
	defb 0f0h,0c0h,013h,000h,01eh,042h,003h,00fh,018h,0c4h,001h,00dh,047h,00ch,018h,05eh	; 7180  .....B......G..^
	defb 07eh,07eh,0fch,0fch,017h,046h,0f8h,0fch,0f0h,0e4h,0a0h,080h,013h,000h,03ah,0c4h	; 7190  ~~...F........:.
	defb 001h,00dh,045h,00ch,018h,05eh,07eh,07eh,019h,046h,0f8h,0fch,0f0h,0e4h,0a0h,080h	; 71a0  ..E..^~~.F......
	defb 011h,000h,03fh,00dh,044h,001h,003h,001h,003h,01ah,046h,00eh,03fh,03eh,03ch,03eh	; 71b0  ..?.D.....F.?><>
	defb 01ch,010h,000h,00ch,044h,003h,007h,01fh,07fh,008h,044h,00eh,00eh,03eh,03fh,084h	; 71c0  ....D.....D..>?.
	defb 017h,045h,03eh,070h,070h,040h,040h,00ch,042h,003h,007h,081h,045h,0feh,0f8h,0e0h	; 71d0  .E>pp@@.B...E...
	defb 0c0h,080h,006h,045h,00ch,01eh,0fch,0e0h,080h,025h,000h,011h,045h,006h,00ch,00eh	; 71e0  ...E.....%..E...
	defb 01ch,018h,008h,042h,005h,007h,012h,042h,003h,001h,003h,0c4h,001h,0c3h,003h,041h	; 71f0  ...B...B.......A
	defb 002h,00fh,0c2h,0c0h,010h,042h,0feh,07fh,082h,041h,07fh,081h,046h,0f0h,0e0h,0c0h	; 7200  .....B...A..F...
	defb 0c0h,080h,080h,006h,0c3h,080h,00bh,000h,01ch,044h,040h,070h,038h,038h,010h,0c2h	; 7210  .........D@p88..
	defb 001h,004h,047h,003h,007h,00fh,00fh,01ch,038h,030h,00ah,044h,010h,030h,038h,018h	; 7220  ..G.....80.D.08.
	defb 015h,083h,041h,0f3h,082h,043h,0f8h,0e0h,0c0h,008h,044h,080h,0c0h,0c0h,080h,00bh	; 7230  ..A..C....D.....
	defb 000h,00bh,045h,004h,007h,003h,003h,001h,00eh,0c2h,080h,009h,043h,001h,003h,003h	; 7240  ..E.........C...
	defb 004h,04bh,001h,003h,003h,007h,01fh,03fh,07eh,078h,0e0h,0c0h,080h,005h,041h,018h	; 7250  .K.....?~x....A.
	defb 008h,044h,020h,038h,01ch,00ch,013h,04ah,0e7h,0f1h,0e0h,0c1h,083h,007h,007h,00eh	; 7260  .D 8...J........
	defb 01ch,018h,006h,046h,0f0h,0f0h,070h,0e0h,0c0h,080h,00ah,000h,005h,042h,006h,004h	; 7270  ...F..p......B..
	defb 0c4h,006h,01bh,042h,003h,001h,008h,0c4h,001h,042h,01fh,07fh,081h,041h,0fch,008h	; 7280  ...B.....B...A..
	defb 041h,00ch,00ah,042h,002h,003h,00eh,0c2h,0e0h,003h,047h,0f3h,0f1h,0e0h,0e0h,0c1h	; 7290  A..B......G.....
	defb 0c1h,081h,0c5h,001h,004h,043h,0f0h,0f0h,070h,0c3h,0e0h,0c2h,0c0h,0c3h,080h,005h	; 72a0  .....C..p.......
	defb 000h,001h,045h,001h,002h,007h,00eh,004h,00bh,041h,080h,010h,041h,001h,00dh,047h	; 72b0  ..E......A..A..G
	defb 001h,001h,0f1h,0fdh,07fh,01fh,007h,009h,041h,018h,01bh,043h,01ch,07ch,060h,001h	; 72c0  ........A..C.|`.
	defb 041h,0e7h,081h,045h,0e7h,0e3h,0c0h,0c0h,080h,009h,043h,080h,0c0h,0c0h,0c6h,0e0h	; 72d0  A..E......C.....
	defb 0c4h,060h,003h,000h,045h,001h,003h,007h,006h,004h,00bh,041h,080h,001h,041h,080h	; 72e0  .`..E......A..A.
	defb 01dh,048h,001h,0c1h,061h,079h,03fh,01fh,00fh,007h,008h,041h,030h,00eh,041h,003h	; 72f0  .H..ay?....A0.A.
	defb 00dh,044h,0e0h,0e0h,080h,0ceh,081h,048h,0efh,0e7h,0c3h,0c3h,087h,087h,007h,007h	; 7300  .D.....H........
	defb 0c5h,003h,004h,0c4h,080h,009h,000h,010h,044h,030h,060h,0e0h,0c0h,01ch,048h,001h	; 7310  ........D0`...H.
	defb 019h,01ch,00eh,007h,003h,003h,001h,016h,042h,02eh,03eh,010h,043h,0fch,0fch,0feh	; 7320  ........B.>.C...
	defb 0c3h,0eeh,044h,0feh,0dch,01ch,01ch,0c4h,018h,041h,010h,011h,000h,010h,0c2h,001h	; 7330  ..D......A......
	defb 0c5h,003h,0c3h,00fh,042h,007h,001h,01bh,046h,010h,030h,030h,038h,03eh,00eh,003h	; 7340  ....B...F.008>..
	defb 0c7h,07fh,044h,03fh,01ch,010h,010h,005h,0c2h,0c0h,0c3h,080h,00bh,0c7h,080h,049h	; 7350  ..D?...........I
	defb 0c0h,0e2h,0eeh,0eeh,0fch,07ch,07ch,038h,018h,010h,000h,001h,045h,018h,020h,030h	; 7360  .....||8....E. 0
	defb 070h,060h,007h,043h,020h,02eh,03eh,010h,04fh,003h,001h,01fh,00fh,001h,001h,003h	; 7370  p`.C .>.O.......
	defb 007h,007h,00fh,00eh,01ch,018h,018h,010h,001h,049h,0f8h,0fch,0feh,0feh,0feh,0fch	; 7380  .........I......
	defb 0e0h,0c0h,080h,03fh,008h,000h,01ch,046h,030h,070h,060h,060h,001h,001h,00eh,04dh	; 7390  ...?...F0p``...M
	defb 0f0h,0f0h,0e0h,0e0h,060h,0f0h,0f0h,0f0h,070h,060h,060h,060h,040h,003h,043h,020h	; 73a0  ....`...p```@.C 
	defb 0e0h,0c0h,01dh,041h,0c0h,01fh,000h,00ah,046h,003h,007h,01fh,01fh,00fh,003h,008h	; 73b0  ...A....F.......
	defb 042h,003h,01fh,081h,0c3h,0feh,081h,042h,0feh,003h,001h,04ah,001h,003h,007h,00fh	; 73c0  B......B...J....
	defb 00fh,01fh,01fh,01fh,01ch,018h,004h,0c3h,0e0h,0c3h,0c0h,0c4h,080h,001h,0c3h,001h	; 73d0  ................
	defb 002h,041h,078h,0c4h,070h,04ah,073h,07fh,07eh,0f8h,0feh,0f8h,0f8h,0f0h,0e0h,080h	; 73e0  .Ax.pJs.~.......
	defb 001h,046h,00ch,00ch,01ch,018h,038h,010h,011h,045h,001h,007h,001h,007h,007h,008h	; 73f0  .F....8..E......
	defb 041h,0c0h,0c5h,0e0h,042h,0c0h,080h,004h,000h,00ah,046h,00fh,01fh,07fh,07fh,03fh	; 7400  A...B.....F....?
	defb 00fh,009h,041h,007h,081h,0c3h,0feh,081h,04dh,0feh,003h,007h,00fh,01fh,01fh,03eh	; 7410  ..A.....M......>
	defb 03eh,07eh,07ch,07ch,070h,060h,004h,043h,0c0h,080h,080h,004h,0c2h,001h,002h,0c3h	; 7420  >~||p`.C........
	defb 001h,004h,047h,001h,003h,003h,061h,0e1h,0c3h,0f7h,081h,045h,0feh,0fch,0f8h,0e0h	; 7430  ..G...a....E....
	defb 080h,001h,0c3h,0e0h,0c3h,0c0h,0c2h,080h,00ch,045h,03ch,01eh,01eh,03ch,008h,017h	; 7440  .........E<..<..
	defb 000h,013h,0c2h,001h,01bh,0c3h,001h,00fh,043h,070h,0f0h,080h,01bh,0c3h,080h,01dh	; 7450  ........Cp......
	defb 000h,0c5h,01fh,041h,00fh,00ah,044h,0f0h,0f0h,0e0h,0c0h,012h,043h,01ch,01bh,003h	; 7460  ...A..D.....C...
	defb 007h,049h,00fh,00fh,01fh,03fh,0feh,0f0h,060h,0c0h,080h,00eh,043h,001h,003h,001h	; 7470  .I...?..`...C...
	defb 00bh,044h,01ch,018h,0f0h,0a0h,007h,043h,0f0h,0f8h,0fch,081h,044h,07fh,039h,00ch	; 7480  .D.....C....D.9.
	defb 006h,00ch,043h,080h,0e0h,060h,009h,000h,0c5h,07fh,041h,03eh,004h,042h,002h,003h	; 7490  ..C..`....A>.B..
	defb 004h,043h,0fch,0c6h,080h,006h,044h,0c0h,0c0h,08bh,00fh,008h,041h,001h,0c4h,003h	; 74a0  .C....D.....A...
	defb 041h,001h,005h,043h,003h,039h,07fh,083h,046h,08fh,00eh,00eh,00ch,00ch,004h,00fh	; 74b0  A..C.9..F.......
	defb 0c2h,080h,013h,049h,0f0h,0f0h,0f8h,0fch,0fch,08eh,006h,003h,001h,00fh,044h,080h	; 74c0  ...I..........D.
	defb 0c0h,070h,050h,004h,000h,015h,043h,038h,0f8h,0e0h,018h,0c2h,01ch,0c3h,018h,00eh	; 74d0  .pP...C8........
	defb 045h,008h,00eh,007h,003h,003h,018h,0c2h,003h,0c2h,006h,00ch,041h,080h,00fh,000h	; 74e0  E...........A...
	defb 01dh,043h,0a0h,078h,038h,015h,049h,003h,007h,00fh,00fh,01eh,038h,030h,060h,040h	; 74f0  .C.x8.I.....80`@
	defb 00fh,043h,005h,007h,003h,00eh,0c2h,0c0h,0c3h,07ch,0c2h,07eh,043h,0feh,0eeh,0ceh	; 7500  .C.......|.~C...
	defb 0c2h,00eh,0c3h,006h,041h,002h,012h,000h,015h,043h,00eh,03eh,038h,018h,041h,007h	; 7510  ....A....C.>8.A.
	defb 0c4h,006h,00ch,045h,008h,00fh,007h,003h,003h,01ah,0c2h,006h,01eh,000h,008h,045h	; 7520  ...E...........E
	defb 080h,0e0h,0e0h,060h,060h,014h,048h,003h,007h,00fh,00fh,01ch,038h,030h,060h,007h	; 7530  ...``.H.....80`.
	defb 044h,0f0h,0e0h,0c0h,080h,01eh,043h,038h,0f8h,0c0h,00bh,041h,001h,00fh,043h,080h	; 7540  D.....C8...A..C.
	defb 0c0h,0c0h,00dh,000h,03fh,011h,041h,018h,02fh,000h,030h,044h,01fh,00fh,007h,003h	; 7550  ....?.A./.0D....
	defb 018h,043h,010h,01fh,00fh,011h,04dh,080h,080h,0c0h,0c0h,0e0h,0e0h,0e0h,0f0h,0f0h	; 7560  .C....M.........
	defb 070h,038h,018h,00ch,013h,000h,01ch,042h,0e8h,0f8h,012h,042h,00fh,01fh,0c6h,01ch	; 7570  p8.....B...B....
	defb 0c4h,018h,041h,010h,01eh,043h,018h,0f0h,0e0h,002h,048h,0cfh,00fh,00fh,00eh,007h	; 7580  ..A..C....H.....
	defb 007h,003h,001h,00dh,047h,080h,0c0h,0c0h,0e0h,060h,030h,020h,004h,000h,004h,044h	; 7590  ....G....`0 ...D
	defb 003h,00fh,00eh,008h,02ah,042h,007h,01fh,081h,041h,0fch,00ah,041h,018h,009h,0c2h	; 75a0  ....*B...A..A...
	defb 00fh,00eh,0c2h,080h,004h,04ah,0e7h,0f3h,0e0h,0c0h,080h,001h,001h,003h,007h,006h	; 75b0  .....J..........
	defb 006h,048h,0f0h,0f8h,078h,078h,0f0h,0e0h,0c0h,080h,008h,000h,01bh,045h,006h,007h	; 75c0  .H..xx.......E..
	defb 01fh,03eh,00eh,010h,082h,041h,07fh,0c6h,03fh,0c2h,01eh,0c2h,018h,023h,0c6h,080h	; 75d0  .>...A..?....#..
	defb 01ah,000h,01ch,0c4h,001h,042h,090h,09ch,0c8h,0fch,0c4h,0f8h,042h,0fch,0f0h,010h	; 75e0  .....B......B...
	defb 000h,01bh,0c5h,001h,0c2h,08ch,0c8h,0fch,043h,0f8h,0fch,0feh,082h,041h,0feh,00dh	; 75f0  ........C....A..
	defb 041h,080h,002h,000h,01ch,0c4h,001h,0c2h,084h,0c8h,0fch,0c3h,0f8h,043h,0fch,0feh	; 7600  A............C..
	defb 0fch,010h,000h,010h,044h,03fh,00fh,001h,001h,00ch,082h,041h,07fh,00ch,043h,00ch	; 7610  ....D?.....A..C.
	defb 080h,080h,00eh,000h,020h,045h,07eh,07fh,03fh,007h,001h,00ah,046h,00ch,0c0h,0e0h	; 7620  .... E~.?...F...
	defb 0f0h,0f0h,0e0h,00bh,000h,020h,045h,07eh,07fh,03fh,007h,001h,00ah,046h,001h,0c0h	; 7630  ..... E~.?...F..
	defb 0e0h,0f0h,0f0h,0e0h,009h,042h,0c0h,0e0h,000h,020h,045h,07eh,07fh,03fh,007h,001h	; 7640  .....B... E~.?..
	defb 00ah,046h,002h,0c0h,0e0h,0f0h,0f0h,0e0h,00bh,000h,018h,046h,038h,03ch,00eh,006h	; 7650  .F.........F8<..
	defb 002h,001h,01bh,0c4h,001h,00ch,047h,00ch,018h,00eh,03eh,03eh,0f8h,0fdh,00fh,041h	; 7660  ......G...>>...A
	defb 080h,007h,047h,078h,0fch,0f0h,0e4h,0f0h,0c0h,0c0h,012h,000h,01fh,041h,083h,00eh	; 7670  ..Gx.........A..
	defb 041h,001h,00dh,044h,078h,0fch,0fch,07ch,00ch,044h,001h,003h,03fh,0feh,007h,043h	; 7680  A..Dx..|.D..?..C
	defb 002h,001h,001h,001h,044h,060h,0e0h,0c0h,080h,019h,045h,00eh,01eh,01fh,01fh,00eh	; 7690  ....D`....E.....
	defb 003h,000h,010h,04bh,001h,001h,003h,007h,007h,00eh,00fh,007h,003h,001h,001h,005h	; 76a0  ...K............
	defb 044h,0e8h,0e0h,0e0h,0c0h,003h,041h,003h,001h,044h,080h,080h,0e0h,060h,002h,041h	; 76b0  D.....A..D...`.A
	defb 00ch,010h,000h,010h,04bh,001h,001h,003h,007h,007h,00eh,00fh,007h,003h,001h,001h	; 76c0  ....K...........
	defb 005h,044h,0e8h,0e0h,0e0h,0c0h,003h,041h,003h,001h,044h,080h,080h,0e0h,060h,002h	; 76d0  .D.....A..D...`.
	defb 041h,001h,00eh,042h,0c0h,0e0h,000h,010h,04bh,001h,001h,003h,007h,007h,00eh,00fh	; 76e0  A..B....K.......
	defb 007h,003h,001h,001h,005h,044h,0e8h,0e0h,0e0h,0c0h,003h,041h,003h,001h,044h,080h	; 76f0  .....D.....A..D.
	defb 080h,0e0h,060h,002h,041h,002h,010h,000h,010h,0c3h,003h,042h,007h,001h,00dh,044h	; 7700  ..`.A......B...D
	defb 003h,007h,03fh,070h,00ah,044h,03ch,0fch,0fch,0c0h,00ch,044h,0e0h,0f0h,0f8h,0feh	; 7710  ..?p.D<....D....
	defb 081h,045h,07fh,03fh,01fh,01eh,008h,00bh,0c3h,080h,010h,045h,001h,007h,007h,003h	; 7720  .E.?.......E....
	defb 001h,00bh,048h,080h,0c0h,0c0h,0e0h,0f0h,0f8h,078h,038h,000h,011h,046h,001h,003h	; 7730  ..H......x8..F..
	defb 023h,027h,03fh,03fh,0c5h,01fh,041h,010h,013h,045h,03eh,03eh,03ch,01ch,018h,007h	; 7740  #'??..A..E>><...
	defb 044h,00fh,01fh,01fh,01eh,007h,0c5h,080h,034h,000h,006h,046h,038h,03ch,00eh,007h	; 7750  D.......4..F8<..
	defb 003h,003h,00eh,046h,080h,0c0h,0e0h,0f0h,07ch,07eh,01ah,044h,078h,03ch,01ch,00ch	; 7760  ...F....|~.Dx<..
	defb 03fh,003h,000h,01ch,044h,030h,03ch,03fh,01fh,01ah,044h,01eh,03fh,00fh,003h,011h	; 7770  ?...D0<?..D.?...
	defb 041h,0c0h,030h,000h,03fh,015h,045h,002h,00eh,00eh,00ch,00ch,017h,0c2h,01ch,0c3h	; 7780  A.0.?.E.........
	defb 00ch,00bh,000h,019h,0c4h,001h,013h,046h,01eh,01eh,00fh,00fh,007h,003h,0c3h,001h	; 7790  .......F........
	defb 00fh,045h,040h,0c0h,0c0h,080h,080h,016h,0c6h,080h,017h,000h,01bh,041h,001h,001h	; 77a0  .E@..........A..
	defb 0c3h,001h,044h,010h,01ch,01ch,03ch,0c5h,0fch,047h,0f0h,0c0h,018h,078h,0f8h,0fch	; 77b0  ..D...<..G...x..
	defb 0f0h,010h,000h,01bh,041h,001h,001h,0c3h,001h,044h,010h,01ch,01ch,03ch,0c5h,0fch	; 77c0  ....A....D...<..
	defb 044h,0f0h,0c0h,01ch,07eh,082h,041h,0feh,00dh,041h,080h,002h,000h,01bh,041h,001h	; 77d0  D...~.A..A....A.
	defb 001h,0c3h,001h,044h,010h,01ch,01ch,03ch,0c5h,0fch,047h,0f0h,0c0h,018h,078h,0fch	; 77e0  ...D...<..G...x.
	defb 0feh,0feh,010h,000h,02ah,038h,030h,038h,077h,038h,07dh,038h,083h,038h,089h,038h	; 77f0  ....*808w8}8.8.8
	defb 08fh,038h,095h,038h,09bh,038h,069h,039h,075h,039h,0a1h,038h,0b1h,038h,0b7h,038h	; 7800  .8.8.8i9u9.8.8.8
	defb 0c2h,038h,0c8h,038h,0ceh,038h,0d9h,038h,0dfh,038h,0e5h,038h,009h,039h,00fh,039h	; 7810  .8.8.8.8.8.8.9.9
	defb 015h,039h,039h,039h,05dh,039h,063h,039h,06fh,039h,001h,002h,001h,0d6h,003h,0feh	; 7820  .999]9c9o9......
	defb 002h,001h,000h,0d4h,000h,002h,001h,000h,0d4h,001h,002h,002h,001h,0d6h,002h,002h	; 7830  ................
	defb 002h,001h,0d6h,003h,002h,003h,002h,0d8h,004h,002h,003h,002h,0d8h,005h,002h,001h	; 7840  ................
	defb 003h,0d4h,0c6h,002h,001h,003h,0d4h,000h,002h,001h,003h,0d4h,001h,002h,002h,004h	; 7850  ................
	defb 0d6h,002h,002h,002h,004h,0d6h,003h,002h,003h,005h,0d8h,004h,002h,003h,005h,0d8h	; 7860  ................
	defb 005h,002h,001h,000h,0d4h,0c6h,0ffh,001h,003h,002h,0d8h,004h,0feh,001h,049h,03fh	; 7870  ..............I?
	defb 007h,00eh,0feh,001h,000h,03fh,048h,00fh,0feh,001h,000h,03fh,049h,010h,0feh,001h	; 7880  .....?H....?I...
	defb 048h,03fh,005h,00bh,0feh,001h,000h,03fh,006h,04ch,0feh,001h,000h,03fh,003h,04dh	; 7890  H?.....?.L...?.M
	defb 0feh,010h,04dh,03fh,00dh,014h,008h,04eh,03fh,00eh,015h,010h,04fh,03fh,00fh,016h	; 78a0  ..M?...N?...O?..
	defb 0fdh,001h,04bh,03fh,00bh,012h,0feh,008h,0cah,03fh,00ah,011h,008h,0cch,03fh,00ch	; 78b0  ..K?.....?....?.
	defb 013h,0ffh,001h,0cah,03fh,00ah,011h,0feh,001h,050h,03fh,010h,017h,0feh,008h,050h	; 78c0  ....?....P?....P
	defb 03fh,010h,017h,008h,051h,03fh,091h,018h,0ffh,001h,052h,03fh,012h,019h,0feh,001h	; 78d0  ?...Q?....R?....
	defb 046h,00bh,0d8h,004h,0feh,002h,046h,009h,0d4h,000h,002h,046h,009h,0d4h,001h,002h	; 78e0  F.....F....F....
	defb 046h,00ah,0d6h,002h,002h,046h,00ah,0d6h,003h,002h,046h,00bh,0d8h,004h,002h,046h	; 78f0  F....F....F....F
	defb 00bh,0d8h,005h,002h,046h,009h,0d4h,0c6h,0ffh,001h,047h,03fh,004h,00ah,0feh,001h	; 7900  ....F.....G?....
	defb 001h,00ch,0d5h,000h,0feh,002h,001h,00ch,0d5h,000h,002h,001h,00ch,0d5h,001h,002h	; 7910  ................
	defb 001h,006h,0d7h,002h,002h,001h,006h,0d7h,003h,002h,001h,007h,0d9h,004h,002h,001h	; 7920  ................
	defb 007h,0d9h,005h,002h,001h,00ch,0d5h,0c6h,0ffh,002h,044h,008h,0d4h,000h,002h,044h	; 7930  ..........D....D
	defb 008h,0d4h,001h,002h,044h,00dh,0d6h,002h,002h,044h,00dh,0d6h,003h,002h,044h,00eh	; 7940  ....D....D....D.
	defb 0d8h,004h,002h,044h,00eh,0d8h,005h,002h,044h,008h,0d4h,0c6h,0ffh,001h,044h,008h	; 7950  ...D....D.....D.
	defb 0d4h,000h,0feh,001h,085h,03fh,001h,088h,0feh,001h,0d4h,03fh,002h,089h,0feh,001h	; 7960  .....?.....?....
	defb 053h,03fh,013h,01ah,0feh,001h,000h,03fh,003h,04dh,0feh,001h,071h,005h,0b1h,000h	; 7970  S?.....?.M..q...
	defb 001h,0e1h,019h,0f4h,00ch,0e1h,001h,0f4h,000h,026h,0fch,001h,0f6h,059h,0fch,000h	; 7980  .........&...Y..
	defb 026h,0fch,001h,0f6h,007h,01ch,008h,070h,008h,030h,018h,0f1h,000h,020h,0f6h,000h	; 7990  &......p.0... ..
	defb 005h,0ach,004h,0a6h,005h,0ach,004h,0a6h,005h,0ach,004h,0a6h,000h,028h,01ch,018h	; 79a0  .............(..
	defb 016h,000h,008h,0a6h,000h,003h,01ch,003h,016h,000h,080h,080h,0c0h,0c0h,060h,060h	; 79b0  ..............``
	defb 030h,030h,018h,018h,00ch,00ch,006h,006h,003h,003h,001h,001h,000h,0ffh,0e7h,0dbh	; 79c0  00..............
	defb 0dbh,0dbh,0e7h,0ffh,000h,0ffh,0f7h,0f7h,0f7h,0f7h,0e3h,0ffh,000h,0ffh,0c7h,0fbh	; 79d0  ................
	defb 0e7h,0dfh,0c3h,0ffh,000h,0ffh,0c7h,0fbh,0e3h,0fbh,0c7h,0ffh,000h,0ffh,0d7h,0d7h	; 79e0  ................
	defb 0c3h,0f7h,0f7h,0ffh,000h,0ffh,0c3h,0dfh,0c7h,0fbh,0c7h,0ffh,000h,0ffh,0dfh,0dfh	; 79f0  ................
	defb 0c7h,0dbh,0e7h,0ffh,000h,0ffh,0c3h,0fbh,0fbh,0fbh,0fbh,0ffh,000h,0ffh,0e7h,0dbh	; 7a00  ................
	defb 0e7h,0dbh,0e7h,0ffh,000h,0ffh,0e7h,0dbh,0e3h,0fbh,0fbh,0ffh,0f0h,0f0h,078h,078h	; 7a10  ..............xx
	defb 03ch,03ch,01eh,01eh,0c3h,0e0h,051h,080h,0afh,0afh,0b7h,0b7h,03bh,03bh,01dh,01dh	; 7a20  <<....Q.....;;..
	defb 00eh,00eh,007h,007h,003h,003h,001h,001h,004h,000h,0c4h,01ch,0cah,0ddh,044h,05dh	; 7a30  ..............D]
	defb 05dh,09dh,09dh,0c4h,0ddh,0c2h,05dh,000h,004h,08eh,001h,084h,001h,000h,004h,04ch	; 7a40  ].....]........L
	defb 0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh,0feh,008h,000h,005h,081h	; 7a50  ................
	defb 042h,080h,080h,005h,0c3h,001h,005h,081h,007h,0c3h,080h,0c8h,001h,0c8h,080h,088h	; 7a60  B...............
	defb 000h,088h,04ah,052h,022h,088h,042h,048h,012h,030h,044h,033h,0b2h,001h,04bh,0cch	; 7a70  ..JR".BH.0D3..K.
	defb 0cch,003h,043h,04ch,007h,0c3h,0b3h,030h,0cch,078h,001h,043h,00ch,033h,03fh,001h	; 7a80  ..CL...0.x.C.3?.
	defb 046h,031h,079h,030h,030h,0cch,0fch,002h,045h,033h,030h,003h,002h,006h,083h,05ch	; 7a90  F1y00...E30....\
	defb 0c9h,0f7h,0f0h,0feh,0feh,024h,04ah,010h,04ah,088h,024h,0c8h,0c3h,013h,00ch,08ch	; 7aa0  .....$J.J.$.....
	defb 033h,01eh,040h,00ch,0c0h,080h,006h,006h,030h,030h,048h,078h,001h,048h,030h,030h	; 7ab0  3.@.....00Hx.H00
	defb 003h,08fh,083h,003h,00ch,00fh,001h,047h,003h,0c3h,0f0h,0c0h,030h,0d0h,0d8h,083h	; 7ac0  .......G....0...
	defb 053h,093h,0efh,00fh,07fh,07fh,048h,022h,0a1h,004h,084h,031h,008h,04ch,030h,004h	; 7ad0  S.....H"...1.L0.
	defb 084h,030h,00ch,01eh,001h,042h,0c6h,0c6h,001h,044h,030h,030h,04ah,078h,001h,044h	; 7ae0  .0...B...D00Jx.D
	defb 0c0h,0c0h,00ch,00ch,002h,04bh,00ch,0ceh,0c0h,001h,001h,00ch,00ch,00ch,033h,05eh	; 7af0  .....K........3^
	defb 09eh,088h,04ch,092h,021h,028h,081h,020h,04ah,081h,02bh,003h,0d4h,0c2h,032h,001h	; 7b00  ..L.!(. J.+...2.
	defb 04ah,04ch,00ch,033h,01eh,008h,0c2h,0cch,00ch,092h,01eh,001h,043h,030h,078h,030h	; 7b10  JL.3........C0x0
	defb 001h,042h,078h,0fch,002h,048h,08ch,0bfh,00ch,00ch,033h,01eh,080h,040h,000h,004h	; 7b20  .Bx..H....3..@..
	defb 047h,01ch,01eh,01eh,01fh,01bh,019h,019h,0c7h,018h,0c2h,0f8h,015h,048h,080h,080h	; 7b30  G............H..
	defb 0c0h,0c0h,060h,060h,030h,038h,0cdh,018h,0c2h,0f8h,000h,00bh,0c3h,0c0h,082h,003h	; 7b40  ..``08..........
	defb 0c3h,00ch,042h,00fh,00fh,005h,041h,001h,082h,006h,082h,001h,046h,003h,00fh,03eh	; 7b50  ..B...A.....F..>
	defb 0f8h,0e0h,080h,007h,0c3h,0f0h,042h,0e0h,080h,005h,000h,009h,045h,0e0h,080h,08eh	; 7b60  ......B.....E...
	defb 08ah,0eeh,015h,045h,0eah,0aah,0eeh,082h,08eh,006h,042h,001h,003h,00bh,043h,06bh	; 7b70  ...E......B...Ck
	defb 08ah,08bh,001h,041h,003h,001h,047h,00dh,01dh,034h,07dh,0fdh,085h,005h,009h,047h	; 7b80  ...A..G..4}....G
	defb 020h,021h,0bbh,0a9h,0a9h,080h,080h,001h,082h,045h,011h,0d5h,015h,015h,0d5h,009h	; 7b90   !.......E......
	defb 045h,017h,015h,097h,011h,011h,003h,047h,007h,00ch,018h,032h,062h,0c2h,082h,009h	; 7ba0  E......G...2b...
	defb 045h,077h,051h,073h,051h,077h,003h,041h,0f8h,001h,045h,0ebh,08ah,0eah,02ah,0ebh	; 7bb0  EwQsQw.A..E...*.
	defb 009h,046h,017h,015h,017h,011h,051h,040h,004h,045h,0b2h,0bah,0aeh,0a6h,0a2h,009h	; 7bc0  .F....Q@.E......
	defb 045h,075h,055h,077h,051h,071h,00ah,000h,047h,020h,050h,088h,088h,0f8h,088h,088h	; 7bd0  EuUwQq..G P.....
	defb 001h,083h,005h,042h,070h,088h,0c3h,080h,042h,088h,070h,001h,041h,0f0h,0c5h,088h	; 7be0  ...Bp...B.p.A...
	defb 041h,0f0h,001h,047h,0f8h,080h,080h,0f0h,080h,080h,0f8h,007h,082h,041h,078h,0c3h	; 7bf0  A..G.........Ax.
	defb 080h,043h,098h,088h,078h,001h,0c3h,088h,041h,0f8h,0c3h,088h,001h,041h,070h,0c5h	; 7c00  .C..x...A....Ap.
	defb 020h,041h,070h,001h,0c5h,008h,042h,088h,070h,001h,047h,020h,0a8h,070h,020h,070h	; 7c10   Ap...B.p.G .p p
	defb 0a8h,020h,001h,0c6h,080h,041h,0f8h,001h,044h,088h,0d8h,0a8h,0a8h,0c3h,088h,001h	; 7c20  . ...A..D.......
	defb 047h,088h,088h,0c8h,0a8h,098h,088h,088h,001h,041h,070h,0c5h,088h,041h,070h,001h	; 7c30  G........Ap..Ap.
	defb 044h,0f0h,088h,088h,0f0h,0c3h,080h,001h,047h,050h,050h,0f8h,050h,0f8h,050h,050h	; 7c40  D.......GPP.P.PP
	defb 001h,047h,0f0h,088h,088h,0f0h,0a0h,090h,088h,001h,047h,070h,088h,080h,070h,008h	; 7c50  .G........Gp..p.
	defb 088h,070h,001h,041h,0f8h,0c6h,020h,001h,0c6h,088h,041h,070h,001h,0c5h,088h,042h	; 7c60  .p.A.. ...Ap...B
	defb 050h,020h,001h,0c3h,088h,044h,0a8h,0a8h,0d8h,088h,004h,041h,03eh,0c4h,02ah,043h	; 7c70  P ...D.....A>.*C
	defb 088h,088h,050h,0c4h,020h,001h,047h,070h,088h,098h,0a8h,0c8h,088h,070h,001h,042h	; 7c80  ..P. .Gp.....p.B
	defb 020h,060h,0c4h,020h,041h,070h,001h,047h,070h,088h,008h,030h,040h,080h,0f8h,001h	; 7c90   `. Ap.Gp..0@...
	defb 047h,0f8h,008h,010h,030h,008h,088h,070h,001h,047h,010h,030h,050h,090h,0f8h,010h	; 7ca0  G...0..p.G.0P...
	defb 010h,001h,047h,0f8h,080h,0f0h,008h,008h,088h,070h,001h,047h,038h,040h,080h,0f0h	; 7cb0  ..G......p.G8@..
	defb 088h,088h,070h,001h,044h,0f8h,008h,010h,020h,0c3h,040h,001h,047h,070h,088h,088h	; 7cc0  ..p.D... .@.Gp..
	defb 070h,088h,088h,070h,001h,047h,070h,088h,088h,078h,008h,010h,0e0h,003h,041h,020h	; 7cd0  p..p.Gp..x....A 
	defb 001h,041h,020h,009h,041h,020h,001h,000h,0c3h,0f1h,03ch,0c3h,00eh,03dh,0c3h,051h	; 7ce0  .A .A ....<..=.Q
	defb 03dh,021h,000h,0e3h,011h,001h,0e3h,03eh,000h,001h,025h,000h,077h,0edh,0b0h,03eh	; 7cf0  =!.....>..%.w..>
	defb 0bfh,032h,01fh,0e3h,021h,001h,001h,022h,023h,0e3h,0c3h,017h,03fh,0c9h,0feh,009h	; 7d00  .2..!.."#...?...
	defb 0d0h,0c5h,0e5h,0ddh,0e5h,021h,02ah,0e3h,036h,000h,087h,006h,000h,04fh,021h,031h	; 7d10  .....!*.6....O!1
	defb 03fh,009h,07eh,023h,066h,06fh,07eh,007h,007h,007h,0ddh,021h,000h,0e3h,04fh,0ddh	; 7d20  ?.~#fo~....!..O.
	defb 009h,023h,07eh,0ddh,0beh,006h,038h,00fh,0ddh,077h,006h,023h,0ddh,075h,002h,0ddh	; 7d30  .#~...8..w.#.u..
	defb 074h,003h,03eh,001h,0ddh,077h,004h,03eh,001h,032h,02ah,0e3h,0ddh,0e1h,0e1h,0c1h	; 7d40  t.>..w.>.2*.....
	defb 0c9h,03ah,02ah,0e3h,0a7h,0c8h,006h,003h,0ddh,021h,000h,0e3h,0fdh,021h,018h,0e3h	; 7d50  .:*......!...!..
	defb 021h,020h,0e3h,022h,028h,0e3h,0c5h,0ddh,07eh,003h,0a7h,028h,030h,0ddh,07eh,004h	; 7d60  ! ."(...~..(0.~.
	defb 03dh,0cah,079h,03dh,0ddh,077h,004h,020h,024h,0ddh,056h,003h,0ddh,05eh,002h,01ah	; 7d70  =.y=.w. $.V..^..
	defb 0f5h,0e6h,0f0h,0feh,030h,0cah,0d7h,03dh,0f1h,0feh,014h,0d2h,006h,03eh,087h,021h	; 7d80  ....0..=.....>.!
	defb 0ach,03dh,006h,000h,04fh,009h,07eh,023h,066h,06fh,013h,01ah,0e9h,001h,008h,000h	; 7d90  .=..O.~#fo......
	defb 0ddh,009h,0fdh,023h,0fdh,023h,0c1h,010h,0bdh,0c3h,017h,03fh,089h,03eh,092h,03eh	; 7da0  ...#.#.....?.>.>
	defb 077h,03eh,0d4h,03dh,0a1h,03eh,0aah,03eh,07dh,03eh,0d4h,03dh,0aeh,03eh,0b7h,03eh	; 7db0  w>.=.>.>}>.=.>.>
	defb 083h,03eh,0d4h,03dh,006h,03eh,021h,03eh,027h,03eh,002h,03fh,04ah,03eh,05bh,03eh	; 7dc0  .>.=.>!>'>.?J>[>
	defb 06ch,03eh,055h,03eh,0c3h,07fh,03dh,0f1h,0e6h,00fh,0feh,00fh,028h,015h,021h,0f7h	; 7dd0  l>U>..=.....(.!.
	defb 03dh,006h,000h,04fh,009h,07eh,0ddh,077h,004h,013h,0ddh,073h,002h,0ddh,072h,003h	; 7de0  =..O.~.w...s..r.
	defb 0c3h,09dh,03dh,013h,01ah,018h,0efh,060h,030h,018h,00ch,006h,020h,010h,008h,004h	; 7df0  ..=....`0... ...
	defb 002h,09ah,048h,024h,012h,009h,03eh,000h,0ddh,077h,002h,0ddh,077h,003h,0ddh,077h	; 7e00  ..H$..>..w..w..w
	defb 006h,0c3h,09dh,03dh,0ddh,077h,004h,013h,0ddh,073h,002h,0ddh,072h,003h,0c3h,09dh	; 7e10  ...=.w...s..r...
	defb 03dh,0ddh,077h,005h,0c3h,00dh,03fh,0ddh,04eh,005h,00dh,020h,004h,013h,0c3h,00dh	; 7e20  =.w...?.N.. ....
	defb 03fh,0ddh,071h,005h,0ddh,077h,002h,013h,01ah,0ddh,077h,003h,0c3h,079h,03dh,0ddh	; 7e30  ?.q..w....w..y=.
	defb 077h,002h,013h,01ah,0ddh,077h,003h,0c3h,079h,03dh,0ddh,077h,002h,013h,01ah,0ddh	; 7e40  w....w..y=.w....
	defb 077h,003h,0c3h,079h,03dh,032h,01eh,0e3h,0c3h,00dh,03fh,032h,025h,0e3h,03eh,00dh	; 7e50  w..y=2....?2%.>.
	defb 0d3h,0a0h,03ah,025h,0e3h,0d3h,0a1h,0d3h,0a1h,0c3h,00dh,03fh,032h,023h,0e3h,013h	; 7e60  ..:%.......?2#..
	defb 01ah,032h,024h,0e3h,0c3h,00dh,03fh,032h,020h,0e3h,0c3h,00dh,03fh,032h,021h,0e3h	; 7e70  .2$...?2 ...?2!.
	defb 0c3h,00dh,03fh,032h,022h,0e3h,0c3h,00dh,03fh,0cdh,0bbh,03eh,022h,018h,0e3h,0c3h	; 7e80  ..?2"...?..>"...
	defb 00dh,03fh,006h,0f6h,01ah,04fh,03ah,01fh,0e3h,0a0h,0a9h,032h,01fh,0e3h,0c3h,00dh	; 7e90  .?...O:....2....
	defb 03fh,0cdh,0bbh,03eh,022h,01ah,0e3h,0c3h,00dh,03fh,006h,0edh,018h,0e6h,0cdh,0bbh	; 7ea0  ?..>"....?......
	defb 03eh,022h,01ch,0e3h,0c3h,00dh,03fh,006h,0dbh,018h,0d9h,0f5h,0feh,0ffh,028h,023h	; 7eb0  >"....?.......(#
	defb 0e6h,00fh,047h,0f1h,0e6h,0f0h,0cbh,03fh,0cbh,03fh,0cbh,03fh,0c5h,006h,000h,04fh	; 7ec0  ..G....?.?.?...O
	defb 021h,0eah,03eh,009h,07eh,023h,06eh,067h,0c1h,078h,0b0h,0c8h,0cbh,03ch,0cbh,01dh	; 7ed0  !.>.~#ng.x...<..
	defb 010h,0fah,0c9h,013h,01ah,067h,013h,01ah,06fh,0c9h,00dh,05dh,00ch,09ch,00bh,0e7h	; 7ee0  .....g..o..]....
	defb 00bh,03ch,00ah,09bh,00ah,002h,009h,073h,008h,0ebh,008h,06bh,007h,0f2h,007h,080h	; 7ef0  .<.....s...k....
	defb 007h,014h,06fh,013h,01ah,067h,0cdh,00ch,03fh,0c3h,00dh,03fh,0e9h,013h,0ddh,073h	; 7f00  ..o..g..?..?...s
	defb 002h,0ddh,072h,003h,0c3h,079h,03dh,021h,024h,0e3h,006h,00ch,00eh,0a0h,0edh,041h	; 7f10  ..r..y=!$......A
	defb 00eh,0a1h,0edh,0abh,020h,0f6h,00eh,0a0h,0edh,041h,00eh,0a1h,0edh,0abh,0c9h,002h	; 7f20  .... ....A......
	defb 00ch,02fh,03fh,066h,03fh,043h,03fh,052h,03fh,0b7h,03fh,0eah,03fh,061h,03fh,0d1h	; 7f30  ./?f?C?R?.?.?a?.
	defb 03fh,097h,03fh,000h,000h,013h,017h,001h,001h,002h,008h,03fh,001h,001h,009h,002h	; 7f40  ?.?........?....
	defb 000h,00ch,001h,000h,013h,01fh,005h,002h,006h,008h,03fh,001h,005h,012h,006h,000h	; 7f50  ..........?.....
	defb 00ch,000h,003h,010h,072h,03fh,000h,003h,00fh,0b2h,03fh,002h,00ah,001h,008h,000h	; 7f60  ....r?....?.....
	defb 003h,037h,012h,0ffh,030h,011h,00eh,013h,01ah,00ah,010h,009h,004h,000h,023h,037h	; 7f70  .7..0.........#7
	defb 000h,043h,037h,000h,073h,03dh,000h,043h,034h,000h,073h,031h,001h,009h,002h,000h	; 7f80  .C7.s=.C4.s1....
	defb 03fh,05fh,009h,024h,00ah,000h,00ch,001h,003h,005h,010h,006h,008h,004h,072h,037h	; 7f90  ?_.$..........r7
	defb 004h,072h,037h,004h,003h,037h,004h,043h,03dh,004h,003h,034h,004h,043h,031h,005h	; 7fa0  .r7..7.C=..4.C1.
	defb 012h,00ch,03eh,008h,0c3h,00eh,03dh,000h,003h,000h,010h,001h,008h,002h,00fh,039h	; 7fb0  ..>...=........9
	defb 002h,000h,038h,002h,008h,039h,002h,000h,038h,002h,007h,039h,002h,000h,001h,009h	; 7fc0  ..8..9..8..9....
	defb 00ch,000h,003h,000h,004h,001h,008h,002h,010h,012h,0ffh,001h,011h,000h,03eh,011h	; 7fd0  ..............>.
	defb 000h,034h,011h,000h,038h,002h,000h,001h,009h,00ch,002h,003h,013h,01fh,009h,000h	; 7fe0  .4..8...........
	defb 008h,002h,012h,0ffh,00bh,00ah,010h,011h,000h,03fh,018h,00ah,000h,009h,024h,00ch	; 7ff0  .........?....$.
