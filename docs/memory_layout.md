# Memory Layout

This document describes the layout of the `DATA` segment in the Secure Login System. The application uses fixed-size parallel arrays to store relational data for users.

## Data Segment Map

| Variable / Array | Offset (Dec) | Size (Bytes) | Purpose |
|------------------|--------------|--------------|---------|
| `MAX_USERS` | - | Const (5) | Maximum number of users |
| `NAME_SIZE` | - | Const (16) | Size of each username slot |
| `PASS_SIZE` | - | Const (16) | Size of each password slot |
| `QUES_SIZE` | - | Const (48) | Size of each security question slot |
| `ANS_SIZE` | - | Const (16) | Size of each security answer slot |
| `MAX_ATTEMPTS` | - | Const (3) | Allowed login attempts |
| `BUF_SIZE` | - | Const (32) | Scratch buffer size |
| `num_users` | 0 | 1 | Current number of populated users |
| `usernames` | 1 | 80 (5x16) | Array of usernames (null-terminated, padded) |
| `passwords` | 81 | 80 (5x16) | Array of passwords (null-terminated, padded) |
| `sec_ques` | 161 | 240 (5x48)| Array of security questions |
| `sec_ans` | 401 | 80 (5x16) | Array of security answers |
| `login_success` | 481 | 5 (5x1) | Successful login counters per user |
| `login_fail` | 486 | 5 (5x1) | Failed login counters per user |
| `attempt_cnt` | 491 | 1 | Current session failed attempts |
| `current_user` | 492 | 1 | Index of currently logged in user (FFh = none) |
| `locked_flag` | 493 | 1 | Lockout active indicator |
| `inp_buf` | 494 | 32 | General string input buffer |
| `pass_buf` | 526 | 16 | Password input buffer |
| `new_pw_buf` | 542 | 16 | Scratch buffer for new passwords |
| *(String Constants)* | 558 | ... | Prompts, menus, error messages ($-terminated) |

## Parallel Array Structure

The user database relies on parallel arrays. The data for user *i* is located at index *i* in every array. Because every slot is a fixed size, we calculate memory offsets using basic multiplication rather than pointers or variable-length scanning.

### Offset Calculation Example

To access the password for user index 2:
`Base Address of passwords + (Index × PASS_SIZE)`

In Assembly:
```asm
MOV AL, 2           ; AL = User Index
MOV AH, 0           ; Clear AH
MOV BL, 16          ; BL = PASS_SIZE
MUL BL              ; AX = AL * BL = 2 * 16 = 32

LEA DI, passwords   ; Load base address of passwords array
ADD DI, AX          ; DI now points to passwords[2]
```

### Visual Memory Layout

```text
Index:        0               1               2               3               4
        +---------------+---------------+---------------+---------------+---------------+
usernames: | 'admin\0...'  | 'student\0...'| 'guest\0...'  | \0...         | \0...         | (16 bytes each)
        +---------------+---------------+---------------+---------------+---------------+
passwords: | 'Admin@123\0' | 'Pass@456\0...'| 'Guest@789\0.'| \0...         | \0...         | (16 bytes each)
        +---------------+---------------+---------------+---------------+---------------+
sec_ques:  | 'Fav color?'  | 'Pet name?'   | 'Birth city?' | \0...         | \0...         | (48 bytes each)
        +---------------+---------------+---------------+---------------+---------------+
sec_ans:   | 'blue\0...'   | 'buddy\0...'  | 'lahore\0...' | \0...         | \0...         | (16 bytes each)
        +---------------+---------------+---------------+---------------+---------------+
```

## Buffer & String Handling

The `DS` and `ES` registers are both initialized to point to the `@DATA` segment:
```asm
MOV AX, @DATA
MOV DS, AX
MOV ES, AX
```
This configuration is necessary because string instructions like `REP STOSB` (used in `clear_buffer`) require `ES:DI` to point to the destination memory block, while instructions like `LODSB` use `DS:SI`. By setting both to `@DATA`, memory operations work seamlessly across the arrays and buffers.
