# Testing Scenarios

This document outlines the testing strategy for the Secure Login System.

## Pre-loaded Users
1. **Username:** `admin` | **Password:** `Admin@123` | **Q:** What is your favorite color? | **A:** `blue`
2. **Username:** `student` | **Password:** `Pass@456` | **Q:** What is your pet name? | **A:** `buddy`
3. **Username:** `guest` | **Password:** `Guest@789` | **Q:** What is your birth city? | **A:** `lahore`

---

## Test Cases

| Test ID | Category | Description | Steps | Input Data | Expected Output | Status |
|---|---|---|---|---|---|---|
| TC-01 | Successful Login | Verify valid login for admin | Select 1, enter valid credentials | `admin`, `Admin@123` | "ACCESS GRANTED", Dashboard shows | `[  ]` |
| TC-02 | Successful Login | Verify valid login for student | Select 1, enter valid credentials | `student`, `Pass@456` | "ACCESS GRANTED", Dashboard shows | `[  ]` |
| TC-03 | Failed Login | Wrong password | Select 1, enter valid user, wrong pass | `admin`, `Wrong123` | "ACCESS DENIED", Attempts remaining: 2 | `[  ]` |
| TC-04 | Failed Login | Wrong username | Select 1, enter invalid user | `unknown`, `Admin@123` | "ACCESS DENIED", Attempts remaining: 2 | `[  ]` |
| TC-05 | Failed Login | Case sensitivity (Password) | Select 1, wrong case password | `admin`, `admin@123` | "ACCESS DENIED" | `[  ]` |
| TC-06 | Case-Insensitive | Username case handling | Select 1, uppercase username | `ADMIN`, `Admin@123` | "ACCESS GRANTED" | `[  ]` |
| TC-07 | Password Masking | Verify visual masking | Select 1, type password | `mypass` | Six asterisks (`******`) displayed | `[  ]` |
| TC-08 | Lockout | Three-attempt lockout | Enter wrong password 3 times | (Any wrong combinations) | "SECURITY WARNING", Cooldown countdown | `[  ]` |
| TC-09 | Lockout | Recovery after lockout | Wait for cooldown, login correctly | `admin`, `Admin@123` | "ACCESS GRANTED" | `[  ]` |
| TC-10 | Dashboard | Dashboard Navigation | Login, test menu options 1-4 | Choices `1`, `2`, `3`, `4` | Correct screens displayed | `[  ]` |
| TC-11 | View Profile | Profile accuracy | Login, choose View Profile | `1` | Displays username, `*********`, sec Q | `[  ]` |
| TC-12 | Change Password | Successful change | Choose Change PW, old pw, new pw x2 | `Admin@123`, `New@123`, `New@123`| "Password changed successfully!" | `[  ]` |
| TC-13 | Change Password | Wrong current password | Choose Change PW, wrong old pw | `Wrong123` | "Error: Incorrect current password!" | `[  ]` |
| TC-14 | Change Password | Mismatched confirmation | Enter new pw, different confirm pw | `Admin@123`, `New@1`, `New@2` | "Error: Passwords do not match!" | `[  ]` |
| TC-15 | Password Strength | Weak password check | Change pw, enter short password | `Admin@123`, `abc`, `abc` | Warns "WEAK" | `[  ]` |
| TC-16 | Password Strength | Strong password check | Change pw, enter complex password | `Admin@123`, `S+rong123`, `S+rong123` | Rates "STRONG" | `[  ]` |
| TC-17 | Login Statistics | Counter verification | Login twice, fail once, check stats | - | Successes: 2, Fails: 1 | `[  ]` |
| TC-18 | Password Recovery | Successful reset via Q&A | Main menu 2, enter user, answer | `admin`, `blue` | Prompts for new password | `[  ]` |
| TC-19 | Password Recovery | Wrong answer | Main menu 2, user, wrong answer | `admin`, `red` | "Error: Incorrect answer!" | `[  ]` |
| TC-20 | Menu Validation | Invalid choice handling | Main menu, enter invalid number | `9` | "Invalid choice! Please try again." | `[  ]` |
