; BOOT SECTOR TIC TAC TOE
; COOL IF THIS WAS 1977 
; (c) 2025 Alex Hauptman

bits 16
org 0x7C00

; VARIABLES AND DATA
board:      times 9 db ' '          ; 9 squares
turn:       db 'X'
lit_pipe:   db ' | ',0
dash_line:  db '---+---+---',0
turn_msg:   db 'Turn: ',0
winner_msg: db 'Winner: ',0
draw_msg:   db 'Game is a draw.',0
game_stat:  db 0                    ; 0 - running, 1 - over

; GAME STUFF
_start:
    cli                 ; disable interrupts while got inits
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00      ; initialize stack pointer 
    sub sp, 512         ; put stack below bootloader area
    sti                 ; re-enable interupts

game_loop:
    call clear_screen
    call draw_board
    call print_turn
    call get_key
    cmp byte [game_stat], 1
    je .game_over
    jmp game_loop

.game_over:
    mov dx, winner_msg
    call print_string
    cli
    hlt
    jmp .game_over     ; repeat forever ig

; BIOS STUFF
clear_screen:
    mov ax, 0x0600
    mov bh, 0x07
    mov cx, 0
    mov dx, 0x184F     ; 80x25 text
    int 0x10
    ret

; draw board
draw_board:
    mov dx, dash_line
    call print_string
    ; newline kinda. uses space
    mov dx, dash_line
    call print_string
    ret
; print whose turn it is 
print_turn:
    mov dx, turn_msg
    call print_string
    mov al, [turn]
    push ax
    call print_char
    pop ax
    mov dx, dash_line
    call print_string

    ret

get_key:
    xor ax, ax
    mov ah, 0x00
    int 0x16            
    cmp al, 'q'
    je .set_over
    cmp al, 'Q'
    je .set_over
    ret

.set_over:
    mov byte [game_stat], 1
    ret

; print a character in al
print_char:
    pusha             
    mov ah, 0x0E
    ; bh is page and bl is attribute
    mov bh, 0x00
    mov bl, 0x07
    int 0x10
    popa
    ret

print_string:
    pusha
.print_loop:
    mov al, [dx]
    cmp al, 0
    je .done_ps
    ; print character in AL
    call print_char
    inc dx
    jmp .print_loop
.done_ps:
    popa
    ret

; MAKE IT BOOT
; pad to 510 bytes and boot signature
times 510 - ($ - $$) db 0
dw 0xAA55
