# Secure Login & Authentication System — 8086 Assembly Language

A comprehensive, menu-driven login and authentication system written entirely in Intel 8086 Assembly Language. Designed as a **Computer Organization and Assembly Language (COAL)** semester project, it demonstrates practical implementation of string manipulation, memory addressing, authentication logic, branching, looping, procedures, and basic security concepts.

---

## Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | **User Authentication** | Verify username + password against stored records |
| 2 | **Password Masking** | Displays `*` instead of actual characters during input |
| 3 | **Multiple User Support** | 3 pre-loaded users stored in parallel arrays (expandable to 5) |
| 4 | **Login Attempt Limitation** | Maximum 3 attempts before account lockout |
| 5 | **Account Lock & Cooldown** | Security warning + simulated timed lockout |
| 6 | **Password Strength Validation** | Rates passwords as Weak / Medium / Strong |
| 7 | **Password Change** | Verify current → enter new → confirm → update in memory |
| 8 | **User Dashboard** | Profile view, password change, statistics, logout |
| 9 | **Login Statistics** | Tracks successful and failed login counts per user |
| 10 | **Password Recovery** | Reset password after answering a security question |
| 11 | **Input Validation** | Handles backspace, extended keys, buffer overflow, invalid choices |

---

## Pre-loaded User Accounts

| Username | Password | Security Question | Security Answer |
|----------|----------|--------------------|-----------------|
| `admin` | `Admin@123` | What is your favorite color? | `blue` |
| `student` | `Pass@456` | What is your pet name? | `buddy` |
| `guest` | `Guest@789` | What is your birth city? | `lahore` |

> **Note:** Usernames are case-insensitive. Passwords are case-sensitive.

---

## Assembly Concepts Demonstrated

- **String Handling** — Byte-by-byte comparison (`str_cmp`, `str_cmpi`), `LODSB`, `REP STOSB`
- **Memory Management** — Fixed-size parallel arrays, computed offsets (`index × SIZE`)
- **Loops** — `LOOP` instruction, `CMP`/`JNZ` counted loops
- **Conditional Branching** — `JE`, `JNE`, `JB`, `JA`, `JAE`, `JZ`, `JNZ`
- **Procedures** — 24 modular procedures with `CALL`/`RET`, `PROC`/`ENDP`
- **Arrays** — Username, password, question, answer, and statistics arrays
- **Stack Operations** — `PUSH`/`POP` for register preservation in every procedure
- **DOS Interrupts** — `INT 21H` (functions `02H`, `08H`, `09H`, `4CH`)
- **BIOS Interrupts** — `INT 10H` (functions `02H`, `06H`) for screen control

---

## Building & Running

### EMU8086 (Recommended)

1. Open **EMU8086**
2. Click **File → Open** and select `LOGIN.ASM`
3. Click **Emulate** (or press F5)
4. Click **Run** in the emulator window

### MASM (Microsoft Macro Assembler)

```bat
masm LOGIN.ASM;
link LOGIN.OBJ;
LOGIN.EXE
```

### TASM (Turbo Assembler)

```bat
tasm LOGIN.ASM
tlink LOGIN.OBJ
LOGIN.EXE
```

> **Requirements:** Any 8086-compatible assembler. No external libraries or includes needed.

---

## Project Structure

```
Project/
├── LOGIN.ASM                         # Complete assembly source code
├── README.md                         # This file
└── docs/
    ├── algorithm_flowchart.md        # Algorithms & flowcharts
    ├── memory_layout.md              # Data segment memory map
    ├── module_description.md         # Procedure-by-procedure documentation
    ├── testing_scenarios.md          # Test cases & expected outputs
    ├── viva_questions.md             # 35+ viva Q&A
    └── future_enhancements.md        # Proposed extensions
```

---

## Documentation

| Document | Contents |
|----------|----------|
| [Algorithm & Flowchart](docs/algorithm_flowchart.md) | Pseudocode algorithms and Mermaid flowcharts for all major flows |
| [Memory Layout](docs/memory_layout.md) | Detailed data segment map with offsets and array structure |
| [Module Description](docs/module_description.md) | Every procedure documented: purpose, I/O, registers, dependencies |
| [Testing Scenarios](docs/testing_scenarios.md) | 20+ test cases covering all features with expected outputs |
| [Viva Questions](docs/viva_questions.md) | 35+ questions and answers organized by topic |
| [Future Enhancements](docs/future_enhancements.md) | 10 proposed extensions with implementation approaches |

---

## Password Strength Criteria

| Criteria | Points |
|----------|--------|
| Length ≥ 8 characters | +1 |
| Contains uppercase letter (A-Z) | +1 |
| Contains digit (0-9) | +1 |
| Contains special character | +1 |

| Total Points | Rating |
|-------------|--------|
| 0–1 | **Weak** |
| 2 | **Medium** |
| 3–4 | **Strong** |

---

## License

This project is developed for educational purposes as part of a COAL semester project.
