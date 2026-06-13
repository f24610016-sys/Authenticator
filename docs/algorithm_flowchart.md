# Algorithm & Flowcharts

This document describes the step-by-step algorithms and provides flowcharts for the key processes in the Secure Login System.

## 1. Overall System Flow

```mermaid
graph TD
    Start([Start]) --> Init[Initialize Data Segment]
    Init --> MainMenu[Display Main Menu]
    MainMenu --> InputChoice{User Choice?}
    InputChoice -- 1: Login --> Auth[Authentication Flow]
    InputChoice -- 2: Recover --> Rec[Recovery Flow]
    InputChoice -- 3: Exit --> ExitSys([Exit])
    InputChoice -- Invalid --> MainMenu
    
    Auth -- Success --> Dash[Dashboard]
    Auth -- Fail --> AttemptCheck{Attempts < 3?}
    AttemptCheck -- Yes --> MainMenu
    AttemptCheck -- No --> Lock[Lockout Mechanism]
    Lock --> MainMenu
    
    Dash --> DashMenu[Display Dashboard]
    DashMenu --> DashChoice{User Choice?}
    DashChoice -- 1: View Profile --> ViewP[View Profile]
    DashChoice -- 2: Change PW --> ChgP[Change Password Flow]
    DashChoice -- 3: View Stats --> ViewS[View Statistics]
    DashChoice -- 4: Logout --> Logout[Logout]
    
    ViewP --> DashMenu
    ChgP --> DashMenu
    ViewS --> DashMenu
    Logout --> MainMenu
    Rec --> MainMenu
```

## 2. Authentication Flow

**Algorithm (`authenticate`):**
1. Take username and masked password as input.
2. Call `find_user` to search the `usernames` array.
3. If username not found, increment global `attempt_cnt` and return FAILURE.
4. If username found, get its index.
5. Multiply index by `PASS_SIZE` (16) to get the password offset.
6. Compare the inputted password with the stored password at the offset.
7. If password matches, set `current_user` to the index, increment the `login_success` counter for that index, and return SUCCESS.
8. If password doesn't match, increment the `login_fail` counter for that index, increment global `attempt_cnt`, and return FAILURE.

```mermaid
graph TD
    Start([Start Auth]) --> GetUser[Get Username]
    GetUser --> FindUser{Username Exists?}
    FindUser -- No --> Fail[Return Failure]
    FindUser -- Yes --> GetIdx[Get Index]
    GetIdx --> CalcOff[Calc Password Offset]
    CalcOff --> Compare{Password Match?}
    Compare -- No --> FailUser[Inc Fail Count]
    FailUser --> Fail
    Compare -- Yes --> Success[Set current_user, Inc Success]
    Success --> ReturnSuccess([Return Success])
```

## 3. Password Masking Flow

**Algorithm (`read_masked`):**
1. Initialize character count to 0.
2. Loop:
   a. Read a character from standard input without echo (`INT 21H, AH=08H`).
   b. If Enter (`0DH`), terminate string with `0` and return.
   c. If Backspace (`08H`), handle backspace (move cursor back, print space, move cursor back) and decrement count.
   d. If Extended Key (`00H` or `E0H`), consume next byte and ignore.
   e. If buffer is full, ignore.
   f. Otherwise, store the character in the buffer.
   g. Print an asterisk `*` to standard output (`INT 21H, AH=02H`).
   h. Increment count and repeat.

## 4. Password Strength Validation

**Algorithm (`chk_strength`):**
1. Initialize score to 0.
2. Scan the new password string character by character.
3. Track length. If length >= 8, add 1 to score.
4. If it contains an uppercase letter (A-Z), add 1 to score.
5. If it contains a digit (0-9), add 1 to score.
6. If it contains a special character (not A-Z, a-z, 0-9), add 1 to score.
7. Return:
   - 0 (Weak) if score <= 1
   - 1 (Medium) if score == 2
   - 2 (Strong) if score >= 3

## 5. Account Lockout Mechanism

**Algorithm (`do_lockout`):**
1. Display a security warning on the screen.
2. Initialize countdown counter to 5.
3. Loop:
   a. Display remaining seconds.
   b. Call `delay` procedure (nested loops).
   c. Decrement counter.
   d. If counter > 0, repeat.
4. Clear `attempt_cnt` and `locked_flag`.
5. Display unlock message and return to main menu.
