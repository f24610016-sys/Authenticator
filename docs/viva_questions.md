# Viva Questions and Answers

This document provides 35+ viva questions and answers covering all major technical areas of the 8086 Assembly Secure Login System project.

## 1. 8086 Architecture Basics
**Q1: What does `.MODEL SMALL` signify in the assembly program?**
A: `.MODEL SMALL` defines the memory model. It specifies that the code segment and data segment each fit within 64KB, meaning all calls and jumps are `NEAR`, and data is accessed via 16-bit offsets.

**Q2: Which registers are primarily used as memory pointers?**
A: The Index Registers (`SI` Source Index, `DI` Destination Index) and Base Register (`BX`). `SI` and `DI` are crucial for string operations like `CMPSB` and `LODSB`.

**Q3: What is the purpose of the `DS` and `ES` segment registers?**
A: `DS` (Data Segment) points to the segment containing the program's variables. `ES` (Extra Segment) is required by string instructions like `REP STOSB` to point to the destination memory area.

**Q4: Explain the difference between an 8-bit and 16-bit register.**
A: A 16-bit register like `AX` holds 2 bytes. It is divided into two 8-bit registers: `AH` (high byte) and `AL` (low byte). `INT 21H` functions often read parameters from 8-bit halves like `AH` or `DL`.

**Q5: What is the Direction Flag (`DF`) and how did you use it?**
A: The Direction Flag controls whether string operations increment or decrement pointer registers. We used `CLD` to clear it, meaning `SI` and `DI` automatically increment after each byte is processed.

## 2. DOS and BIOS Interrupts
**Q6: What is an interrupt in 8086?**
A: An interrupt is a signal that pauses current execution to let the CPU run an Interrupt Service Routine (ISR), like OS-level input/output operations.

**Q7: Explain the difference between `INT 21H` AH=01H, 07H, and 08H.**
A: All three read a character. `01H` echoes it to screen and checks for Ctrl-C. `07H` doesn't echo. `08H` doesn't echo but does check for Ctrl-C. We used `08H` for masked password input.

**Q8: How did you clear the screen?**
A: By using BIOS video interrupt `INT 10H` with `AH=06H` (scroll up window). Passing AL=0 clears the entire specified window region, and BH specifies the text color attribute.

**Q9: How do you print a string to the console?**
A: Load the string's offset into `DX`, set `AH=09H`, and call `INT 21H`. The string must end with a `$` character.

**Q10: Why did you write a custom `print_nstr` instead of using AH=09H for everything?**
A: AH=09H requires `$` termination. User data stored in our fixed-length arrays is null-terminated (`\0`). `print_nstr` loops `INT 21H` AH=02H until it hits the null byte.

## 3. String Operations
**Q11: Explain how the `str_cmp` procedure works.**
A: It loads pointers into `SI` and `DI`, compares bytes iteratively using `CMP AL, [DI]`, and loops until it hits a null byte or a mismatch.

**Q12: What does the `LODSB` instruction do?**
A: `LODSB` loads the byte at `[DS:SI]` into the `AL` register and automatically increments `SI` by 1.

**Q13: How did you implement case-insensitive username comparison?**
A: By passing both characters through a `to_lower` function before comparing them. If a character is between 'A' and 'Z', it adds 32 (20H) to convert it to lowercase.

**Q14: Explain the `REP STOSB` instruction used in `clear_buffer`.**
A: `STOSB` stores `AL` into `[ES:DI]`. `REP` repeats this instruction `CX` times. We set `AL=0` and `CX=buffer_size` to quickly zero out a block of memory.

## 4. Procedures & Stack
**Q15: What is a procedure?**
A: A procedure is a reusable block of code defined with `PROC` and `ENDP`. It is invoked using `CALL` and ends with `RET` to return execution to the caller.

**Q16: How does the `CALL` instruction work?**
A: It pushes the current Instruction Pointer (`IP`) onto the stack, then changes `IP` to the address of the procedure.

**Q17: Why do we PUSH and POP registers at the start and end of procedures?**
A: To preserve the caller's register states. If a procedure uses `CX` internally, it `PUSH`es it first, and `POP`s it before returning so the caller's `CX` value isn't corrupted.

**Q18: What happens if PUSH and POP instructions are unbalanced?**
A: The stack pointer gets misaligned. When `RET` is called, it pops the wrong value into the Instruction Pointer, causing the program to crash.

**Q19: How do you pass parameters to your procedures?**
A: Parameters are passed using specific registers. For example, `DI` holds buffer pointers, and `CX` holds lengths. This is faster than pushing parameters onto the stack.

## 5. Memory & Arrays
**Q20: How are multiple users stored in memory?**
A: We use parallel arrays (`usernames`, `passwords`, `sec_ques`, `sec_ans`). User index 0 is at offset 0 in all arrays, user 1 is at index 1, etc.

**Q21: Explain how memory offsets are calculated dynamically.**
A: By multiplying the user's index (0, 1, 2) by the fixed size of the element (e.g., `PASS_SIZE=16`). `Offset = Index × Size`.

**Q22: What does the `LEA` instruction do?**
A: Load Effective Address. It calculates the memory address of a label (like an array base) and stores that address in a register like `SI` or `DI`.

**Q23: Why use fixed-size records instead of just separating strings with nulls?**
A: Fixed-size records allow random access via index arithmetic `(Index × Size)`. Variable-length strings would require scanning sequentially from the beginning to find the Nth user.

## 6. Authentication Logic
**Q24: How does `find_user` work?**
A: It loops through the `usernames` array. In each iteration, it calculates the offset for the current index, points `DI` to it, and calls `str_cmpi`. If it matches, it returns the index.

**Q25: How is the lockout mechanism enforced?**
A: A global `attempt_cnt` variable tracks consecutive failures. If it hits `MAX_ATTEMPTS` (3), a `locked_flag` is set to 1, pushing the user into the `do_lockout` delay loop.

**Q26: Why increment the fail counter before jumping to lockout?**
A: To accurately track statistics. The `login_fail` array needs updating regardless of whether the session limit has been reached.

## 7. Password Security
**Q27: How did you implement password masking?**
A: By using `AH=08H` to read the key without echoing it to the screen. The program stores the real character in memory, but manually prints an asterisk (`*`) via `AH=02H`.

**Q28: How does the backspace key work during masking?**
A: The program detects `08H`. It decrements the character counter, then sends three characters to the screen: backspace (`08H`), a space (`20H`) to overwrite the `*`, and another backspace.

**Q29: Explain your password strength algorithm.**
A: It scans the string and sets flag registers if it finds an uppercase char, digit, or special char, plus it checks if length >= 8. It tallies a score out of 4 to classify Weak, Medium, or Strong.

**Q30: Why require the old password before changing to a new one?**
A: To ensure the person at the keyboard is actually the authenticated user (Session Security) and didn't just find the computer left logged in.

## 8. Branching & Loops
**Q31: Explain the difference between `JE` and `JB`.**
A: `JE` (Jump if Equal) jumps if the Zero Flag is set. `JB` (Jump if Below) is used for unsigned comparisons; it jumps if the Carry Flag is set.

**Q32: How did you simulate a time delay for the lockout?**
A: By using nested loops (the `delay` procedure) with high counter values in `CX` and `DX` running `NOP` instructions to artificially consume CPU cycles.

**Q33: What is the `LOOP` instruction doing in your code?**
A: `LOOP` decrements `CX`. If `CX` is not zero, it jumps to the specified label. It is used in print formatting and delays.

## 9. Project & Future
**Q34: What is the biggest limitation of this implementation?**
A: Data persistence. Because it stores users in memory variables (`.DATA`), all changes (new passwords, stats) are lost when the program exits.

**Q35: How would you add data persistence?**
A: By using DOS `INT 21H` file handling functions (AH=3DH to open, AH=3FH to read data into arrays at startup, and AH=40H to write data back to disk on exit).

**Q36: How could you encrypt the passwords in memory?**
A: By running an XOR operation on the password string using a predefined key before storing it, and XORing it again to decrypt before comparing.
