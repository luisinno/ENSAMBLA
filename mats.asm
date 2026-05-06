	.module mats

	
	.globl mul_16x8
	.globl divide
	
	
	;---VARIABLES GLOBALES---
	.globl temp_den
	.globl temp_num
	.globl temp_den_16
	.globl temp_cociente
	.globl contador
	.globl ultimo_termino
	.globl temp_final
	.globl resultado_suma
	.globl razon
	.globl temp_16
	
	.area CODE (REL)
	
fin		.equ    0xFF01
pantalla	.equ    0xFF00
teclado	.equ    0xFF02
	
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; mul_16x8                                                         ;
;    Multiplica un numero de 16 bits por uno de 8 bits.            ;
;    Entrada: D = Numero de 16 bits. Variable 'razon' (8 bits)     ;
;    Salida: D = Resultado final de 16 bits.                       ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
mul_16x8:
std	temp_16		; Guardamos el numero de 16 bits original

	; --- PASO 1: Multiplicar PARTE BAJA x razon ---
	lda	temp_16+1	; Cargamos el byte BAJO en A
	ldb	razon		; Cargamos la razon en B
	mul			; Multiplicamos (8x8). El resultado de 16 bits va a D.
	
	std	temp_final	; Guardamos este primer resultado

	; --- PASO 2: Multiplicar PARTE ALTA x razon ---
	lda	temp_16		; Cargamos el byte ALTO en A
	ldb	razon		; Cargamos la razon en B
	mul
	
	; TRUCO: Como estabamos multiplicando la parte ALTA original,
	; el byte 'B' de este nuevo resultado corresponde a la posicion 
	; del byte ALTO del resultado final. (Ignoramos 'A' para no desbordar).
	
	; --- PASO 3: Sumar las piezas ---
	addb	temp_final	; Le sumamos a B lo que habia en el byte ALTO de temp_final
	stb	temp_final	; Guardamos el byte alto actualizado
	
	; --- SALIDA ---
	ldd	temp_final	; Recuperamos el numero final completo en D
	rts			; Volvemos

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; divide                                                          ;
;;   divide 16 bits entre 8                                        ;
;;   entrada: D=numerador (variable 'temp_den')                    ;
;;   salida: D=cociente                                            ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
divide:
	std temp_num		;guardamos numerador en d
	
	;1) pasar numerador de 8 a 16 bits
	clra			;parte alta 0
	ldb temp_den		;denominador en parte baja
	std temp_den_16	;denominador en 16 bits (d)
	
	;2) prepsrar division
	ldx #0			;x como contador de restas (sera el cociente)
	stx temp_cociente	;cociente a 0
	
	ldd temp_num		;cargamos numerador en d

bucle_resta:
	subd temp_den_16	;restamos num-den
	lblo fin_divide	;long branch if lower
	
	;si no ha bajado de 0 la resta es valida
	ldx temp_cociente
	leax 1,x	;suma 1 a x
	stx temp_cociente
	
	lbra bucle_resta	;bucle

fin_divide:
	ldd temp_cociente	;cargamos el resultado de la division en d para devolverlo
	
	rts
