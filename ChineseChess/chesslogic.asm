.386
.model flat, c
option casemap:none

PIECE_SIZE EQU 24

P_ROW  EQU 0
P_COL  EQU 4
P_ID   EQU 8
P_DEAD EQU 12
P_RED  EQU 16
P_TYPE EQU 20

PIECE_COUNT EQU 32

; Tipos de piezas
JIANG EQU 0
SHI   EQU 1
XIANG EQU 2
MA    EQU 3
CHE   EQU 4
PAO   EQU 5
BING  EQU 6


.data

; Tabla de posiciones iniciales
; Fila, columna, tipo de pieza

initialPieces DWORD 0, 0, CHE
              DWORD 0, 1, MA
              DWORD 0, 2, XIANG
              DWORD 0, 3, SHI
              DWORD 0, 4, JIANG
              DWORD 0, 5, SHI
              DWORD 0, 6, XIANG
              DWORD 0, 7, MA
              DWORD 0, 8, CHE

              DWORD 2, 1, PAO
              DWORD 2, 7, PAO

              DWORD 3, 0, BING
              DWORD 3, 2, BING
              DWORD 3, 4, BING
              DWORD 3, 6, BING
              DWORD 3, 8, BING

.code

PUBLIC asmRelation
PUBLIC asmGetStoneId
PUBLIC asmInit
PUBLIC asmKillStone
PUBLIC asmReviveStone
PUBLIC asmMoveStone
PUBLIC asmChangeTurn
PUBLIC asmCanSelect
PUBLIC asmSameColor
PUBLIC asmGetStoneCountAtLine
PUBLIC asmCanMoveCHE
PUBLIC asmCanMovePAO
PUBLIC asmCanMoveMA
PUBLIC asmCanMoveXIANG
PUBLIC asmCanMoveSHI
PUBLIC asmCanMoveBING
PUBLIC asmCanMoveJIANG
PUBLIC asmCanMove
PUBLIC asmIsInCheck
PUBLIC asmCanMoveSafe
PUBLIC asmCheckWinner
PUBLIC asmHasLegalMove
PUBLIC asmHongMenFeast
PUBLIC asmUndoMove
PUBLIC asmDoMoveStone


asmRelation PROC

    push ebp
    mov ebp, esp

    ; Diferencia entre filas
    mov eax, [ebp+8]
    sub eax, [ebp+16]

    jns filaPositiva
    neg eax

filaPositiva:

    imul eax, eax, 10

    ; Diferencia entre columnas
    mov edx, [ebp+12]
    sub edx, [ebp+20]

    jns columnaPositiva
    neg edx

columnaPositiva:

    add eax, edx

    mov esp, ebp
    pop ebp

    ret

asmRelation ENDP


asmGetStoneId PROC

    push ebp
    mov ebp, esp

    ; Preservar registros
    push esi
    push ebx

    ; Parametros
    ; [ebp+8]  = pieces
    ; [ebp+12] = row
    ; [ebp+16] = col

    mov esi, [ebp+8]
    mov ebx, [ebp+12]
    mov edx, [ebp+16]

    ; Contador de piezas
    xor ecx, ecx

buscarPieza:

    cmp ecx, PIECE_COUNT
    jge piezaNoEncontrada

    ; Verificar si esta capturada
    cmp DWORD PTR [esi+P_DEAD], 0
    jne siguientePieza

    ; Comparar fila
    cmp [esi+P_ROW], ebx
    jne siguientePieza

    ; Comparar columna
    cmp [esi+P_COL], edx
    jne siguientePieza

    ; Pieza encontrada
    mov eax, ecx
    jmp terminarBusqueda

siguientePieza:

    ; Avanzar 24 bytes
    add esi, PIECE_SIZE

    inc ecx
    jmp buscarPieza

piezaNoEncontrada:

    mov eax, -1

terminarBusqueda:

    pop ebx
    pop esi

    mov esp, ebp
    pop ebp

    ret

asmGetStoneId ENDP


; ==========================================
; Inicializar las 32 piezas del tablero
; ==========================================

asmInit PROC

    push ebp
    mov ebp, esp

    push ebx
    push esi
    push edi

    ; EDI = direccion del arreglo PieceData
    mov edi, [ebp+8]

    ; ECX = identificador de pieza
    xor ecx, ecx

initLoop:

    cmp ecx, PIECE_COUNT
    jge initEnd

    ; Obtener indice de la tabla
    mov eax, ecx

    cmp eax, 16
    jl getPosition

    ; Piezas rojas: indices 0 a 15
    sub eax, 16

getPosition:

    ; Cada posicion ocupa 12 bytes
    imul eax, eax, 12

    lea esi, initialPieces
    add esi, eax

    ; Obtener fila y columna
    mov eax, [esi]
    mov edx, [esi+4]

    ; Determinar color
    xor ebx, ebx

    cmp ecx, 16
    jl savePiece

    ; Pieza roja
    mov ebx, 1

    ; Fila roja = 9 - fila negra
    mov eax, 9
    sub eax, [esi]

    ; Columna roja = 8 - columna negra
    mov edx, 8
    sub edx, [esi+4]

savePiece:

    ; Guardar fila
    mov [edi+P_ROW], eax

    ; Guardar columna
    mov [edi+P_COL], edx

    ; Guardar identificador
    mov [edi+P_ID], ecx

    ; Pieza viva
    mov DWORD PTR [edi+P_DEAD], 0

    ; Guardar color
    mov [edi+P_RED], ebx

    ; Guardar tipo
    mov eax, [esi+8]
    mov [edi+P_TYPE], eax

    ; Avanzar a la siguiente pieza
    add edi, PIECE_SIZE

    inc ecx
    jmp initLoop

initEnd:

    pop edi
    pop esi
    pop ebx

    mov esp, ebp
    pop ebp

    ret

asmInit ENDP


; ==========================================
; Capturar una pieza
; ==========================================

asmKillStone PROC

    push ebp
    mov ebp, esp

    ; Obtener ID
    mov eax, [ebp+12]

    ; Validar identificador
    cmp eax, 0
    jl killEnd

    cmp eax, PIECE_COUNT
    jge killEnd

    ; Calcular direccion de la pieza
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Marcar pieza como capturada
    mov DWORD PTR [edx+P_DEAD], 1

killEnd:

    pop ebp
    ret

asmKillStone ENDP


; ==========================================
; Recuperar una pieza capturada
; ==========================================

asmReviveStone PROC

    push ebp
    mov ebp, esp

    mov eax, [ebp+12]

    ; Validar identificador
    cmp eax, 0
    jl reviveEnd

    cmp eax, PIECE_COUNT
    jge reviveEnd

    ; Calcular direccion
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Marcar pieza como viva
    mov DWORD PTR [edx+P_DEAD], 0

reviveEnd:

    pop ebp
    ret

asmReviveStone ENDP


; ==========================================
; Mover una pieza
; ==========================================

asmMoveStone PROC

    push ebp
    mov ebp, esp

    ; Parametros:
    ; [ebp+8]  = pieces
    ; [ebp+12] = id
    ; [ebp+16] = row
    ; [ebp+20] = col

    mov eax, [ebp+12]

    ; Validar identificador
    cmp eax, 0
    jl moveEnd

    cmp eax, PIECE_COUNT
    jge moveEnd

    ; Calcular direccion de la pieza
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Actualizar fila
    mov eax, [ebp+16]
    mov [edx+P_ROW], eax

    ; Actualizar columna
    mov eax, [ebp+20]
    mov [edx+P_COL], eax

moveEnd:

    pop ebp
    ret

asmMoveStone ENDP


; ==========================================
; Cambiar turno del jugador
; ==========================================

asmChangeTurn PROC

    push ebp
    mov ebp, esp

    ; Obtener turno actual
    mov eax, [ebp+8]

    ; Invertir turno
    xor eax, 1

    pop ebp
    ret

asmChangeTurn ENDP


; ==========================================
; Validar seleccion de una pieza
; ==========================================

asmCanSelect PROC

    push ebp
    mov ebp, esp

    ; [ebp+8]  = pieces
    ; [ebp+12] = id
    ; [ebp+16] = turn

    mov eax, [ebp+12]

    ; Validar ID
    cmp eax, 0
    jl selectFalse

    cmp eax, PIECE_COUNT
    jge selectFalse

    ; Calcular direccion de la pieza
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Verificar que la pieza este viva
    cmp DWORD PTR [edx+P_DEAD], 0
    jne selectFalse

    ; Obtener color de la pieza
    mov eax, [edx+P_RED]

    ; Comparar con el turno actual
    cmp eax, [ebp+16]
    jne selectFalse

    ; Seleccion permitida
    mov eax, 1
    jmp selectEnd

selectFalse:

    xor eax, eax

selectEnd:

    pop ebp
    ret

asmCanSelect ENDP


; ==========================================
; Comparar el color de dos piezas
; ==========================================

asmSameColor PROC

    push ebp
    mov ebp, esp

    push esi

    ; [ebp+8]  = pieces
    ; [ebp+12] = moveId
    ; [ebp+16] = killId

    mov eax, [ebp+12]
    mov edx, [ebp+16]

    ; Validar primer ID
    cmp eax, 0
    jl colorFalse

    cmp eax, PIECE_COUNT
    jge colorFalse

    ; Validar segundo ID
    cmp edx, 0
    jl colorFalse

    cmp edx, PIECE_COUNT
    jge colorFalse

    ; Calcular desplazamientos
    imul eax, eax, PIECE_SIZE
    imul edx, edx, PIECE_SIZE

    ; Direccion base
    mov esi, [ebp+8]

    ; Obtener color de primera pieza
    mov eax, [esi+eax+P_RED]

    ; Comparar con segunda pieza
    cmp eax, [esi+edx+P_RED]
    jne colorFalse

    mov eax, 1
    jmp colorEnd

colorFalse:

    xor eax, eax

colorEnd:

    pop esi
    pop ebp
    ret

asmSameColor ENDP


; ==========================================
; Contar piezas entre dos coordenadas
; ==========================================

asmGetStoneCountAtLine PROC

    push ebp
    mov ebp, esp

    push ebx
    push esi
    push edi

    ; [ebp+8]  = pieces
    ; [ebp+12] = row1
    ; [ebp+16] = col1
    ; [ebp+20] = row2
    ; [ebp+24] = col2

    mov eax, [ebp+12]
    cmp eax, [ebp+20]
    je countHorizontal

    mov eax, [ebp+16]
    cmp eax, [ebp+24]
    je countVertical

    ; No estan en la misma linea
    jmp countInvalid

; ------------------------------------------
; Linea horizontal
; ------------------------------------------

countHorizontal:

    mov ebx, [ebp+16]
    mov edi, [ebp+24]

    ; Rechazar coordenadas iguales
    cmp ebx, edi
    je countInvalid

    ; Ordenar columnas
    jl horizontalReady

    xchg ebx, edi

horizontalReady:

    mov esi, [ebp+8]

    xor eax, eax
    mov ecx, PIECE_COUNT

horizontalLoop:

    ; Ignorar piezas capturadas
    cmp DWORD PTR [esi+P_DEAD], 0
    jne horizontalNext

    ; Verificar fila
    mov edx, [esi+P_ROW]
    cmp edx, [ebp+12]
    jne horizontalNext

    ; Verificar columna intermedia
    mov edx, [esi+P_COL]

    cmp edx, ebx
    jle horizontalNext

    cmp edx, edi
    jge horizontalNext

    ; Contar pieza
    inc eax

horizontalNext:

    add esi, PIECE_SIZE

    dec ecx
    jnz horizontalLoop

    jmp countEnd

; ------------------------------------------
; Linea vertical
; ------------------------------------------

countVertical:

    mov ebx, [ebp+12]
    mov edi, [ebp+20]

    ; Ordenar filas
    cmp ebx, edi
    jl verticalReady

    xchg ebx, edi

verticalReady:

    mov esi, [ebp+8]

    xor eax, eax
    mov ecx, PIECE_COUNT

verticalLoop:

    ; Ignorar piezas capturadas
    cmp DWORD PTR [esi+P_DEAD], 0
    jne verticalNext

    ; Verificar columna
    mov edx, [esi+P_COL]
    cmp edx, [ebp+16]
    jne verticalNext

    ; Verificar fila intermedia
    mov edx, [esi+P_ROW]

    cmp edx, ebx
    jle verticalNext

    cmp edx, edi
    jge verticalNext

    ; Contar pieza
    inc eax

verticalNext:

    add esi, PIECE_SIZE

    dec ecx
    jnz verticalLoop

    jmp countEnd

countInvalid:

    mov eax, -1

countEnd:

    pop edi
    pop esi
    pop ebx

    pop ebp
    ret

asmGetStoneCountAtLine ENDP


; ==========================================
; GENERAL - JIANG
; ==========================================

asmCanMoveJIANG PROC

    push ebp
    mov ebp, esp

    push esi

    mov eax, [ebp+12]
    imul eax, eax, PIECE_SIZE

    mov esi, [ebp+8]
    add esi, eax

    ; Verificar si existe una captura
    mov eax, [ebp+16]
    cmp eax, -1
    je jiangNormal

    ; Obtener pieza de destino
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Verificar si es otro general
    cmp DWORD PTR [edx+P_TYPE], JIANG
    jne jiangNormal

    ; Deben estar en la misma columna
    mov eax, [esi+P_COL]
    cmp eax, [ebp+24]
    jne jiangNormal

    ; Contar piezas intermedias
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]
    push DWORD PTR [ebp+8]

    call asmGetStoneCountAtLine
    add esp, 20

    cmp eax, 0
    sete al
    movzx eax, al

    jmp jiangFinish

jiangNormal:

    ; Validar columnas del palacio
    cmp DWORD PTR [ebp+24], 3
    jl jiangInvalid

    cmp DWORD PTR [ebp+24], 5
    jg jiangInvalid

    ; Determinar color
    cmp DWORD PTR [esi+P_RED], 1
    je jiangRed

    ; Palacio negro
    cmp DWORD PTR [ebp+20], 2
    jg jiangInvalid

    jmp jiangRelation

jiangRed:

    ; Palacio rojo
    cmp DWORD PTR [ebp+20], 7
    jl jiangInvalid

jiangRelation:

    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]

    call asmRelation
    add esp, 16

    cmp eax, 1
    je jiangValid

    cmp eax, 10
    je jiangValid

    jmp jiangInvalid

jiangValid:

    mov eax, 1
    jmp jiangFinish

jiangInvalid:

    xor eax, eax

jiangFinish:

    pop esi
    pop ebp
    ret

asmCanMoveJIANG ENDP

; ==========================================
; CONSEJERO - SHI
; ==========================================

asmCanMoveSHI PROC

    push ebp
    mov ebp, esp

    mov eax, [ebp+12]
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Validar columnas del palacio
    cmp DWORD PTR [ebp+24], 3
    jl shiInvalid

    cmp DWORD PTR [ebp+24], 5
    jg shiInvalid

    ; Determinar color
    cmp DWORD PTR [edx+P_RED], 1
    je shiRed

    ; Palacio negro
    cmp DWORD PTR [ebp+20], 2
    jg shiInvalid

    jmp shiRelation

shiRed:

    ; Palacio rojo
    cmp DWORD PTR [ebp+20], 7
    jl shiInvalid

shiRelation:

    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [edx+P_COL]
    push DWORD PTR [edx+P_ROW]

    call asmRelation
    add esp, 16

    ; Una posicion diagonal
    cmp eax, 11
    sete al
    movzx eax, al

    jmp shiFinish

shiInvalid:

    xor eax, eax

shiFinish:

    pop ebp
    ret

asmCanMoveSHI ENDP

; ==========================================
; ELEFANTE - XIANG
; ==========================================

asmCanMoveXIANG PROC

    push ebp
    mov ebp, esp
    push esi

    mov eax, [ebp+12]
    imul eax, eax, PIECE_SIZE

    mov esi, [ebp+8]
    add esi, eax

    ; Movimiento diagonal de dos posiciones
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]

    call asmRelation
    add esp, 16

    cmp eax, 22
    jne xiangInvalid

    ; Verificar color
    cmp DWORD PTR [esi+P_RED], 1
    je xiangRed

    ; Negro: filas 0 a 4
    cmp DWORD PTR [ebp+20], 4
    jg xiangInvalid

    jmp xiangEye

xiangRed:

    ; Rojo: filas 5 a 9
    cmp DWORD PTR [ebp+20], 5
    jl xiangInvalid

xiangEye:

    ; Calcular columna intermedia
    mov eax, [esi+P_COL]
    add eax, [ebp+24]
    shr eax, 1

    push eax

    ; Calcular fila intermedia
    mov eax, [esi+P_ROW]
    add eax, [ebp+20]
    shr eax, 1

    push eax
    push DWORD PTR [ebp+8]

    call asmGetStoneId
    add esp, 12

    cmp eax, -1
    jne xiangInvalid

    mov eax, 1
    jmp xiangFinish

xiangInvalid:

    xor eax, eax

xiangFinish:

    pop esi
    pop ebp
    ret

asmCanMoveXIANG ENDP

; ==========================================
; CABALLO - MA
; ==========================================

asmCanMoveMA PROC

    push ebp
    mov ebp, esp
    push esi

    mov eax, [ebp+12]
    imul eax, eax, PIECE_SIZE

    mov esi, [ebp+8]
    add esi, eax

    ; Calcular relacion entre coordenadas
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]

    call asmRelation
    add esp, 16

    cmp eax, 12
    je maHorizontal

    cmp eax, 21
    je maVertical

    jmp maInvalid

maHorizontal:

    ; Columna intermedia
    mov eax, [esi+P_COL]
    add eax, [ebp+24]
    shr eax, 1

    push eax
    push DWORD PTR [esi+P_ROW]
    push DWORD PTR [ebp+8]

    call asmGetStoneId
    add esp, 12

    jmp maCheck

maVertical:

    ; Fila intermedia
    mov eax, [esi+P_ROW]
    add eax, [ebp+20]
    shr eax, 1

    push DWORD PTR [esi+P_COL]
    push eax
    push DWORD PTR [ebp+8]

    call asmGetStoneId
    add esp, 12

maCheck:

    ; La posicion intermedia debe estar vacia
    cmp eax, -1
    jne maInvalid

    mov eax, 1
    jmp maFinish

maInvalid:

    xor eax, eax

maFinish:

    pop esi
    pop ebp
    ret

asmCanMoveMA ENDP


; ==========================================
; Regla de movimiento de la torre (CHE)
; ==========================================

asmCanMoveCHE PROC

    push ebp
    mov ebp, esp

    ; Parametros:
    ; [ebp+8]  = pieces
    ; [ebp+12] = moveId
    ; [ebp+16] = killId
    ; [ebp+20] = row
    ; [ebp+24] = col

    mov eax, [ebp+12]

    ; Validar identificador
    cmp eax, 0
    jl cheFalse

    cmp eax, PIECE_COUNT
    jge cheFalse

    ; Calcular direccion de la pieza
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Verificar que la pieza este viva
    cmp DWORD PTR [edx+P_DEAD], 0
    jne cheFalse

    ; Enviar parametros en orden inverso
    push DWORD PTR [ebp+24]     ; col2
    push DWORD PTR [ebp+20]     ; row2
    push DWORD PTR [edx+P_COL]  ; col1
    push DWORD PTR [edx+P_ROW]  ; row1
    push DWORD PTR [ebp+8]      ; pieces

    call asmGetStoneCountAtLine

    ; Liberar los 5 parametros
    add esp, 20

    ; Debe haber cero piezas intermedias
    cmp eax, 0
    jne cheFalse

    mov eax, 1
    jmp cheEnd

cheFalse:

    xor eax, eax

cheEnd:

    pop ebp
    ret

asmCanMoveCHE ENDP


; ==========================================
; Regla de movimiento del canon (PAO)
; ==========================================

asmCanMovePAO PROC

    push ebp
    mov ebp, esp

    ; Parametros:
    ; [ebp+8]  = pieces
    ; [ebp+12] = moveId
    ; [ebp+16] = killId
    ; [ebp+20] = row
    ; [ebp+24] = col

    mov eax, [ebp+12]

    ; Validar identificador
    cmp eax, 0
    jl paoFalse

    cmp eax, PIECE_COUNT
    jge paoFalse

    ; Calcular direccion de la pieza
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Verificar que la pieza este viva
    cmp DWORD PTR [edx+P_DEAD], 0
    jne paoFalse

    ; Contar piezas intermedias
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [edx+P_COL]
    push DWORD PTR [edx+P_ROW]
    push DWORD PTR [ebp+8]

    call asmGetStoneCountAtLine

    add esp, 20

    ; Verificar si existe captura
    cmp DWORD PTR [ebp+16], -1
    je paoNoCapture

    ; Con captura debe existir un obstaculo
    cmp eax, 1
    je paoTrue

    jmp paoFalse

paoNoCapture:

    ; Sin captura no debe haber obstaculos
    cmp eax, 0
    je paoTrue

    jmp paoFalse

paoTrue:

    mov eax, 1
    jmp paoEnd

paoFalse:

    xor eax, eax

paoEnd:

    pop ebp
    ret

asmCanMovePAO ENDP


; ==========================================
; SOLDADO - BING
; ==========================================

asmCanMoveBING PROC

    push ebp
    mov ebp, esp
    push esi

    mov eax, [ebp+12]
    imul eax, eax, PIECE_SIZE

    mov esi, [ebp+8]
    add esi, eax

    ; Calcular relacion
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]

    call asmRelation
    add esp, 16

    ; Solo una posicion ortogonal
    cmp eax, 1
    je bingDirection

    cmp eax, 10
    jne bingInvalid

bingDirection:

    mov eax, [ebp+20]

    cmp DWORD PTR [esi+P_RED], 1
    je bingRed

    ; ------------------------------
    ; Soldado negro
    ; ------------------------------

    cmp eax, [esi+P_ROW]

    ; No puede retroceder
    jl bingInvalid

    ; Movimiento hacia adelante
    jg bingValid

    ; Movimiento lateral
    cmp DWORD PTR [esi+P_ROW], 5
    jl bingInvalid

    jmp bingValid

bingRed:

    ; ------------------------------
    ; Soldado rojo
    ; ------------------------------

    cmp eax, [esi+P_ROW]

    ; No puede retroceder
    jg bingInvalid

    ; Movimiento hacia adelante
    jl bingValid

    ; Movimiento lateral
    cmp DWORD PTR [esi+P_ROW], 4
    jg bingInvalid

bingValid:

    mov eax, 1
    jmp bingFinish

bingInvalid:

    xor eax, eax

bingFinish:

    pop esi
    pop ebp
    ret

asmCanMoveBING ENDP


; ==========================================
; VALIDACION GENERAL DE MOVIMIENTOS
; ==========================================

asmCanMove PROC

    push ebp
    mov ebp, esp

    push esi
    push edi

    ; [ebp+8]  = pieces
    ; [ebp+12] = moveId
    ; [ebp+16] = killId
    ; [ebp+20] = row
    ; [ebp+24] = col

    ; ------------------------------
    ; Validar identificador
    ; ------------------------------

    mov eax, [ebp+12]

    cmp eax, 0
    jl canMoveInvalid

    cmp eax, PIECE_COUNT
    jge canMoveInvalid

    ; Validar fila: 0 a 9
    cmp DWORD PTR [ebp+20], 0
    jl canMoveInvalid

    cmp DWORD PTR [ebp+20], 9
    jg canMoveInvalid

    ; Validar columna: 0 a 8
    cmp DWORD PTR [ebp+24], 0
    jl canMoveInvalid

    cmp DWORD PTR [ebp+24], 8
    jg canMoveInvalid

    ; Obtener direccion de la pieza
    imul eax, eax, PIECE_SIZE

    mov esi, [ebp+8]
    add esi, eax

    ; La pieza debe estar viva
    cmp DWORD PTR [esi+P_DEAD], 0
    jne canMoveInvalid

    ; ------------------------------
    ; Validar destino diferente
    ; ------------------------------

    mov eax, [esi+P_ROW]
    cmp eax, [ebp+20]
    jne canMoveTarget

    mov eax, [esi+P_COL]
    cmp eax, [ebp+24]
    je canMoveInvalid

canMoveTarget:

    ; Verificar pieza real en destino
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [ebp+8]

    call asmGetStoneId
    add esp, 12

    cmp eax, [ebp+16]
    jne canMoveInvalid

    ; ------------------------------
    ; Comparar colores
    ; ------------------------------

    push DWORD PTR [ebp+16]
    push DWORD PTR [ebp+12]
    push DWORD PTR [ebp+8]

    call asmSameColor
    add esp, 12

    cmp eax, 1
    je canMoveInvalid

    ; ------------------------------
    ; Obtener tipo de pieza
    ; ------------------------------

    mov eax, [esi+P_TYPE]

    cmp eax, JIANG
    je dispatchJIANG

    cmp eax, SHI
    je dispatchSHI

    cmp eax, XIANG
    je dispatchXIANG

    cmp eax, MA
    je dispatchMA

    cmp eax, CHE
    je dispatchCHE

    cmp eax, PAO
    je dispatchPAO

    cmp eax, BING
    je dispatchBING

    jmp canMoveInvalid

    ; ------------------------------
    ; Seleccionar procedimiento
    ; ------------------------------

dispatchJIANG:

    mov edi, OFFSET asmCanMoveJIANG
    jmp callRule

dispatchSHI:

    mov edi, OFFSET asmCanMoveSHI
    jmp callRule

dispatchXIANG:

    mov edi, OFFSET asmCanMoveXIANG
    jmp callRule

dispatchMA:

    mov edi, OFFSET asmCanMoveMA
    jmp callRule

dispatchCHE:

    mov edi, OFFSET asmCanMoveCHE
    jmp callRule

dispatchPAO:

    mov edi, OFFSET asmCanMovePAO
    jmp callRule

dispatchBING:

    mov edi, OFFSET asmCanMoveBING

callRule:

    ; Enviar los cinco parametros
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [ebp+16]
    push DWORD PTR [ebp+12]
    push DWORD PTR [ebp+8]

    ; Ejecutar la regla seleccionada
    call edi

    add esp, 20

    jmp canMoveFinish

canMoveInvalid:

    xor eax, eax

canMoveFinish:

    pop edi
    pop esi
    pop ebp

    ret

asmCanMove ENDP


; ==========================================
; DETECTAR JAQUE
; ==========================================

asmIsInCheck PROC

    push ebp
    mov ebp, esp

    push ebx
    push esi
    push edi

    ; [ebp+8]  = pieces
    ; [ebp+12] = color del general

    mov esi, [ebp+8]

    ; ID del general negro
    mov ebx, 4

    cmp DWORD PTR [ebp+12], 1
    jne checkGeneralReady

    ; ID del general rojo
    mov ebx, 20

checkGeneralReady:

    ; Obtener direccion del general
    mov eax, ebx
    imul eax, eax, PIECE_SIZE
    add esi, eax

    ; Si el general esta muerto
    cmp DWORD PTR [esi+P_DEAD], 0
    jne checkTrue

    ; Comenzar recorrido de piezas
    xor edi, edi

checkLoop:

    cmp edi, PIECE_COUNT
    jge checkFalse

    ; Obtener direccion de pieza actual
    mov eax, edi
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Ignorar piezas capturadas
    cmp DWORD PTR [edx+P_DEAD], 0
    jne checkNext

    ; Ignorar piezas del mismo color
    mov eax, [edx+P_RED]
    cmp eax, [ebp+12]
    je checkNext

    ; Verificar si puede capturar al general
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]
    push ebx
    push edi
    push DWORD PTR [ebp+8]

    call asmCanMove
    add esp, 20

    cmp eax, 1
    je checkTrue

checkNext:

    inc edi
    jmp checkLoop

checkTrue:

    mov eax, 1
    jmp checkFinish

checkFalse:

    xor eax, eax

checkFinish:

    pop edi
    pop esi
    pop ebx
    pop ebp

    ret

asmIsInCheck ENDP


; ==========================================
; VALIDAR MOVIMIENTO SEGURO
; ==========================================

asmCanMoveSafe PROC

    push ebp
    mov ebp, esp

    ; Variables locales
    sub esp, 12

    ; [ebp-4]  = fila original
    ; [ebp-8]  = columna original
    ; [ebp-12] = estado original de captura

    push ebx
    push esi
    push edi

    ; Primero validar regla de movimiento
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [ebp+16]
    push DWORD PTR [ebp+12]
    push DWORD PTR [ebp+8]

    call asmCanMove
    add esp, 20

    cmp eax, 1
    jne safeInvalid

    ; Obtener pieza que se mueve
    mov eax, [ebp+12]
    imul eax, eax, PIECE_SIZE

    mov esi, [ebp+8]
    add esi, eax

    ; Guardar fila original
    mov eax, [esi+P_ROW]
    mov [ebp-4], eax

    ; Guardar columna original
    mov eax, [esi+P_COL]
    mov [ebp-8], eax

    ; Guardar color
    mov ebx, [esi+P_RED]

    ; Verificar si existe captura
    xor edi, edi

    mov eax, [ebp+16]
    cmp eax, -1
    je safeSimulate

    ; Obtener pieza capturada
    imul eax, eax, PIECE_SIZE

    mov edi, [ebp+8]
    add edi, eax

    ; Guardar estado original
    mov eax, [edi+P_DEAD]
    mov [ebp-12], eax

    ; Simular captura
    mov DWORD PTR [edi+P_DEAD], 1

safeSimulate:

    ; Simular movimiento
    mov eax, [ebp+20]
    mov [esi+P_ROW], eax

    mov eax, [ebp+24]
    mov [esi+P_COL], eax

    ; Comprobar seguridad del general
    push ebx
    push DWORD PTR [ebp+8]

    call asmIsInCheck
    add esp, 8

    ; Guardar resultado
    mov ebx, eax

    ; Restaurar fila
    mov eax, [ebp-4]
    mov [esi+P_ROW], eax

    ; Restaurar columna
    mov eax, [ebp-8]
    mov [esi+P_COL], eax

    ; Restaurar pieza capturada
    test edi, edi
    jz safeResult

    mov eax, [ebp-12]
    mov [edi+P_DEAD], eax

safeResult:

    ; Jaque = movimiento ilegal
    cmp ebx, 0
    sete al
    movzx eax, al

    jmp safeFinish

safeInvalid:

    xor eax, eax

safeFinish:

    pop edi
    pop esi
    pop ebx

    mov esp, ebp
    pop ebp

    ret

asmCanMoveSafe ENDP


; ==========================================
; DETECTAR GANADOR
; ==========================================
asmCheckWinner PROC

    push ebp
    mov ebp, esp

    mov edx, [ebp+8]

    ; Comprobar general negro
    cmp DWORD PTR [edx+4*PIECE_SIZE+P_DEAD], 1
    je winnerRed

    ; Comprobar general rojo
    cmp DWORD PTR [edx+20*PIECE_SIZE+P_DEAD], 1
    je winnerBlack

    ; No existe ganador
    xor eax, eax
    jmp winnerFinish

winnerRed:

    ; Comprobar que el general rojo este vivo
    cmp DWORD PTR [edx+20*PIECE_SIZE+P_DEAD], 0
    jne winnerNone

    mov eax, 1
    jmp winnerFinish

winnerBlack:

    mov eax, 2
    jmp winnerFinish

winnerNone:

    xor eax, eax

winnerFinish:

    pop ebp
    ret

asmCheckWinner ENDP


; ==========================================
; BUSCAR MOVIMIENTOS LEGALES
; ==========================================

asmHasLegalMove PROC

    push ebp
    mov ebp, esp

    push ebx
    push esi
    push edi

    ; [ebp+8]  = pieces
    ; [ebp+12] = turn

    ; ID de pieza
    xor ebx, ebx

legalPieceLoop:

    cmp ebx, PIECE_COUNT
    jge legalFalse

    ; Obtener direccion
    mov eax, ebx
    imul eax, eax, PIECE_SIZE

    mov edx, [ebp+8]
    add edx, eax

    ; Ignorar piezas muertas
    cmp DWORD PTR [edx+P_DEAD], 0
    jne legalNextPiece

    ; Verificar color
    mov eax, [edx+P_RED]
    cmp eax, [ebp+12]
    jne legalNextPiece

    ; Fila inicial
    xor esi, esi

legalRowLoop:

    cmp esi, 10
    jge legalNextPiece

    ; Columna inicial
    xor edi, edi

legalColLoop:

    cmp edi, 9
    jge legalNextRow

    ; Obtener pieza en destino
    push edi
    push esi
    push DWORD PTR [ebp+8]

    call asmGetStoneId
    add esp, 12

    ; Validar movimiento seguro
    push edi
    push esi
    push eax
    push ebx
    push DWORD PTR [ebp+8]

    call asmCanMoveSafe
    add esp, 20

    ; Si existe un movimiento legal
    cmp eax, 1
    je legalTrue

    inc edi
    jmp legalColLoop

legalNextRow:

    inc esi
    jmp legalRowLoop

legalNextPiece:

    inc ebx
    jmp legalPieceLoop

legalTrue:

    mov eax, 1
    jmp legalFinish

legalFalse:

    xor eax, eax

legalFinish:

    pop edi
    pop esi
    pop ebx
    pop ebp

    ret

asmHasLegalMove ENDP


; ==========================================
; ESTADO FINAL DE LA PARTIDA
; ==========================================

asmGameResult PROC

    push ebp
    mov ebp, esp

    ; [ebp+8]  = pieces
    ; [ebp+12] = turno actual

    ; Verificar captura del general
    push DWORD PTR [ebp+8]

    call asmCheckWinner
    add esp, 4

    cmp eax, 0
    jne gameResultEnd

    ; Verificar movimientos legales
    push DWORD PTR [ebp+12]
    push DWORD PTR [ebp+8]

    call asmHasLegalMove
    add esp, 8

    cmp eax, 1
    je gameContinue

    ; El jugador actual pierde
    cmp DWORD PTR [ebp+12], 1
    je gameBlackWins

    ; Ganador rojo
    mov eax, 1
    jmp gameResultEnd

gameBlackWins:

    mov eax, 2
    jmp gameResultEnd

gameContinue:

    xor eax, eax

gameResultEnd:

    pop ebp
    ret

asmGameResult ENDP


; ==========================================
; DETECTAR GENERALES ENFRENTADOS
; ==========================================

asmHongMenFeast PROC

    push ebp
    mov ebp, esp

    push esi
    push edi

    ; [ebp+8] = pieces

    ; Direccion del general negro
    mov esi, [ebp+8]
    add esi, 4 * PIECE_SIZE

    ; Direccion del general rojo
    mov edi, [ebp+8]
    add edi, 20 * PIECE_SIZE

    ; Ambos generales deben estar vivos
    cmp DWORD PTR [esi+P_DEAD], 0
    jne feastFalse

    cmp DWORD PTR [edi+P_DEAD], 0
    jne feastFalse

    ; Verificar misma columna
    mov eax, [esi+P_COL]
    cmp eax, [edi+P_COL]
    jne feastFalse

    ; Contar piezas intermedias
    push DWORD PTR [edi+P_COL]
    push DWORD PTR [edi+P_ROW]
    push DWORD PTR [esi+P_COL]
    push DWORD PTR [esi+P_ROW]
    push DWORD PTR [ebp+8]

    call asmGetStoneCountAtLine
    add esp, 20

    ; Si no hay obstaculos
    cmp eax, 0
    sete al
    movzx eax, al

    jmp feastEnd

feastFalse:

    xor eax, eax

feastEnd:

    pop edi
    pop esi
    pop ebp

    ret

asmHongMenFeast ENDP


; ==========================================
; DESHACER MOVIMIENTO
; ==========================================

asmUndoMove PROC

    push ebp
    mov ebp, esp

    ; Parametros:
    ; [ebp+8]  = pieces
    ; [ebp+12] = moveId
    ; [ebp+16] = killId
    ; [ebp+20] = rowFrom
    ; [ebp+24] = colFrom
    ; [ebp+28] = turn

    ; Validar ID de pieza movida
    mov eax, [ebp+12]

    cmp eax, 0
    jl undoInvalid

    cmp eax, PIECE_COUNT
    jge undoInvalid

    ; Validar fila original
    cmp DWORD PTR [ebp+20], 0
    jl undoInvalid

    cmp DWORD PTR [ebp+20], 9
    jg undoInvalid

    ; Validar columna original
    cmp DWORD PTR [ebp+24], 0
    jl undoInvalid

    cmp DWORD PTR [ebp+24], 8
    jg undoInvalid

    ; Validar ID de captura
    mov eax, [ebp+16]

    cmp eax, -1
    jl undoInvalid

    cmp eax, PIECE_COUNT
    jge undoInvalid

    cmp eax, [ebp+12]
    je undoInvalid

    ; ------------------------------
    ; Restaurar posicion original
    ; ------------------------------

    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [ebp+12]
    push DWORD PTR [ebp+8]

    call asmMoveStone
    add esp, 16

    ; ------------------------------
    ; Recuperar pieza capturada
    ; ------------------------------

    cmp DWORD PTR [ebp+16], -1
    je undoTurn

    push DWORD PTR [ebp+16]
    push DWORD PTR [ebp+8]

    call asmReviveStone
    add esp, 8

undoTurn:

    ; ------------------------------
    ; Restaurar turno anterior
    ; ------------------------------

    push DWORD PTR [ebp+28]

    call asmChangeTurn
    add esp, 4

    jmp undoEnd

undoInvalid:

    ; Conservar turno actual
    mov eax, [ebp+28]

undoEnd:

    pop ebp

    ret

asmUndoMove ENDP


; ==========================================
; EJECUTAR MOVIMIENTO
; ==========================================


asmDoMoveStone PROC

    push ebp
    mov ebp, esp

    ; [ebp+8]  = pieces
    ; [ebp+12] = moveId
    ; [ebp+16] = killId
    ; [ebp+20] = row
    ; [ebp+24] = col
    ; [ebp+28] = turn

    ; Verificar si existe captura
    cmp DWORD PTR [ebp+16], -1
    je doMovePosition

    ; Capturar pieza
    push DWORD PTR [ebp+16]
    push DWORD PTR [ebp+8]

    call asmKillStone
    add esp, 8

doMovePosition:

    ; Mover pieza
    push DWORD PTR [ebp+24]
    push DWORD PTR [ebp+20]
    push DWORD PTR [ebp+12]
    push DWORD PTR [ebp+8]

    call asmMoveStone
    add esp, 16

    ; Cambiar turno
    push DWORD PTR [ebp+28]

    call asmChangeTurn
    add esp, 4

    ; EAX contiene el nuevo turno

    pop ebp
    ret

asmDoMoveStone ENDP


END
