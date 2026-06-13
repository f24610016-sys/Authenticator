# Future Enhancements

The Secure Login System demonstrates core concepts, but can be expanded into a more robust application.

## 1. Password Encryption
**Description:** Storing plaintext passwords in memory is insecure. The system should encrypt passwords before storing them.
**Implementation Approach:** Use a simple XOR cipher. Before saving a password to the `passwords` array, iterate through the string and `XOR` each byte with a secret key (e.g., `5AH`). During authentication, the input buffer would be XORed with the same key before calling `str_cmp`.
**Difficulty:** Medium | **Est. Lines of Code:** 30

## 2. File-Based Storage
**Description:** Currently, user data is lost upon exit. Data should persist between runs.
**Implementation Approach:** Use DOS File I/O (`INT 21H`).
- `AH=3DH` to open a data file (`USERS.DAT`).
- `AH=3FH` to read the file contents into the arrays at startup.
- `AH=3CH` to create/truncate, and `AH=40H` to write the arrays back to disk when the user selects "Exit".
**Difficulty:** Hard | **Est. Lines of Code:** 100

## 3. Dynamic User Registration
**Description:** Allow new users to create accounts at runtime instead of hardcoding them.
**Implementation Approach:** Add a "Register" option to the main menu. Prompt for username (check if it exists using `find_user`), password, and security question. Store the data in the arrays at the index defined by `num_users`, then increment `num_users`.
**Difficulty:** Medium | **Est. Lines of Code:** 80

## 4. Session Timeout
**Description:** Automatically log the user out if they are idle for too long.
**Implementation Approach:** Hook the BIOS timer interrupt (`INT 1CH`). Create a global tick counter. In input procedures like `wait_key` or `read_string`, reset the counter whenever a key is pressed (`INT 16H` status check). If the tick counter exceeds a threshold, forcefully reset the stack, clear `current_user`, and jump to `MAIN`.
**Difficulty:** Hard | **Est. Lines of Code:** 60

## 5. Password History
**Description:** Prevent users from reusing their previous password.
**Implementation Approach:** Create a new parallel array (`prev_passwords`). During `change_pw`, before overwriting the password, run `str_cmp` against `prev_passwords`. If valid, move current to previous, and save the new password.
**Difficulty:** Easy | **Est. Lines of Code:** 40

## 6. Two-Factor Authentication
**Description:** Require a secondary PIN code along with the password.
**Implementation Approach:** Hardcode a 4-digit PIN for each user in a new parallel array. After successful password validation, display a prompt: "Enter 2FA PIN". Validate this against the array before granting access.
**Difficulty:** Easy | **Est. Lines of Code:** 50

## 7. Colored / GUI Interface
**Description:** Enhance the visual aesthetic beyond standard console text.
**Implementation Approach:** Write directly to Video Memory (`B800:0000`) instead of using `INT 21H AH=09H`. Define a procedure that takes a string offset, X, Y coordinates, and a color attribute byte, and moves the characters directly into the video buffer. Draw frames and colored dialog boxes.
**Difficulty:** Medium | **Est. Lines of Code:** 150

## 8. Audit Logging
**Description:** Keep a historical record of all login events.
**Implementation Approach:** Use DOS File Append mode. Every time `authenticate` finishes, open an `AUDIT.LOG` file, seek to EOF (`AH=42H`), and write the username, event type ("Success" or "Failure"), and close the file. (Note: Getting actual timestamps requires `INT 21H AH=2CH` Get System Time).
**Difficulty:** Hard | **Est. Lines of Code:** 120
