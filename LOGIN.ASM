;================================================================
;  SECURE LOGIN & AUTHENTICATION SYSTEM
;  Platform : Intel 8086 (EMU8086 / MASM / TASM Compatible)
;  Author   : COAL Semester Project
;  Date     : June 2026
;
;  Description:
;    A menu-driven login and authentication system that
;    demonstrates core Computer Organization and Assembly
;    Language concepts including string handling, memory
;    management, loops, conditional branching, procedures,
;    arrays, stack operations, and interrupt-based I/O.
;
;  Features:
;    1.  Multi-user authentication (3 pre-loaded users)
;    2.  Password masking (echo '*' during input)
;    3.  Three-attempt lockout with simulated cooldown
;    4.  Password strength validation (Weak / Medium / Strong)
;    5.  Password change with verification
;    6.  Password recovery via security questions
;    7.  User dashboard (Profile, Stats, Settings)
;    8.  Login statistics tracking (success / fail counts)
;    9.  Comprehensive input validation & error handling
;
;  Assembly Concepts Demonstrated:
;    - String manipulation (byte-by-byte compare, copy)
;    - Memory addressing (computed array offsets)
;    - Data storage & retrieval (fixed-size record arrays)
;    - Loops (LOOP, CMP/JNE counted loops, REP STOSB)
;    - Conditional branching (JE, JNE, JB, JA, JAE, JZ, JNZ)
;    - Procedures (CALL/RET, PROC/ENDP)
;    - Stack operations (PUSH/POP register preservation)
;    - DOS Interrupts (INT 21H functions 02H,08H,09H,4CH)
;    - BIOS Interrupts (INT 10H for screen clearing)
;================================================================

.MODEL SMALL
.STACK 256

;================================================================
;                      DATA SEGMENT
;================================================================
.DATA

;--------------------------------------------------------------
; Constants
;--------------------------------------------------------------
MAX_USERS    EQU 5          ; Maximum user slots
NAME_SIZE    EQU 16         ; Bytes per username slot
PASS_SIZE    EQU 16         ; Bytes per password slot
QUES_SIZE    EQU 48         ; Bytes per security question
ANS_SIZE     EQU 16         ; Bytes per security answer
MAX_ATTEMPTS EQU 3          ; Login attempts before lockout
BUF_SIZE     EQU 32         ; General input buffer size

;--------------------------------------------------------------
; User Database — fixed-size parallel arrays
; Each slot is padded with zeros to its fixed width.
; Strings are null-terminated within their slots.
;--------------------------------------------------------------
num_users    DB 3           ; Number of active user records

; Usernames: 5 slots x 16 bytes (null-terminated, zero-padded)
usernames    DB 'admin',    11 DUP(0)   ; Index 0
             DB 'student',   9 DUP(0)   ; Index 1
             DB 'guest',    11 DUP(0)   ; Index 2
             DB NAME_SIZE DUP(0)        ; Index 3 (empty)
             DB NAME_SIZE DUP(0)        ; Index 4 (empty)

; Passwords: 5 slots x 16 bytes (null-terminated, zero-padded)
passwords    DB 'Admin@123', 7 DUP(0)   ; Index 0
             DB 'Pass@456',  8 DUP(0)   ; Index 1
             DB 'Guest@789', 7 DUP(0)   ; Index 2
             DB PASS_SIZE DUP(0)        ; Index 3
             DB PASS_SIZE DUP(0)        ; Index 4

; Security Questions: 5 slots x 48 bytes
sec_ques     DB 'What is your favorite color?', 20 DUP(0)
             DB 'What is your pet name?',      26 DUP(0)
             DB 'What is your birth city?',    24 DUP(0)
             DB QUES_SIZE DUP(0)
             DB QUES_SIZE DUP(0)

; Security Answers: 5 slots x 16 bytes
sec_ans      DB 'blue',   12 DUP(0)
             DB 'buddy',  11 DUP(0)
             DB 'lahore', 10 DUP(0)
             DB ANS_SIZE DUP(0)
             DB ANS_SIZE DUP(0)

;--------------------------------------------------------------
; Login Statistics — one counter per user slot
;--------------------------------------------------------------
login_success DB MAX_USERS DUP(0)       ; Successful login counts
login_fail    DB MAX_USERS DUP(0)       ; Failed login counts

;--------------------------------------------------------------
; Session State
;--------------------------------------------------------------
attempt_cnt  DB 0           ; Failed attempts this session
current_user DB 0FFH        ; Logged-in user index (FFH=none)
locked_flag  DB 0           ; 1 = account is locked

;--------------------------------------------------------------
; Input Buffers (scratch space for keyboard input)
;--------------------------------------------------------------
inp_buf      DB BUF_SIZE DUP(0)         ; General input
pass_buf     DB PASS_SIZE DUP(0)        ; Password input
new_pw_buf   DB PASS_SIZE DUP(0)        ; New password scratch

;--------------------------------------------------------------
; Display Messages ($-terminated for INT 21H / AH=09H)
;--------------------------------------------------------------

; ---- Title & Main Menu ----
msg_title    DB 13,10
             DB '  ================================================',13,10
             DB '  ||  SECURE LOGIN & AUTHENTICATION SYSTEM      ||',13,10
             DB '  ||           8086 Assembly Language            ||',13,10
             DB '  ================================================',13,10,'$'

msg_menu     DB 13,10
             DB '      [1] Login',13,10
             DB '      [2] Recover Password',13,10
             DB '      [3] Register',13,10
             DB '      [4] Exit',13,10
             DB 13,10
             DB '      Enter your choice: $'

; ---- Login ----
msg_user     DB 13,10,'      Username : $'
msg_pass     DB '      Password : $'

msg_granted  DB 13,10
             DB '      +--------------------------------------+',13,10
             DB '      |         >>> ACCESS GRANTED <<<        |',13,10
             DB '      |        Welcome to the system.         |',13,10
             DB '      +--------------------------------------+',13,10,'$'

msg_denied   DB 13,10
             DB '      +--------------------------------------+',13,10
             DB '      |         >>> ACCESS DENIED <<<         |',13,10
             DB '      |       Invalid credentials.            |',13,10
             DB '      +--------------------------------------+',13,10,'$'

msg_remain   DB '      Attempts remaining: $'

; ---- Dashboard ----
msg_dash     DB 13,10
             DB '  ================================================',13,10
             DB '  ||              USER DASHBOARD                ||',13,10
             DB '  ================================================',13,10,'$'

msg_welc     DB '      Welcome, $'
msg_excl     DB '!',13,10,'$'

msg_dmenu    DB 13,10
             DB '      [1] View Profile',13,10
             DB '      [2] Change Password',13,10
             DB '      [3] View Login Statistics',13,10
             DB '      [4] Logout',13,10
             DB 13,10
             DB '      Enter your choice: $'

msg_logoff   DB 13,10,'      Logged out successfully.',13,10,'$'

; ---- Profile ----
msg_phdr     DB 13,10
             DB '      ----------- Your Profile -----------',13,10,'$'
msg_ulbl     DB '      Username      : $'
msg_plbl     DB '      Password      : $'
msg_qlbl     DB '      Security Q    : $'

; ---- Password Change ----
msg_oldpw    DB 13,10,'      Enter current password  : $'
msg_newpw    DB '      Enter new password      : $'
msg_cfmpw    DB '      Confirm new password    : $'
msg_pwok     DB 13,10,'      Password changed successfully!',13,10,'$'
msg_pwmis    DB 13,10,'      Error: Passwords do not match!',13,10,'$'
msg_pwbad    DB 13,10,'      Error: Incorrect current password!',13,10,'$'

; ---- Password Strength ----
msg_stren    DB '      Password Strength : $'
msg_weak     DB 'WEAK',13,10,'$'
msg_med      DB 'MEDIUM',13,10,'$'
msg_strng    DB 'STRONG',13,10,'$'
msg_pwarn    DB '      Tip: Use 8+ chars with uppercase letters,',13,10
             DB '           digits, and special characters.',13,10,'$'

; ---- Login Statistics ----
msg_shdr     DB 13,10
             DB '      -------- Login Statistics --------',13,10,'$'
msg_slbl     DB '      Successful logins  : $'
msg_flbl     DB '      Failed logins      : $'

; ---- Password Recovery ----
msg_ruser    DB 13,10,'      Enter username for recovery : $'
msg_rques    DB '      Security Question : $'
msg_rans     DB '      Your Answer      : $'
msg_rok      DB 13,10,'      Identity verified! Enter new password.',13,10,'$'
msg_rfail    DB 13,10,'      Error: Incorrect answer!',13,10,'$'
msg_nouser   DB 13,10,'      Error: Username not found!',13,10,'$'

; ---- Registration ----
msg_regfull  DB 13,10,'      Error: Maximum user capacity reached!',13,10,'$'
msg_regdup   DB 13,10,'      Error: Username already exists!',13,10,'$'
msg_regusr   DB 13,10,'      Choose Username : $'
msg_regpw    DB '      Choose Password : $'
msg_regq     DB '      Security Q      : $'
msg_rega     DB '      Security Answer : $'
msg_regok    DB 13,10,'      Registration successful! You may now login.',13,10,'$'

; ---- Lockout ----
msg_lock     DB 13,10
             DB '      !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!',13,10
             DB '      !!      SECURITY WARNING            !!',13,10
             DB '      !!  Account locked - too many       !!',13,10
             DB '      !!  failed login attempts.          !!',13,10
             DB '      !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!',13,10
             DB 13,10
             DB '      Please wait for cooldown...',13,10,'$'
msg_cool     DB '      Cooldown : $'
msg_secs     DB ' seconds remaining...',13,10,'$'
msg_unlock   DB 13,10,'      Account unlocked. You may try again.',13,10,'$'

; ---- General ----
msg_inval    DB 13,10,'      Invalid choice! Please try again.',13,10,'$'
msg_anykey   DB 13,10,'      Press any key to continue...$'
msg_sep      DB '      ------------------------------------------',13,10,'$'
msg_bye      DB 13,10
             DB '      Thank you for using the system.',13,10
             DB '      Goodbye!',13,10,'$'


;================================================================
;                      CODE SEGMENT
;================================================================
.CODE

;================================================================
; MAIN — Program entry point and main menu loop
;================================================================
MAIN PROC
    ; ---- Initialise segment registers ----
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX                  ; ES = DS for REP string ops
    CLD                         ; Direction = forward

;--------------------------------------------------------------
; Main menu loop
;--------------------------------------------------------------
main_loop:
    ; Handle lockout if flagged
    CMP locked_flag, 1
    JNE ml_no_lock
    CALL do_lockout
    MOV locked_flag, 0
    MOV attempt_cnt, 0
ml_no_lock:

    ; Draw main screen
    CALL clear_screen
    LEA DX, msg_title
    MOV AH, 09H
    INT 21H
    LEA DX, msg_menu
    MOV AH, 09H
    INT 21H

    ; Read choice (no echo — we echo manually)
    MOV AH, 08H
    INT 21H

    CMP AL, '1'
    JE ml_login
    CMP AL, '2'
    JE ml_recover
    CMP AL, '3'
    JE ml_register
    CMP AL, '4'
    JE ml_exit

    ; Invalid choice
    LEA DX, msg_inval
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP main_loop

;--------------------------------------------------------------
; Login flow
;--------------------------------------------------------------
ml_login:
    MOV DL, '1'
    MOV AH, 02H
    INT 21H
    CALL newline

    ; Read username
    LEA DX, msg_user
    MOV AH, 09H
    INT 21H

    LEA DI, inp_buf
    MOV CX, BUF_SIZE
    CALL clear_buffer
    LEA DI, inp_buf
    MOV CX, NAME_SIZE
    CALL read_string
    CALL newline

    ; Read password (masked)
    LEA DX, msg_pass
    MOV AH, 09H
    INT 21H

    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    ; Authenticate
    CALL authenticate           ; AX = 0 success, 1 fail
    CMP AX, 0
    JE ml_ok

    ; ---- Login failed ----
    LEA DX, msg_denied
    MOV AH, 09H
    INT 21H

    INC attempt_cnt
    MOV AL, attempt_cnt
    CMP AL, MAX_ATTEMPTS
    JAE ml_lockout

    ; Show remaining attempts
    LEA DX, msg_remain
    MOV AH, 09H
    INT 21H
    MOV AL, MAX_ATTEMPTS
    SUB AL, attempt_cnt
    CALL print_number
    CALL newline

    CALL wait_key
    JMP main_loop

ml_lockout:
    MOV locked_flag, 1
    JMP main_loop

    ; ---- Login succeeded ----
ml_ok:
    LEA DX, msg_granted
    MOV AH, 09H
    INT 21H
    MOV attempt_cnt, 0
    CALL wait_key
    CALL show_dashboard
    JMP main_loop

;--------------------------------------------------------------
; Password recovery (from main menu)
;--------------------------------------------------------------
ml_recover:
    MOV DL, '2'
    MOV AH, 02H
    INT 21H
    CALL newline
    CALL recover_pw
    JMP main_loop

;--------------------------------------------------------------
; Register user
;--------------------------------------------------------------
ml_register:
    MOV DL, '3'
    MOV AH, 02H
    INT 21H
    CALL newline
    CALL register_user
    JMP main_loop

;--------------------------------------------------------------
; Exit
;--------------------------------------------------------------
ml_exit:
    MOV DL, '4'
    MOV AH, 02H
    INT 21H
    CALL newline
    LEA DX, msg_bye
    MOV AH, 09H
    INT 21H
    MOV AH, 4CH
    INT 21H
MAIN ENDP


;================================================================
;              INPUT / OUTPUT PROCEDURES
;================================================================

;--------------------------------------------------------------
; clear_screen — Clear console and home cursor via BIOS INT 10H
;--------------------------------------------------------------
clear_screen PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AH, 06H                ; Scroll window up
    MOV AL, 0                  ; Clear entire window
    MOV BH, 07H                ; Attribute: white on black
    XOR CX, CX                 ; Upper-left  (0,0)
    MOV DH, 24
    MOV DL, 79                 ; Lower-right (24,79)
    INT 10H
    MOV AH, 02H                ; Set cursor position
    MOV BH, 0                  ; Page 0
    XOR DX, DX                 ; Row 0, Col 0
    INT 10H
    POP DX
    POP CX
    POP BX
    POP AX
    RET
clear_screen ENDP

;--------------------------------------------------------------
; newline — Print CR+LF
;--------------------------------------------------------------
newline PROC
    PUSH AX
    PUSH DX
    MOV AH, 02H
    MOV DL, 0DH
    INT 21H
    MOV DL, 0AH
    INT 21H
    POP DX
    POP AX
    RET
newline ENDP

;--------------------------------------------------------------
; print_nstr — Print null-terminated string at DS:SI
;--------------------------------------------------------------
print_nstr PROC
    PUSH AX
    PUSH DX
    PUSH SI
pns_lp:
    LODSB                       ; AL = [SI], SI++
    CMP AL, 0
    JE pns_done
    MOV AH, 02H
    MOV DL, AL
    INT 21H
    JMP pns_lp
pns_done:
    POP SI
    POP DX
    POP AX
    RET
print_nstr ENDP

;--------------------------------------------------------------
; print_number — Print byte value in AL as decimal (0-255)
;   Uses divide-and-push algorithm.
;--------------------------------------------------------------
print_number PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AH, 0                  ; AX = value
    MOV BX, 10
    XOR CX, CX                 ; Digit counter
pn_div:
    XOR DX, DX
    DIV BX                      ; AX = quotient, DX = remainder
    PUSH DX                     ; Push digit
    INC CX
    CMP AX, 0
    JNE pn_div
pn_pr:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LOOP pn_pr
    POP DX
    POP CX
    POP BX
    POP AX
    RET
print_number ENDP

;--------------------------------------------------------------
; read_string — Read visible string from keyboard into buffer
;   DI = destination buffer pointer
;   CX = max chars (including null terminator space)
;   Returns: AL = number of characters read
;   Handles: Backspace, extended keys, buffer overflow
;--------------------------------------------------------------
read_string PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    XOR BX, BX                 ; BX = char count
    DEC CX                     ; Reserve 1 byte for null
rs_lp:
    MOV AH, 08H                ; Read char without echo
    INT 21H
    CMP AL, 0DH                ; Enter?
    JE rs_done
    CMP AL, 08H                ; Backspace?
    JE rs_bs
    CMP AL, 0                  ; Extended key prefix?
    JE rs_ext
    CMP AL, 0E0H
    JE rs_ext
    CMP BX, CX                 ; Buffer full?
    JAE rs_lp
    MOV [DI+BX], AL            ; Store char
    INC BX
    MOV AH, 02H                ; Echo char
    MOV DL, AL
    INT 21H
    JMP rs_lp
rs_bs:
    CMP BX, 0
    JE rs_lp
    DEC BX
    MOV AH, 02H
    MOV DL, 08H                ; Cursor back
    INT 21H
    MOV DL, ' '                ; Overwrite with space
    INT 21H
    MOV DL, 08H                ; Cursor back again
    INT 21H
    JMP rs_lp
rs_ext:
    MOV AH, 08H                ; Consume scan code
    INT 21H
    JMP rs_lp
rs_done:
    MOV BYTE PTR [DI+BX], 0    ; Null terminate
    MOV AL, BL                  ; Return count
    POP DI
    POP DX
    POP CX
    POP BX
    RET
read_string ENDP

;--------------------------------------------------------------
; read_masked — Read password with '*' masking
;   DI = destination buffer, CX = max chars (incl. null)
;   Returns: AL = number of characters read
;--------------------------------------------------------------
read_masked PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    XOR BX, BX
    DEC CX
rm_lp:
    MOV AH, 08H
    INT 21H
    CMP AL, 0DH
    JE rm_done
    CMP AL, 08H
    JE rm_bs
    CMP AL, 0
    JE rm_ext
    CMP AL, 0E0H
    JE rm_ext
    CMP BX, CX
    JAE rm_lp
    MOV [DI+BX], AL            ; Store real char
    INC BX
    MOV AH, 02H
    MOV DL, '*'                 ; Echo asterisk
    INT 21H
    JMP rm_lp
rm_bs:
    CMP BX, 0
    JE rm_lp
    DEC BX
    MOV AH, 02H
    MOV DL, 08H
    INT 21H
    MOV DL, ' '
    INT 21H
    MOV DL, 08H
    INT 21H
    JMP rm_lp
rm_ext:
    MOV AH, 08H
    INT 21H
    JMP rm_lp
rm_done:
    MOV BYTE PTR [DI+BX], 0
    MOV AL, BL
    POP DI
    POP DX
    POP CX
    POP BX
    RET
read_masked ENDP

;--------------------------------------------------------------
; wait_key — Display "Press any key" and wait
;--------------------------------------------------------------
wait_key PROC
    PUSH AX
    PUSH DX
    LEA DX, msg_anykey
    MOV AH, 09H
    INT 21H
    MOV AH, 08H
    INT 21H
    POP DX
    POP AX
    RET
wait_key ENDP


;================================================================
;              STRING UTILITY PROCEDURES
;================================================================

;--------------------------------------------------------------
; str_cmp — Case-sensitive compare of two null-terminated strings
;   SI = string A, DI = string B
;   Returns: AX = 0 if equal, 1 if not
;   Preserves: SI, DI
;--------------------------------------------------------------
str_cmp PROC
    PUSH SI
    PUSH DI
sc_lp:
    MOV AL, [SI]
    CMP AL, [DI]
    JNE sc_neq
    CMP AL, 0
    JE sc_eq
    INC SI
    INC DI
    JMP sc_lp
sc_neq:
    POP DI
    POP SI
    MOV AX, 1
    RET
sc_eq:
    POP DI
    POP SI
    XOR AX, AX
    RET
str_cmp ENDP

;--------------------------------------------------------------
; str_cmpi — Case-INSENSITIVE compare (for usernames)
;   SI = string A, DI = string B
;   Returns: AX = 0 if equal, 1 if not
;   Preserves: SI, DI, CX
;--------------------------------------------------------------
str_cmpi PROC
    PUSH SI
    PUSH DI
    PUSH CX
sci_lp:
    MOV AL, [SI]
    CALL to_lower
    MOV CL, AL                 ; CL = lowercase char from A
    MOV AL, [DI]
    CALL to_lower               ; AL = lowercase char from B
    CMP CL, AL
    JNE sci_neq
    CMP CL, 0
    JE sci_eq
    INC SI
    INC DI
    JMP sci_lp
sci_neq:
    POP CX
    POP DI
    POP SI
    MOV AX, 1
    RET
sci_eq:
    POP CX
    POP DI
    POP SI
    XOR AX, AX
    RET
str_cmpi ENDP

;--------------------------------------------------------------
; to_lower — Convert character in AL to lowercase
;   Modifies: AL only
;--------------------------------------------------------------
to_lower PROC
    CMP AL, 'A'
    JB tl_done
    CMP AL, 'Z'
    JA tl_done
    ADD AL, 20H
tl_done:
    RET
to_lower ENDP

;--------------------------------------------------------------
; str_copy — Copy null-terminated string from SI to DI
;   Preserves: SI, DI, AX
;--------------------------------------------------------------
str_copy PROC
    PUSH AX
    PUSH SI
    PUSH DI
scp_lp:
    MOV AL, [SI]
    MOV [DI], AL
    CMP AL, 0
    JE scp_done
    INC SI
    INC DI
    JMP scp_lp
scp_done:
    POP DI
    POP SI
    POP AX
    RET
str_copy ENDP

;--------------------------------------------------------------
; str_len — Get length of null-terminated string at SI
;   Returns: CX = length (excluding null)
;   Preserves: SI, AX
;--------------------------------------------------------------
str_len PROC
    PUSH SI
    PUSH AX
    XOR CX, CX
sl_lp:
    LODSB                       ; AL = [SI], SI++
    CMP AL, 0
    JE sl_done
    INC CX
    JMP sl_lp
sl_done:
    POP AX
    POP SI
    RET
str_len ENDP

;--------------------------------------------------------------
; clear_buffer — Zero-fill CX bytes at ES:DI
;   Preserves: AX, CX, DI
;--------------------------------------------------------------
clear_buffer PROC
    PUSH AX
    PUSH CX
    PUSH DI
    XOR AL, AL
    REP STOSB                   ; Store AL to [ES:DI], CX times
    POP DI
    POP CX
    POP AX
    RET
clear_buffer ENDP


;================================================================
;              AUTHENTICATION PROCEDURES
;================================================================

;--------------------------------------------------------------
; find_user — Search usernames array for a match
;   SI = pointer to search string (null-terminated)
;   Returns: AX = user index (0-based) or FFFFH if not found
;   Preserves: SI, BX, CX, DX, DI
;--------------------------------------------------------------
find_user PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    XOR BX, BX                 ; BX = index
    MOV CL, num_users
    MOV CH, 0
fu_lp:
    CMP BX, CX
    JAE fu_nf
    ; Calculate offset = BX * NAME_SIZE
    MOV AX, BX
    MOV DL, NAME_SIZE
    MUL DL                      ; AX = BX * 16
    LEA DI, usernames
    ADD DI, AX
    ; Case-insensitive compare (SI preserved by str_cmpi)
    CALL str_cmpi               ; AX = 0 match, 1 no match
    CMP AX, 0
    JE fu_found
    INC BX
    JMP fu_lp
fu_found:
    MOV AX, BX
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
fu_nf:
    MOV AX, 0FFFFH
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
find_user ENDP

;--------------------------------------------------------------
; authenticate — Verify credentials in inp_buf / pass_buf
;   Returns: AX = 0 (success) or 1 (failure)
;   Side effects: sets current_user, updates statistics
;--------------------------------------------------------------
authenticate PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; Find username
    LEA SI, inp_buf
    CALL find_user              ; AX = index or FFFFH
    CMP AX, 0FFFFH
    JE auth_fail

    MOV BX, AX                 ; BX = user index

    ; Compare password (case-sensitive)
    MOV AX, BX
    MOV DL, PASS_SIZE
    MUL DL                      ; AX = index * 16
    LEA DI, passwords
    ADD DI, AX
    LEA SI, pass_buf
    CALL str_cmp                ; AX = 0 match
    CMP AX, 0
    JNE auth_fail_user

    ; ---- Success ----
    MOV current_user, BL

    ; Increment success counter
    XOR AX, AX
    MOV AL, BL
    LEA SI, login_success
    ADD SI, AX
    INC BYTE PTR [SI]

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    XOR AX, AX                 ; Return 0
    RET

auth_fail_user:
    ; User exists but wrong password — count the failure
    XOR AX, AX
    MOV AL, BL
    LEA SI, login_fail
    ADD SI, AX
    INC BYTE PTR [SI]

auth_fail:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    MOV AX, 1                  ; Return 1
    RET
authenticate ENDP


;================================================================
;              DASHBOARD PROCEDURES
;================================================================

;--------------------------------------------------------------
; show_dashboard — Post-login menu loop
;--------------------------------------------------------------
show_dashboard PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

dash_lp:
    CALL clear_screen

    ; Header
    LEA DX, msg_dash
    MOV AH, 09H
    INT 21H

    ; Welcome message with username
    LEA DX, msg_welc
    MOV AH, 09H
    INT 21H

    MOV AL, current_user
    MOV AH, 0
    MOV BL, NAME_SIZE
    MUL BL
    LEA SI, usernames
    ADD SI, AX
    CALL print_nstr

    LEA DX, msg_excl
    MOV AH, 09H
    INT 21H

    LEA DX, msg_sep
    MOV AH, 09H
    INT 21H

    ; Menu
    LEA DX, msg_dmenu
    MOV AH, 09H
    INT 21H

    MOV AH, 08H
    INT 21H

    CMP AL, '1'
    JE d_prof
    CMP AL, '2'
    JE d_chpw
    CMP AL, '3'
    JE d_stat
    CMP AL, '4'
    JE d_logout

    LEA DX, msg_inval
    MOV AH, 09H
    INT 21H
    CALL wait_key
    JMP dash_lp

d_prof:
    MOV DL, '1'
    MOV AH, 02H
    INT 21H
    CALL newline
    CALL view_profile
    JMP dash_lp

d_chpw:
    MOV DL, '2'
    MOV AH, 02H
    INT 21H
    CALL newline
    CALL change_pw
    JMP dash_lp

d_stat:
    MOV DL, '3'
    MOV AH, 02H
    INT 21H
    CALL newline
    CALL view_stats
    JMP dash_lp

d_logout:
    MOV DL, '4'
    MOV AH, 02H
    INT 21H
    CALL newline
    MOV current_user, 0FFH
    LEA DX, msg_logoff
    MOV AH, 09H
    INT 21H
    CALL wait_key

    POP SI
    POP DX
    POP BX
    POP AX
    RET
show_dashboard ENDP

;--------------------------------------------------------------
; view_profile — Display current user's profile information
;--------------------------------------------------------------
view_profile PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    LEA DX, msg_phdr
    MOV AH, 09H
    INT 21H

    ; Username
    LEA DX, msg_ulbl
    MOV AH, 09H
    INT 21H
    MOV AL, current_user
    MOV AH, 0
    MOV BL, NAME_SIZE
    MUL BL
    LEA SI, usernames
    ADD SI, AX
    CALL print_nstr
    CALL newline

    ; Password (masked — show asterisks)
    LEA DX, msg_plbl
    MOV AH, 09H
    INT 21H
    MOV AL, current_user
    MOV AH, 0
    MOV BL, PASS_SIZE
    MUL BL
    LEA SI, passwords
    ADD SI, AX
    CALL str_len                ; CX = password length
vp_mask:
    CMP CX, 0
    JE vp_mend
    MOV AH, 02H
    MOV DL, '*'
    INT 21H
    DEC CX
    JMP vp_mask
vp_mend:
    CALL newline

    ; Security question
    LEA DX, msg_qlbl
    MOV AH, 09H
    INT 21H
    MOV AL, current_user
    MOV AH, 0
    MOV BL, QUES_SIZE
    MUL BL
    LEA SI, sec_ques
    ADD SI, AX
    CALL print_nstr
    CALL newline

    LEA DX, msg_sep
    MOV AH, 09H
    INT 21H
    CALL wait_key

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
view_profile ENDP

;--------------------------------------------------------------
; view_stats — Display login statistics for current user
;--------------------------------------------------------------
view_stats PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    LEA DX, msg_shdr
    MOV AH, 09H
    INT 21H

    ; Successful logins
    LEA DX, msg_slbl
    MOV AH, 09H
    INT 21H
    MOV AL, current_user
    MOV AH, 0
    LEA SI, login_success
    ADD SI, AX
    MOV AL, [SI]
    CALL print_number
    CALL newline

    ; Failed logins
    LEA DX, msg_flbl
    MOV AH, 09H
    INT 21H
    MOV AL, current_user
    MOV AH, 0
    LEA SI, login_fail
    ADD SI, AX
    MOV AL, [SI]
    CALL print_number
    CALL newline

    LEA DX, msg_sep
    MOV AH, 09H
    INT 21H
    CALL wait_key

    POP SI
    POP DX
    POP BX
    POP AX
    RET
view_stats ENDP


;================================================================
;           PASSWORD MANAGEMENT PROCEDURES
;================================================================

;--------------------------------------------------------------
; change_pw — Change password for current user
;   1. Verify current password
;   2. Read new password + strength check
;   3. Confirm new password
;   4. Update in memory
;--------------------------------------------------------------
change_pw PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; ---- Step 1: Verify current password ----
    LEA DX, msg_oldpw
    MOV AH, 09H
    INT 21H

    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    ; Compare with stored password
    MOV AL, current_user
    MOV AH, 0
    MOV BL, PASS_SIZE
    MUL BL
    LEA DI, passwords
    ADD DI, AX
    LEA SI, pass_buf
    CALL str_cmp
    CMP AX, 0
    JNE cp_badold

    ; ---- Step 2: Read new password ----
    LEA DX, msg_newpw
    MOV AH, 09H
    INT 21H

    LEA DI, new_pw_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, new_pw_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    ; Strength check
    LEA SI, new_pw_buf
    CALL chk_strength           ; AL = 0 Weak, 1 Med, 2 Strong
    PUSH AX                     ; Save strength

    LEA DX, msg_stren
    MOV AH, 09H
    INT 21H

    POP AX
    PUSH AX
    CMP AL, 0
    JE cp_sw
    CMP AL, 1
    JE cp_sm
    LEA DX, msg_strng
    JMP cp_sshow
cp_sw:
    LEA DX, msg_weak
    JMP cp_sshow
cp_sm:
    LEA DX, msg_med
cp_sshow:
    MOV AH, 09H
    INT 21H

    POP AX
    CMP AL, 0
    JNE cp_nowarn
    LEA DX, msg_pwarn
    MOV AH, 09H
    INT 21H
cp_nowarn:

    ; ---- Step 3: Confirm new password ----
    LEA DX, msg_cfmpw
    MOV AH, 09H
    INT 21H

    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    LEA SI, new_pw_buf
    LEA DI, pass_buf
    CALL str_cmp
    CMP AX, 0
    JNE cp_mismatch

    ; ---- Step 4: Update password in memory ----
    MOV AL, current_user
    MOV AH, 0
    MOV BL, PASS_SIZE
    MUL BL
    LEA DI, passwords
    ADD DI, AX
    MOV CX, PASS_SIZE
    CALL clear_buffer           ; Zero the slot (DI preserved)
    LEA SI, new_pw_buf
    CALL str_copy               ; Copy new password

    LEA DX, msg_pwok
    MOV AH, 09H
    INT 21H
    JMP cp_end

cp_badold:
    LEA DX, msg_pwbad
    MOV AH, 09H
    INT 21H
    JMP cp_end

cp_mismatch:
    LEA DX, msg_pwmis
    MOV AH, 09H
    INT 21H

cp_end:
    CALL wait_key
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
change_pw ENDP

;--------------------------------------------------------------
; chk_strength — Evaluate password strength
;   SI = pointer to null-terminated password
;   Returns: AL = 0 (Weak), 1 (Medium), 2 (Strong)
;
;   Criteria (4 possible points):
;     +1  Length >= 8
;     +1  Contains uppercase letter (A-Z)
;     +1  Contains digit (0-9)
;     +1  Contains special character
;   Score 0-1 = Weak, 2 = Medium, 3-4 = Strong
;--------------------------------------------------------------
chk_strength PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    XOR BX, BX                 ; BL = score
    XOR DX, DX                 ; DH = has_upper, DL = has_digit
    MOV CH, 0                  ; CH = length counter
    XOR CL, CL                 ; CL = has_special

cs_lp:
    MOV AL, [SI]
    CMP AL, 0
    JE cs_eval
    INC CH                      ; Length++
    ; Check uppercase A-Z
    CMP AL, 'A'
    JB cs_dig
    CMP AL, 'Z'
    JA cs_dig
    MOV DH, 1
    JMP cs_next
cs_dig:
    ; Check digit 0-9
    CMP AL, '0'
    JB cs_spec
    CMP AL, '9'
    JA cs_spec
    MOV DL, 1
    JMP cs_next
cs_spec:
    ; Check if lowercase (not special)
    CMP AL, 'a'
    JB cs_isspec
    CMP AL, 'z'
    JA cs_isspec
    JMP cs_next                 ; Lowercase — not special
cs_isspec:
    MOV CL, 1
cs_next:
    INC SI
    JMP cs_lp

cs_eval:
    ; Tally score
    CMP CH, 8
    JB cs_nolen
    INC BL
cs_nolen:
    CMP DH, 0
    JE cs_noup
    INC BL
cs_noup:
    CMP DL, 0
    JE cs_nodig
    INC BL
cs_nodig:
    CMP CL, 0
    JE cs_nospec
    INC BL
cs_nospec:
    ; Classify: 0-1=Weak, 2=Medium, 3-4=Strong
    MOV AL, 0                  ; Default: Weak
    CMP BL, 2
    JB cs_done
    MOV AL, 1                  ; Medium
    CMP BL, 3
    JB cs_done
    MOV AL, 2                  ; Strong
cs_done:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
chk_strength ENDP


;================================================================
;           PASSWORD RECOVERY PROCEDURE
;================================================================

;--------------------------------------------------------------
; recover_pw — Recover password via security question
;   1. Prompt for username
;   2. Display security question
;   3. Verify answer
;   4. Allow new password entry with confirmation
;--------------------------------------------------------------
recover_pw PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; ---- Read username ----
    LEA DX, msg_ruser
    MOV AH, 09H
    INT 21H

    LEA DI, inp_buf
    MOV CX, BUF_SIZE
    CALL clear_buffer
    LEA DI, inp_buf
    MOV CX, NAME_SIZE
    CALL read_string
    CALL newline

    ; ---- Find user ----
    LEA SI, inp_buf
    CALL find_user
    CMP AX, 0FFFFH
    JE rp_nouser

    MOV BX, AX                 ; BX = user index

    ; ---- Show security question ----
    LEA DX, msg_rques
    MOV AH, 09H
    INT 21H

    MOV AX, BX
    MOV DL, QUES_SIZE
    MUL DL
    LEA SI, sec_ques
    ADD SI, AX
    CALL print_nstr
    CALL newline

    ; ---- Read answer ----
    LEA DX, msg_rans
    MOV AH, 09H
    INT 21H

    LEA DI, inp_buf
    MOV CX, BUF_SIZE
    CALL clear_buffer
    LEA DI, inp_buf
    MOV CX, ANS_SIZE
    CALL read_string
    CALL newline

    ; ---- Verify answer (case-insensitive) ----
    MOV AX, BX
    MOV DL, ANS_SIZE
    MUL DL
    LEA DI, sec_ans
    ADD DI, AX
    LEA SI, inp_buf
    CALL str_cmpi
    CMP AX, 0
    JNE rp_wrong

    ; ---- Identity verified — read new password ----
    LEA DX, msg_rok
    MOV AH, 09H
    INT 21H

    LEA DX, msg_newpw
    MOV AH, 09H
    INT 21H

    LEA DI, new_pw_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, new_pw_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    ; Strength check
    LEA SI, new_pw_buf
    CALL chk_strength
    PUSH AX

    LEA DX, msg_stren
    MOV AH, 09H
    INT 21H

    POP AX
    CMP AL, 0
    JE rp_sw
    CMP AL, 1
    JE rp_sm
    LEA DX, msg_strng
    JMP rp_sshow
rp_sw:
    LEA DX, msg_weak
    JMP rp_sshow
rp_sm:
    LEA DX, msg_med
rp_sshow:
    MOV AH, 09H
    INT 21H

    ; ---- Confirm new password ----
    LEA DX, msg_cfmpw
    MOV AH, 09H
    INT 21H

    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    LEA SI, new_pw_buf
    LEA DI, pass_buf
    CALL str_cmp
    CMP AX, 0
    JNE rp_mismatch

    ; ---- Update password ----
    MOV AX, BX
    MOV DL, PASS_SIZE
    MUL DL
    LEA DI, passwords
    ADD DI, AX
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA SI, new_pw_buf
    CALL str_copy

    LEA DX, msg_pwok
    MOV AH, 09H
    INT 21H
    JMP rp_end

rp_nouser:
    LEA DX, msg_nouser
    MOV AH, 09H
    INT 21H
    JMP rp_end

rp_wrong:
    LEA DX, msg_rfail
    MOV AH, 09H
    INT 21H
    JMP rp_end

rp_mismatch:
    LEA DX, msg_pwmis
    MOV AH, 09H
    INT 21H

rp_end:
    CALL wait_key
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
recover_pw ENDP

;--------------------------------------------------------------
; register_user — Create a new user account dynamically
;--------------------------------------------------------------
register_user PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; Check capacity
    MOV AL, num_users
    CMP AL, MAX_USERS
    JB ru_ok
    LEA DX, msg_regfull
    MOV AH, 09H
    INT 21H
    JMP ru_end
ru_ok:
    ; Prompt username
    LEA DX, msg_regusr
    MOV AH, 09H
    INT 21H
    LEA DI, inp_buf
    MOV CX, BUF_SIZE
    CALL clear_buffer
    LEA DI, inp_buf
    MOV CX, NAME_SIZE
    CALL read_string
    CALL newline

    ; Check for duplicate username
    LEA SI, inp_buf
    CALL find_user
    CMP AX, 0FFFFH
    JE ru_nodup
    LEA DX, msg_regdup
    MOV AH, 09H
    INT 21H
    JMP ru_end
ru_nodup:

    ; Prompt password
    LEA DX, msg_regpw
    MOV AH, 09H
    INT 21H
    LEA DI, new_pw_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, new_pw_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    ; Check strength
    LEA SI, new_pw_buf
    CALL chk_strength
    PUSH AX
    LEA DX, msg_stren
    MOV AH, 09H
    INT 21H
    POP AX
    CMP AL, 0
    JE ru_sw
    CMP AL, 1
    JE ru_sm
    LEA DX, msg_strng
    JMP ru_sshow
ru_sw:
    LEA DX, msg_weak
    JMP ru_sshow
ru_sm:
    LEA DX, msg_med
ru_sshow:
    MOV AH, 09H
    INT 21H

    ; Confirm password
    LEA DX, msg_cfmpw
    MOV AH, 09H
    INT 21H
    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL clear_buffer
    LEA DI, pass_buf
    MOV CX, PASS_SIZE
    CALL read_masked
    CALL newline

    LEA SI, new_pw_buf
    LEA DI, pass_buf
    CALL str_cmp
    CMP AX, 0
    JE ru_pwmatch
    LEA DX, msg_pwmis
    MOV AH, 09H
    INT 21H
    JMP ru_end
ru_pwmatch:

    ; ---- Copy username and password to memory NOW so we can reuse buffers ----
    MOV AL, num_users
    MOV AH, 0
    MOV BX, AX

    ; Copy username from inp_buf
    MOV AX, BX
    MOV DL, NAME_SIZE
    MUL DL
    LEA DI, usernames
    ADD DI, AX
    LEA SI, inp_buf
    CALL str_copy

    ; Copy password from new_pw_buf
    MOV AX, BX
    MOV DL, PASS_SIZE
    MUL DL
    LEA DI, passwords
    ADD DI, AX
    LEA SI, new_pw_buf
    CALL str_copy

    ; Prompt security question
    LEA DX, msg_regq
    MOV AH, 09H
    INT 21H
    LEA DI, inp_buf     ; Reuse inp_buf
    MOV CX, BUF_SIZE
    CALL clear_buffer
    LEA DI, inp_buf
    MOV CX, QUES_SIZE
    CALL read_string
    CALL newline

    ; Copy question to memory
    MOV AX, BX
    MOV DL, QUES_SIZE
    MUL DL
    LEA DI, sec_ques
    ADD DI, AX
    LEA SI, inp_buf
    CALL str_copy

    ; Prompt security answer
    LEA DX, msg_rega
    MOV AH, 09H
    INT 21H
    LEA DI, inp_buf     ; Reuse inp_buf again
    MOV CX, BUF_SIZE
    CALL clear_buffer
    LEA DI, inp_buf
    MOV CX, ANS_SIZE
    CALL read_string
    CALL newline

    ; Copy answer to memory
    MOV AX, BX
    MOV DL, ANS_SIZE
    MUL DL
    LEA DI, sec_ans
    ADD DI, AX
    LEA SI, inp_buf
    CALL str_copy

    ; Initialize stats to 0
    MOV AL, 0
    LEA DI, login_success
    ADD DI, BX
    MOV [DI], AL
    LEA DI, login_fail
    ADD DI, BX
    MOV [DI], AL

    ; Increment num_users
    INC num_users

    LEA DX, msg_regok
    MOV AH, 09H
    INT 21H

ru_end:
    CALL wait_key
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
register_user ENDP


;================================================================
;           LOCKOUT / SECURITY PROCEDURES
;================================================================

;--------------------------------------------------------------
; do_lockout — Display warning and simulate timed cooldown
;--------------------------------------------------------------
do_lockout PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CALL clear_screen

    LEA DX, msg_lock
    MOV AH, 09H
    INT 21H

    ; Countdown from 5 to 1
    MOV BL, 5
lo_cd:
    CMP BL, 0
    JE lo_done

    LEA DX, msg_cool
    MOV AH, 09H
    INT 21H

    MOV AL, BL
    CALL print_number

    LEA DX, msg_secs
    MOV AH, 09H
    INT 21H

    CALL delay                  ; Simulated 1-second pause
    DEC BL
    JMP lo_cd

lo_done:
    LEA DX, msg_unlock
    MOV AH, 09H
    INT 21H
    CALL wait_key

    POP DX
    POP CX
    POP BX
    POP AX
    RET
do_lockout ENDP

;--------------------------------------------------------------
; delay — Busy-wait loop simulating ~1 second
;   The exact duration depends on CPU / emulator speed.
;--------------------------------------------------------------
delay PROC
    PUSH CX
    PUSH DX
    MOV CX, 0010H              ; Outer loop count
dl_out:
    MOV DX, 0FFFFH             ; Inner loop count
dl_in:
    NOP
    DEC DX
    JNZ dl_in
    LOOP dl_out
    POP DX
    POP CX
    RET
delay ENDP


;================================================================
END MAIN
