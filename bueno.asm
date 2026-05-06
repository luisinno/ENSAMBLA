	.module bueno
	.area CODE1 (ABS)

	.globl imprime_cadena
	.globl lee_decimal
	.globl mul_16x8
	.globl divide
	.globl imprime_decimal
	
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
	.globl temp

	; --- DEFINICION DE CONSTANTES ---
fin		.equ    0xFF01
pantalla	.equ    0xFF00
teclado	.equ    0xFF02

	.org    0x100
	
	; --- VARIABLES ---
p_termino:	.byte 0	;primer termino
razon:		.byte 0	;razon
num_terms:	.byte 0	;numero de terminos (iniciadas a 0)

flag_op1:	.byte 0
flag_op2:	.byte 0	;flags para bloquear opciones 3 y 4 si no se han seleccionado 1 y 2
temp:		.byte 0	;variable temporal para lee_decimal

contador:	.byte 0	;para el bucle del calculo
resultado_suma: .word 0	;guardamos el resultado de la suma de terminos aqui
temp_den:       .byte 0     	;guardar el denominador (r - 1)
temp_num:       .word 0     	;guardar el numerador (ult termino x r)-1er term.
temp_den_16:    .word 0     	;denominador expandido a 16 bits para poder restarlo
temp_cociente:  .word 0     	;el resultado de la division
ultimo_termino: .word 0     	;ultimo termino de la progresion
temp_16:	.word 0	; Para guardar el numero original de 16 bits
temp_final:	.word 0	; Para ir construyendo el resultado final

; --- TABLA DE SALTOS ---
tabla_saltos:
	.word ir_opcion_1
	.word ir_opcion_2
	.word ir_opcion_3
	.word ir_opcion_4



	; --- CADENAS DE TEXTO ---

menu_str:	.ascii "\n---PROGRESION GEOMETRICA---\n\n"
		.ascii "(1) INTRODUZCA PRIMER TERMINO Y RAZON.\n"
		.ascii "(2) INTRODUZCA EL NUMERO DE TERMINOS.\n"
		.ascii "(3) CALCULAR TERMINOS.\n"
		.ascii "(4) SUMAR TERMINOS.\n"
		.ascii "(S) SALIR.\n"
		.asciz "\nINTRODUCIR OPERACION: "

msj_op1:	.asciz "\nHas seleccionado la Opcion 1\n"	;mensajes si seleccionas la opcion
msj_op2:	.asciz "\nHas seleccionado la Opcion 2\n"
msj_op3:	.asciz "\nHas seleccionado la Opcion 3\n"
msj_op4:	.asciz "\nHas seleccionado la Opcion 4\n"
msj_err:	.asciz "\n[ERROR] Primero debes completar las opciones 1 y 2!\n"
msj_calc:	.asciz "\n(3) Calculado con exito\n"
msj_suma:	.asciz "\n(4) Sumado con exito\n"

pide_op1:	.asciz "\nIntroduce el primer termino y la razon (XX XX): \n"
pide_op2:	.asciz "\nIntroduce el numero de terminos (XX): \n"

	.globl	programa
programa:
	lds	#0xFF00         ;Inicializamos la pila

bucle_menu:
	ldx     #menu_str	;Cargar texto en X (le damos la direccion del texto menu_str)
	jsr     imprime_cadena	;Salto a subrutina (imprime el menú)

lee_opcion:
	;---MENU---
	lda teclado
	
	cmpa #'S
	lbeq acabar		;tecla de salida
		
	cmpa #'1	;
	blo lee_opcion
	cmpa #'4
	bhi lee_opcion 	;si la tecla pulsada es menor que 1 o mayor que 4, vuelve a leer
	;TABLA DE SALTOS
	
	suba #'1            ; Convertimos ASCII ('1'-'4') a índice (0-3)
	lsla                ; Multiplicamos por 2 (Desplazamiento lógico a la izquierda)

	ldx #tabla_saltos   ; Cargamos la base de la tabla en X
	jmp [a,x]           ; SALTO INDIRECTO INDEXADO: Salta a la dirección guardada en (X + A)

	
mostrar_error:
	ldx #msj_err
	jsr imprime_cadena
	jmp bucle_menu

 	;---OPCIONES DEL MENU---
ir_opcion_1:

	ldx #msj_op1		;carga la direccion del mensaje
	jsr imprime_cadena	;imprime el mensaje
	
	;PEDIR DATOS
	ldx #pide_op1	;mensaje de pedir primer termino
	jsr imprime_cadena
	
	jsr lee_decimal
	sta p_termino		;guardamos en la variable primer termino
	
	lda teclado		;para que lea el espacio
	
	jsr lee_decimal
	sta razon
	
	lda #1		;valor que activa el flag
	sta flag_op1	;encendemos el flag
	
	
	jmp bucle_menu		;vuelve al menu principal


ir_opcion_2:

	ldx #msj_op2		;carga la direccion del mensaje
	jsr imprime_cadena	;imprime el mensaje

	
	;PEDIR NUMERO DE TERMINOS
	ldx #pide_op2	;mensaje de pedir numero de terminos
	jsr imprime_cadena	
	
	jsr lee_decimal
	sta num_terms		;guardamos en la variable num_terms
	
	
	lda #1
	sta flag_op2	;encendemos el flag
	
	
	jmp bucle_menu		;vuelve al menu principal


ir_opcion_3:
	;COMPROBAR SI SE HAN PULSADO ANTES 1 Y 2	
	lda flag_op1
	lbeq mostrar_error	;si flag op1 = 0, va a error
	lda flag_op2
	lbeq mostrar_error	;si flag op2 = 0, va a error

	;SI PASA EL CHEQUEO, EMPIEZA LA OPCION 3
	ldx #msj_op3		;carga la direccion del mensaje
	jsr imprime_cadena	;imprime el mensaje
	
	;PREPARAR BUCLE Y PUNTERO
	lda num_terms	
	cmpa #0
	beq fin_op3		;si num_terms = 0 no hay que calcular
	
	sta contador		;num_terms a la variable contador
	ldx #memoria_cons	;apuntamos x a la zona de memoria donde guardaremos los terminos en posiciones de memora consecutivas
	
	clra			;la parte alta (a) a 0
	ldb p_termino		;cargamos el primer termino en b (parte baja)
	
	
	;BUCLE QUE CALCULA Y GUARDA
bucle_calc:
	std ,x++	;guardamos d (numero de 16 bits) y avanza x 16 bits en la memoria consecutiva
	
	std ultimo_termino	;guardamos en d el ultimo termino para usarlo en la opcion4
	
	; --- IMPRIMIR EL TERMINO ACTUAL ---
	pshs    d, x            ; ESCUDO: Guardamos D y X en la pila para no perderlos
            
	jsr     imprime_decimal ;imprimimos D en la pantalla
            
	lda     #0x20            ;imprimimos un espacio en blanco de separacion
	sta     pantalla
            
	puls    d, x            ; RECUPERAMOS: D y X vuelven a estar intactos
	; ----------------------------------
	
	
	
	dec contador	;contador = contador - 1
	beq fin_op3	;hasta que contador = 0, salida del bucle
	
	;CALCULAR SIGUIENTE TERMINO
	
	jsr mul_16x8
	jmp bucle_calc	;bucle	
	
fin_op3:	
	ldx #msj_calc
	jsr imprime_cadena	;mensaje de calculo exitoso
	jmp bucle_menu		;vuelve al menu principal
	
	
ir_opcion_4:
	
	;COMPROBAR SI SE HAN PULSADO ANTES 1 Y 2	
	lda flag_op1
	lbeq mostrar_error	;si flag op1 = 0, va a error
	lda flag_op2
	lbeq mostrar_error	;si flag op2 = 0, va a error

	;SI PASA EL CHEQUEO, EMPIEZA LA OPCION 4	
	
	ldx #msj_op4		;carga la direccion del mensaje
	jsr imprime_cadena	;imprime el mensaje
	
	;CALCULAR DENOMINADOR (r-1)
	lda razon
	suba #1
	sta temp_den ;lo guardamos en la variable
	
	;CALCULAR NUMERADOR (ult termino * r) - 1r term
	ldd ultimo_termino
	jsr mul_16x8	;d vuelve con (An x r)
	
	;a1 es de 8 bits. lo expandimos a 16 restando la parte baja B y llevandonos el acarreo a A (parte alta
	subb p_termino	;a1 - parte baja (b)
	sbca #0	;parte alta - acarreo
	
	;HACER DIVISION
	jsr divide	;d=d/temp_den
	
	;GUARDAR RESILTADO
	std resultado_suma
	
	
	ldx #msj_suma
	jsr imprime_cadena
	
; --- IMPRIMIR EL NUMERO ---
	ldd resultado_suma  		;Metemos la suma final en D
	jsr imprime_decimal 		;La subrutina lo saca en pantalla
            
	lda #'\n
	sta pantalla			;salto de linea por pantalla
	
	
	
	jmp bucle_menu	
	
acabar:
            clra
            sta     fin	


memoria_cons:		;a partir de aqui se guardan los terminos consecutivos

	
	.org 0xFFFE	;vector de reset
	.word programa




