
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

.code

PUBLIC asmRelation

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


END
