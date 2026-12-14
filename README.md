# 🛡️ Mini Firewall System

### Computer Organization and Assembly Language (COAL) — Semester Project

**A menu-driven firewall simulator written in x86 Assembly Language and run in EMU8086, developed as a COAL semester project at Riphah International University (CY3-1).**

---

## 📖 About the Project

The **Mini Firewall System** simulates how a real firewall manages network traffic rules. The program keeps a table of firewall rules, where every rule connects a **port number** with its **network service** (FTP, SSH, HTTP, HTTPS, and more) and a **status** — `ALLOWED` or `BLOCKED`.

From a simple text menu, the user can view all rules, add new rules, block or unblock any port, and test a traffic request by entering a destination IP address and port. The system then checks the request against the rule table and clearly reports whether the request is **ALLOWED** or **BLOCKED**.

The whole project is written in a single Assembly file using parallel arrays, procedures, a display macro, and DOS interrupts for input and output.

## ✨ Features

- **View Firewall Rules** — displays every rule in a clean table of port, service, and status
- **Add New Firewall Rule** — adds a rule for any port; the service is detected automatically from the port number, and duplicate ports are rejected
- **Block a Port** — changes an existing rule's status to `BLOCKED`
- **Unblock a Port** — changes an existing rule's status back to `ALLOWED`
- **Check Traffic Route** — enter a destination IP and port to see the service, its status, and whether the request is allowed or blocked
- **Automatic Service Detection** — well-known ports are recognized by name (see the table below); unknown ports are shown as `CUSTOM`
- **Input Validation** — non-numeric input, invalid menu choices, and numbers too large for 16 bits are rejected with clear error messages
- **Rule Capacity** — stores up to **20 firewall rules** and reports when the table is full
- **Default Policy** — if no rule exists for a port, traffic is allowed by default and the program says so

## 🧱 Default Firewall Rules

The program starts with these six rules already loaded:

| Port | Service | Status |
| --- | --- | --- |
| 21 | FTP | 🔴 BLOCKED |
| 22 | SSH | 🟢 ALLOWED |
| 23 | TELNET | 🔴 BLOCKED |
| 25 | SMTP | 🟢 ALLOWED |
| 80 | HTTP | 🔴 BLOCKED |
| 443 | HTTPS | 🟢 ALLOWED |

## 🔍 Recognized Services

| Port | Service | Port | Service |
| --- | --- | --- | --- |
| 20, 21 | FTP | 143 | IMAP |
| 22 | SSH | 443 | HTTPS |
| 23 | TELNET | 3306 | MYSQL |
| 25 | SMTP | 3389 | RDP |
| 53 | DNS | 8080 | HTTP-ALT |
| 80 | HTTP | any other | CUSTOM |
| 110 | POP3 | | |

## 🖥️ Menu

```text
====================================
          MINI FIREWALL SYSTEM
====================================

1. View Firewall Rules
2. Add New Firewall Rule
3. Block a Port
4. Unblock a Port
5. Check Traffic Route
6. Exit

Enter your choice:
```

## 🗂️ Project Structure

```text
COAL-Project/
│
├── MINI_FIREWALL_SYSTEM_Project.asm   # Complete Assembly source code
└── README.md                          # Project documentation
```

## 🛠️ Tech Stack

- **Language:** x86 Assembly Language (`.model small`)
- **Emulator:** EMU8086 / DOSBox
- **Course:** Computer Organization and Assembly Language (CS2213)

## 🚀 How to Run

1. Open `MINI_FIREWALL_SYSTEM_Project.asm` in **EMU8086**.
2. Click **Compile**, then **Run** (or **Emulate**).
3. Use the on-screen menu: type a number from **1 to 6** and press **Enter**.
4. Try option **1** to view the default rules, then option **5** with port **443** (allowed) and port **80** (blocked) to see the traffic check in action.
5. Choose option **6** to exit.

## 🧠 Concepts Used

- **Parallel arrays** — `ports`, `serviceIds`, and `statuses` arrays keep each rule's data together by index
- **Procedures** — the program is divided into 14 procedures, including `VIEW_RULES`, `ADD_RULE`, `BLOCK_PORT`, `UNBLOCK_PORT`, `CHECK_TRAFFIC`, `FIND_PORT`, and `GET_SERVICE`
- **Linear search** — `FIND_PORT` scans the rule table to locate a port
- **Macro** — `PRINT_MSG` displays any `$`-terminated string in one line
- **DOS interrupts (`int 21h`)** — `AH=09h` prints strings, `AH=0Ah` reads buffered keyboard input, `AH=02h` prints single characters, and `AH=4Ch` exits the program
- **Number conversion** — typed digits are converted to a 16-bit number with overflow checking, and numbers are printed back digit by digit using division by 10
- **Conditional jumps and loops** — menu selection, status checks, and table display are all driven by `cmp`, conditional jumps, and the `loop` instruction

## 🎓 Academic Note

This project was developed as a **COAL semester project** at **Riphah International University** (Class CY3-1), applying concepts of computer organization, registers, memory arrays, procedures, interrupts, and Assembly programming. Rules are stored in memory while the program runs, the same way a basic packet-filtering firewall keeps its rule table.

## 👥 Team

| Name | Role |
| --- | --- |
| **Muhammad Awais** | Team Member |
| **Syed Qalbi Hussain** | Team Member |
| **Abdul Wahab Khan** | Team Member |

---

*Built in x86 Assembly by the COAL project team — Mini Firewall System.*
