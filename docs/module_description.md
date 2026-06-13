# Module Description

This document describes every procedure (`PROC`) defined in the `LOGIN.ASM` source code.

## Procedure Summary

| Procedure | Category | Description |
|-----------|----------|-------------|
| `MAIN` | Core | Program entry point and main menu loop |
| `clear_screen` | I/O | Clears the console using BIOS INT 10H |
| `newline` | I/O | Prints a CR+LF sequence |
| `print_nstr` | I/O | Prints a null-terminated string |
| `print_number` | I/O | Prints an 8-bit integer as decimal digits |
| `read_string` | I/O | Reads user input into a buffer with visible echo |
| `read_masked` | I/O | Reads user password, echoing '*' instead of characters |
| `wait_key` | I/O | Pauses execution until a key is pressed |
| `str_cmp` | String Utility | Case-sensitive string comparison |
| `str_cmpi` | String Utility | Case-insensitive string comparison |
| `to_lower` | String Utility | Converts an ASCII character to lowercase |
| `str_copy` | String Utility | Copies a null-terminated string |
| `str_len` | String Utility | Calculates the length of a string |
| `clear_buffer`| String Utility | Fills a memory buffer with zeros |
| `find_user` | Authentication | Searches the username array for a match |
| `authenticate`| Authentication | Verifies username and password |
| `show_dashboard`| Dashboard | Displays the post-login menu |
| `view_profile` | Dashboard | Displays current user's profile details |
| `view_stats` | Dashboard | Displays login success/fail metrics |
| `change_pw` | Password Mgmt | Handles password update flow |
| `chk_strength` | Password Mgmt | Evaluates password complexity |
| `recover_pw` | Password Mgmt | Handles password reset via security question |
| `do_lockout` | Security | Implements timed lockout after failed attempts |
| `delay` | Security | Busy-wait loop for simulated time delays |

---

## Detailed Descriptions

### Core

#### `MAIN`
- **Purpose:** Entry point. Displays the main menu, handles user selection, manages lockout state tracking, and dispatches to sub-menus.
- **Interrupts:** `INT 21H` (AH=09H, AH=08H, AH=4CH)
- **Dependencies:** `clear_screen`, `authenticate`, `show_dashboard`, `recover_pw`

### I/O Procedures

#### `clear_screen`
- **Purpose:** Clears the console and homes the cursor to (0,0).
- **Registers Preserved:** AX, BX, CX, DX
- **Interrupts:** `INT 10H` (AH=06H scroll window, AH=02H set cursor pos)

#### `read_string`
- **Purpose:** Reads a string from the keyboard into a buffer. Handles backspace correction.
- **Inputs:** `DI` = destination buffer, `CX` = maximum characters.
- **Outputs:** `AL` = number of characters read.
- **Registers Preserved:** BX, CX, DX, DI
- **Interrupts:** `INT 21H` (AH=08H raw input, AH=02H char output)

#### `read_masked`
- **Purpose:** Reads a password into a buffer, echoing `*` for each character pressed.
- **Inputs:** `DI` = destination buffer, `CX` = maximum characters.
- **Outputs:** `AL` = number of characters read.
- **Registers Preserved:** BX, CX, DX, DI
- **Interrupts:** `INT 21H` (AH=08H raw input, AH=02H char output)

#### `print_number`
- **Purpose:** Prints a byte value (0-255) as a decimal string. Uses divide-by-10 and push/pop to reverse digits.
- **Inputs:** `AL` = value to print.
- **Registers Preserved:** AX, BX, CX, DX

### String Utility Procedures

#### `str_cmp`
- **Purpose:** Compares two null-terminated strings for exact (case-sensitive) equality.
- **Inputs:** `SI` = string 1, `DI` = string 2.
- **Outputs:** `AX` = 0 if equal, 1 if not equal.

#### `str_cmpi`
- **Purpose:** Compares two null-terminated strings (case-insensitive).
- **Inputs:** `SI` = string 1, `DI` = string 2.
- **Outputs:** `AX` = 0 if equal, 1 if not equal.
- **Dependencies:** `to_lower`

#### `clear_buffer`
- **Purpose:** Fills `CX` bytes starting at `ES:DI` with zeros using `REP STOSB`.
- **Inputs:** `DI` = destination buffer, `CX` = byte count.

### Authentication Procedures

#### `find_user`
- **Purpose:** Scans the `usernames` array for the string provided in `inp_buf`.
- **Inputs:** `SI` = pointer to search string.
- **Outputs:** `AX` = matching user index (0-based) or `FFFFH` if not found.
- **Dependencies:** `str_cmpi`

#### `authenticate`
- **Purpose:** Coordinates the login verification process and updates statistics.
- **Inputs:** `inp_buf` (username), `pass_buf` (password).
- **Outputs:** `AX` = 0 (success) or 1 (failure). Modifies `current_user` on success.
- **Dependencies:** `find_user`, `str_cmp`

### Password Management Procedures

#### `change_pw`
- **Purpose:** Flow for changing a password: verify old, read new, check strength, confirm, and update.
- **Dependencies:** `read_masked`, `str_cmp`, `chk_strength`, `str_copy`

#### `chk_strength`
- **Purpose:** Calculates password strength based on length (>=8), uppercase, digit, and special characters.
- **Inputs:** `SI` = pointer to password string.
- **Outputs:** `AL` = 0 (Weak), 1 (Medium), or 2 (Strong).

### Security Procedures

#### `do_lockout`
- **Purpose:** Displays a warning message and initiates a countdown timer before allowing login attempts again.
- **Dependencies:** `print_number`, `delay`

#### `delay`
- **Purpose:** A nested loop that consumes CPU cycles to simulate a delay of approximately 1 second.
