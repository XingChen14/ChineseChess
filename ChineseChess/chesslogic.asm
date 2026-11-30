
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


PUBLIC asmGetStoneId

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

PUBLIC asmInit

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

PUBLIC asmKillStone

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

PUBLIC asmReviveStone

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

PUBLIC asmMoveStone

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

PUBLIC asmChangeTurn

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

PUBLIC asmCanSelect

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

PUBLIC asmSameColor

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

PUBLIC asmGetStoneCountAtLine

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


END
