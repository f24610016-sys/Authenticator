# Project Report: Secure Login & Authentication System

## 1. Project Overview
The **Secure Login & Authentication System** is a comprehensive, menu-driven application written entirely in Intel 8086 Assembly Language. Designed as a Computer Organization and Assembly Language (COAL) semester project, it demonstrates the practical implementation of string manipulation, memory addressing, authentication logic, branching, looping, procedures, and basic security concepts.

### Key Features
1. **User Authentication:** Verifies username + password against stored records.
2. **Password Masking:** Displays `*` instead of actual characters during input.
3. **Dynamic User Registration:** Allows new users to be registered at runtime.
4. **Multiple User Support:** Supports up to 5 user accounts stored in parallel arrays.
5. **Login Attempt Limitation:** Maximum 3 attempts before account lockout.
6. **Account Lock & Cooldown:** Security warning + simulated timed lockout delay.
7. **Password Strength Validation:** Rates passwords as Weak / Medium / Strong.
8. **User Dashboard:** Profile view, password change, statistics, logout.
9. **Password Recovery:** Reset password after answering a security question.

---

## 2. System Architecture & Memory Layout
The application uses fixed-size parallel arrays in the `.DATA` segment to store relational data for users.

### Data Segment Map
| Variable / Array | Size (Bytes) | Purpose |
|------------------|--------------|---------|
| `MAX_USERS` | Const (5) | Maximum number of users |
| `NAME_SIZE` | Const (16) | Size of each username slot |
| `PASS_SIZE` | Const (16) | Size of each password slot |
| `QUES_SIZE` | Const (48) | Size of each security question slot |
| `ANS_SIZE` | Const (16) | Size of each security answer slot |
| `num_users` | 1 | Current number of populated users |
| `usernames` | 80 (5x16) | Array of usernames (null-terminated) |
| `passwords` | 80 (5x16) | Array of passwords (null-terminated) |
| `sec_ques` | 240 (5x48)| Array of security questions |
| `sec_ans` | 80 (5x16) | Array of security answers |
| `login_success` | 5 (5x1) | Successful login counters per user |
| `login_fail` | 5 (5x1) | Failed login counters per user |

### Memory Offset Calculation
Because every slot is a fixed size, memory offsets are calculated using basic multiplication. To access the password for user index `i`:
`Base Address of passwords + (Index × PASS_SIZE)`

---

## 3. Core Algorithms

### Registration Flow (`register_user`)
1. Check if `num_users < MAX_USERS`. If not, deny.
2. Accept a new username. Use `find_user` to ensure it is not a duplicate.
3. Accept a masked password, check its strength using `chk_strength`, and ask for confirmation.
4. Accept a security question and security answer.
5. Store all inputs into the respective parallel arrays at the index equal to `num_users`.
6. Initialize the user's success/fail counters to 0 and increment `num_users`.

### Authentication Flow (`authenticate`)
1. Read the username and masked password into buffers.
2. Call `find_user` to search the `usernames` array.
3. If not found, increment `attempt_cnt` and return FAILURE.
4. If found, multiply the matched index by `PASS_SIZE` to get the password offset.
5. Use `str_cmp` to compare the inputted password with the stored password.
6. If match, set `current_user`, increment `login_success` array counter, and return SUCCESS.
7. If no match, increment `login_fail` array counter, increment `attempt_cnt`, and return FAILURE.

### Password Strength Validation (`chk_strength`)
Scans a password and assigns up to 4 points:
- Length >= 8 characters (+1)
- Contains uppercase letter (+1)
- Contains digit (+1)
- Contains special character (+1)
Result: 0-1 points = **Weak**, 2 points = **Medium**, 3-4 points = **Strong**.

---

## 4. Module Description (Procedures)

The system relies on 25 modular procedures interacting via the `CALL` and `RET` instructions. Register state is preserved across calls using `PUSH` and `POP`.

### Core
- `MAIN`: Program entry point, main menu loop, and lockout state tracking.
- `register_user`: Dynamically creates a new user account.

### I/O Procedures
- `clear_screen`: Clears the console using BIOS `INT 10H`.
- `read_string`: Reads user input into a buffer with visible echo and backspace handling (`INT 21H AH=08H/02H`).
- `read_masked`: Reads user password, echoing `*` instead of actual characters.
- `print_number`: Prints an 8-bit integer as decimal digits using a divide-by-10 stack algorithm.

### String Utility Procedures
- `str_cmp`: Case-sensitive string comparison.
- `str_cmpi`: Case-insensitive string comparison (for usernames).
- `str_copy`: Copies a null-terminated string from `SI` to `DI`.
- `clear_buffer`: Fills a memory buffer with zeros using `REP STOSB`.

### Dashboard & Security Procedures
- `show_dashboard`: Displays the post-login menu.
- `view_profile` / `view_stats`: Displays user details and login success/fail metrics.
- `change_pw`: Verifies old password, reads new, checks strength, and updates memory.
- `recover_pw`: Handles password reset via security question verification.
- `do_lockout`: Implements a timed lockout with a busy-wait `delay` loop.

---

## 5. Testing Scenarios

| Test | Description | Input | Expected Output | Status |
|---|---|---|---|---|
| TC-01 | Register a new user | `3`, `user1`, `Pass@123`... | "Registration successful!" | PASS |
| TC-02 | Prevent duplicate user | `3`, `admin`, `Pass@123` | "Error: Username already exists!" | PASS |
| TC-03 | Successful Login | `1`, `admin`, `Admin@123` | "ACCESS GRANTED" | PASS |
| TC-04 | Failed Login (Wrong PW) | `1`, `admin`, `Wrong123` | "ACCESS DENIED" | PASS |
| TC-05 | Username Case Insensitive | `1`, `ADMIN`, `Admin@123` | "ACCESS GRANTED" | PASS |
| TC-06 | Three-Attempt Lockout | Enter wrong PW 3 times | "SECURITY WARNING" & Cooldown | PASS |
| TC-07 | View Profile | `1` (in Dashboard) | Displays username & masked PW | PASS |
| TC-08 | Change Password | `2` (in Dashboard) | Checks old PW, requires match | PASS |
| TC-09 | Password Recovery | `2` (in Main Menu) | Prompts for answer to Security Q | PASS |

---

## 6. Future Enhancements
While the project successfully demonstrates COAL concepts, it can be expanded:
1. **File-Based Storage:** Use DOS File I/O (`INT 21H` AH=3DH/3FH/40H) to persist user data arrays to `USERS.DAT` on disk.
2. **Password Encryption:** Implement an XOR cipher to encrypt passwords before storing them in memory to prevent cleartext exposure.
3. **Session Timeout:** Use the BIOS timer interrupt (`INT 1CH`) to automatically log users out after a period of inactivity.
4. **Graphical Interface:** Write directly to the video memory buffer (`B800:0000`) for custom colored window frames instead of simple console output.
