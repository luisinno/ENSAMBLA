.module imprimir

	.globl imprime_cadena
	.globl lee_decimal
	.globl imprime_decimal	
	
	.globl temp
	
	.area CODE (REL)
	
	
fin		.equ    0xFF01
pantalla	.equ    0xFF00
teclado	.equ    0xFF02
	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; imprime_cadena                                                   ;
;     saca por la pantalla la cadena acabada en '\0 apuntada por X ;
;     Entrada: registro X (direccion donde empieza el texto)       ;
;     Salida: ninguna, la pantalla muestra el texto                ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
imprime_cadena:
	pshs	a	;guardamos en la pila el registro A
sgte:	
	lda	,x+			;lee la letra a la que apunta X y la guarda en A. luego X avanza una posición
	beq	ret_imprime_cadena	;si lee un 0 de fin de cadena, salta.
	sta	pantalla		
	bra	sgte			;bucle
ret_imprime_cadena:
	puls	a			;sacamos de la pila en A el valor que guardamos antes
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; lee_decimal                                                      ;
;;   lee la el numero del teclado y lo pasa a decimal              ;
;;                                                                 ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
lee_decimal:
	;LEER DECENAS
	lda teclado	;lee la tecla
	suba #'0
	
	ldb #10	;carga el 10 en b
	mul		;a x b
	stb temp	;guardamos las decenas en temp
	
	;LEER UNIDADES
	lda teclado	;lee la tecla
	suba #'0
	
	;JUNTAR UNIDADES CON DECENAS
	adda temp	;a = a + temp (unidades + decenas)
	
	rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; imprime_decimal                                                              ;
;	imprime en decimal el numero contenido en D interpretado sin signo     ;
;                                                                              ;
;	Entrada: D -> Numero de 16 bit sin signo                               ;
;	Salida: ninguna                                                        ;
;	Registros afectados: D y CC                                            ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
imprime_decimal:
	pshs	x

	ldx	#0		; para almacenar d
	
	
;PRIMERA CIFRA (-10000)
primera_cifra:
	cmpd	#10000
	blo	imprime_primera_cifra
	subd	#10000
	
	;Incrementar contador de cifra
	exg	d,x
	incb	
	exg	d,x	
	bra	primera_cifra
imprime_primera_cifra:
	exg	d,x
	addb	#'0
	stb	pantalla
	exg 	d,x
	
	
	ldx	#0	;Volvemos a poner el contador a 0
	
	
;SEGUNDA CIFRA (-1000)
segunda_cifra:
	cmpd	#1000
	blo	imprime_segunda_cifra
	subd	#1000
	
	;Incrementar contador de cifra
	exg	d,x
	incb	
	exg	d,x	
	bra	segunda_cifra
imprime_segunda_cifra:
	exg	d,x
	addb	#'0
	stb	pantalla
	exg 	d,x
	
	
	ldx	#0	;Volvemos a poner el contador a 0
	
	
	;TERCERA CIFRA (-100)
tercera_cifra:
	cmpd	#100
	blo	imprime_tercera_cifra
	subd	#100
	
	;Incrementar contador de cifra
	exg	d,x
	incb	
	exg	d,x	
	bra	tercera_cifra
imprime_tercera_cifra:
	exg	d,x
	addb	#'0
	stb	pantalla
	exg 	d,x
	
	
	ldx	#0	;Volvemos a poner el contador a 0
	
	
	;CUARTA CIFRA (-10)
cuarta_cifra:
	cmpd	#10
	blo	imprime_cuarta_cifra
	subd	#10
	
	;Incrementar contador de cifra
	exg	d,x
	incb	
	exg	d,x	
	bra	cuarta_cifra
imprime_cuarta_cifra:
	exg	d,x
	addb	#'0
	stb	pantalla
	exg 	d,x
	
	
	ldx	#0	;Volvemos a poner el contador a 0

	

quinta_cifra:
	addb	#'0
	stb	pantalla

; RETORNO
	puls	x
	rts

