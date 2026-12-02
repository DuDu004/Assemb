; ASCII Case Converter - MASM x86
; No C runtime or Irvine32. Win32 API is used only for console I/O.
.686
.model flat, stdcall
.stack 4096

; Ch.8: API prototypes and calling convention
GetStdHandle  PROTO STDCALL :DWORD
ReadConsoleA  PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ExitProcess   PROTO STDCALL :DWORD
includelib kernel32.lib

; Ch.3: data declarations
.data
    titleMsg BYTE "=== ASCII CASE CONVERTER ===",13,10,13,10,0
    prompt BYTE "Enter a string (1-80 ASCII characters): ",0
    originalMsg BYTE 13,10,"Original  : ",0
    upperMsg BYTE 13,10,"Uppercase : ",0
    lowerMsg BYTE 13,10,"Lowercase : ",0
    toggleMsg BYTE 13,10,"Toggle    : ",0
    errorMsg BYTE 13,10,"Invalid input. Use 1-80 printable ASCII characters.",13,10,0
    newLine BYTE 13,10,0
    inputBuf BYTE 128 DUP(0)
    outputBuf BYTE 81 DUP(0)
    msgLen DWORD ?
    charsRead DWORD ?
    charsWritten DWORD ?
    hIn DWORD ?
    hOut DWORD ?

.code
; Ch.5: procedures, Ch.8: INVOKE
main PROC
    invoke GetStdHandle, -10
    mov hIn, eax
    invoke GetStdHandle, -11
    mov hOut, eax
    mov edx, OFFSET titleMsg
    call PrintText
    mov edx, OFFSET prompt
    call PrintText

    invoke ReadConsoleA, hIn, ADDR inputBuf, SIZEOF inputBuf, ADDR charsRead, 0
    cmp eax, 0
    je BadInput

    ; Ch.4/6: remove the console line ending (CR/LF).
    mov ecx, charsRead
    cmp ecx, 0
    je BadInput
    cmp BYTE PTR inputBuf[ecx-1], 10
    je RemoveLF
    cmp BYTE PTR inputBuf[ecx-1], 13
    jne BadInput
    jmp RemoveCR
RemoveLF:
    dec ecx
    jz BadInput
    cmp BYTE PTR inputBuf[ecx-1], 13
    jne CheckLength
RemoveCR:
    dec ecx
CheckLength:
    cmp ecx, 1
    jb BadInput
    cmp ecx, 80
    ja BadInput
    mov msgLen, ecx
    mov BYTE PTR inputBuf[ecx], 0

    ; Ch.1/6/9: allow printable ASCII only (20h-7Eh).
    mov esi, OFFSET inputBuf
ValidateLoop:
    mov al, [esi]
    cmp al, 20h
    jb BadInput
    cmp al, 7Eh
    ja BadInput
    inc esi
    loop ValidateLoop

    mov edx, OFFSET originalMsg
    call PrintText
    mov edx, OFFSET inputBuf
    call PrintText

    mov edx, OFFSET upperMsg
    call PrintText
    mov bl, 0                      ; Mode 0: uppercase
    call ConvertCase
    mov edx, OFFSET outputBuf
    call PrintText

    mov edx, OFFSET lowerMsg
    call PrintText
    mov bl, 1                      ; Mode 1: lowercase
    call ConvertCase
    mov edx, OFFSET outputBuf
    call PrintText

    mov edx, OFFSET toggleMsg
    call PrintText
    mov bl, 2                      ; Mode 2: toggle case
    call ConvertCase
    mov edx, OFFSET outputBuf
    call PrintText
    mov edx, OFFSET newLine
    call PrintText
    invoke ExitProcess, 0

BadInput:
    mov edx, OFFSET errorMsg
    call PrintText
    invoke ExitProcess, 1
main ENDP

; Ch.4/5/6/9: indexed data, procedure, bit masks, strings.
; BL = mode; read original input, store result in outputBuf.
ConvertCase PROC USES esi edi ecx
    mov esi, OFFSET inputBuf
    mov edi, OFFSET outputBuf
    mov ecx, msgLen
ConvertLoop:
    mov al, [esi]
    mov dl, al
    or dl, 00100000b               ; Check letters without changing AL
    cmp dl, 'a'
    jb StoreChar
    cmp dl, 'z'
    ja StoreChar
    cmp bl, 0
    je MakeUpper
    cmp bl, 1
    je MakeLower
    xor al, 00100000b              ; Toggle bit 5
    jmp StoreChar
MakeUpper:
    and al, 11011111b              ; Clear bit 5
    jmp StoreChar
MakeLower:
    or al, 00100000b               ; Set bit 5
StoreChar:
    mov [edi], al
    inc esi
    inc edi
    loop ConvertLoop
    mov BYTE PTR [edi], 0
    ret
ConvertCase ENDP

; Ch.9: count bytes up to NUL. EDX = string address.
PrintText PROC
    mov ecx, 0
CountLoop:
    cmp BYTE PTR [edx+ecx], 0
    je PrintNow
    inc ecx
    jmp CountLoop
PrintNow:
    invoke WriteConsoleA, hOut, edx, ecx, ADDR charsWritten, 0
    ret
PrintText ENDP

END main
