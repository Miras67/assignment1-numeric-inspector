# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview
This project is an introductory x86-64 assembly program written in NASM syntax using the SASM IDE. The purpose of the **Numeric Data Inspector** is to demonstrate how integers of different sizes and signs are stored in memory, transferred into CPU registers, and processed using basic arithmetic instructions. The program declares byte, word, doubleword, and quadword values, copies them between memory and 64-bit registers using zero extension where needed, and performs addition, subtraction, multiplication, unsigned division, and signed addition, storing all results in the `.bss` section for debugger inspection.

---

## B. Environment and Program Structure
* **IDE:** SASM (SimpleASM)
* **Assembler:** NASM (Intel syntax)
* **Architecture / Mode:** x86-64 (64-bit mode)

**Program Sections:**
* `section .data` — stores initialized variables and constants with known values before program execution starts.
* `section .bss` — reserves uninitialized memory space for storing copied values and arithmetic results during runtime.
* `section .text` — contains the executable machine instructions.

**Entry Point & Memory vs. Registers:**
The program defines its entry point with `global main` and the `main:` label so the linker and debugger know where execution begins. In x86-64 assembly, the CPU cannot perform arithmetic directly between two memory locations; data must first be loaded from RAM (memory operands) into fast internal CPU storage (register operands such as `RAX`, `RBX`, `RCX`, `RDX`), processed there, and then written back to memory.

---

## C. Data Representation

### Declared Variables and Directives
| Variable / Constant | Directive | Initial Value | Size | Description |
| :--- | :---: | :--- | :---: | :--- |
| `byte_value` | `db` | `0x2A` (42) | 1 byte (8 bits) | Unsigned byte |
| `word_value` | `dw` | `0x1234` (4660) | 2 bytes (16 bits) | Unsigned word |
| `dword_value` | `dd` | `0x12345678` | 4 bytes (32 bits) | Unsigned doubleword |
| `qword_value` | `dq` | `0x1122334455667788` | 8 bytes (64 bits) | Unsigned quadword |
| `first_number` | `dq` | `125` | 8 bytes (64 bits) | First operand |
| `second_number` | `dq` | `8` | 8 bytes (64 bits) | Second operand |
| `signed_number` | `dq` | `-37` | 8 bytes (64 bits) | Signed 64-bit integer |
| `MULTIPLIER` | `equ` | `3` | — | Compile-time constant |

* **Difference between `db`, `dw`, `dd`, and `dq`:** These directives allocate different amounts of memory for data: `db` (Define Byte) reserves 1 byte, `dw` (Define Word) reserves 2 bytes, `dd` (Define Doubleword) reserves 4 bytes, and `dq` (Define Quadword) reserves 8 bytes.
* **Variable vs. Constant:** A variable (`db`, `dw`, `dd`, `dq`) occupies actual space in memory at a specific address and its value can change during execution. A constant (`equ`) is just a symbolic name replaced by a fixed number by the assembler at compile time—it takes no memory space.

### Data Representation Analysis
1. **Binary, Decimal, and Hexadecimal Systems:** Decimal (base-10) uses digits `0–9` and is used by humans. Binary (base-2) uses only `0` and `1`, matching physical on/off states in hardware. Hexadecimal (base-16) uses `0–9` and `A–F`; each hex digit represents exactly 4 bits, making it a compact way to read binary values.
2. **Conversion of 42 (Decimal):**
   * **Binary:** `00101010` (or `101010` in 6 bits: 32 + 8 + 2 = 42)
   * **Hexadecimal:** `0x2A` (2 * 16 + 10 = 42)
3. **Bit Sizes:**
   * **Byte:** 8 bits
   * **Word:** 16 bits
   * **Doubleword:** 32 bits
   * **Quadword:** 64 bits
4. **Signed vs. Unsigned Integers:** Unsigned integers represent only zero and positive numbers (using all bits for magnitude). Signed integers can represent both positive and negative numbers by reserving the most significant bit (MSB) as the sign bit (`0` for positive, `1` for negative).
5. **Two's Complement Representation:** Negative numbers are stored using two's complement: take the binary representation of the positive value, invert all bits (`0` becomes `1`, `1` becomes `0`), and add `1`. For example, `-37` in 64-bit hex is `0xFFFFFFFFFFFFFFDB`. This allows the CPU to use the same addition circuitry for both positive and negative integers.
6. **Little-Endian Ordering (`qword_value`):** x86-64 uses little-endian byte order, meaning the least significant byte (LSB) is stored at the lowest memory address. This makes type casting and multi-byte arithmetic easier for the hardware. For `qword_value = 0x1122334455667788`, the bytes are stored in memory in reverse byte order (from lowest address to highest):
   `88 77 66 55 44 33 22 11`
7. **CPU Register vs. Memory Location:** Registers are tiny, ultra-fast storage units built directly inside the CPU core, accessed by name (`RAX`, `RBX`, etc.). Memory (RAM) is much larger external storage accessed by numerical addresses, and reading/writing to RAM takes significantly more CPU cycles.
8. **Loading with `MOVZX`:** When `MOVZX` loads a smaller value (like an 8-bit byte or 16-bit word) into a 64-bit register, it copies the source bits into the lower part of the register and fills all remaining upper bits with `0`, preventing leftover garbage data from affecting the number.
9. **`MOV` vs. `MOVZX`:** `MOV` copies data directly between operands of the **same size** without changing any bits. `MOVZX` (Move with Zero-Extend) copies a **smaller** unsigned operand into a **larger** register and pads the extra upper bits with zeros.
10. **Instruction Pointer (`RIP`) and General-Purpose Registers:** `RIP` holds the memory address of the next instruction the CPU will execute and automatically advances after each instruction. General-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI`, etc.) hold temporary data, addresses, operands, and arithmetic results during program execution.

---

## D. Implementation and Results

### Instructions Used
* **Data Transfer:** `MOVZX` was used to safely load `byte_value` (1 byte) into `RAX` and `word_value` (2 bytes) into `RBX` with zero extension. `MOV` into `ECX` loaded `dword_value` (4 bytes), which automatically zero-extends the upper 32 bits of `RCX` in x86-64. Standard 64-bit `MOV` instructions transferred `qword_value`, `first_number`, and `second_number` into registers and stored all values back into `.bss` variables.
* **Arithmetic:** `ADD` and `SUB` performed addition and subtraction in `RAX`. `IMUL` multiplied `125` by `8`. For unsigned `DIV`, `RDX` was cleared first using `XOR RDX, RDX` because `DIV` divides the 128-bit pair `RDX:RAX` by the divisor (`RBX`), placing the quotient in `RAX` and the remainder in `RDX`. Finally, `ADD` was used on `signed_number` (`-37`) and `8` to verify signed arithmetic.

### Verification Results
| Operation | Expression | Expected Result | Actual Result (SASM) | Status |
| :--- | :--- | :---: | :---: | :---: |
| Copy `byte_value` | `0x2A` to `saved_byte` | `42` (`0x2A`) | `42` | Pass |
| Copy `word_value` | `0x1234` to `saved_word` | `4660` (`0x1234`) | `4660` | Pass |
| Copy `dword_value` | `0x12345678` to `saved_dword` | `305419896` | `305419896` | Pass |
| Copy `qword_value` | `0x1122334455667788` to `saved_qword` | `0x1122334455667788` | `0x1122334455667788` | Pass |
| Addition (`ADD`) | `125 + 8` | `133` | `133` | Pass |
| Subtraction (`SUB`) | `125 - 8` | `117` | `117` | Pass |
| Multiplication (`IMUL`) | `125 * 8` | `1000` | `1000` | Pass |
| Division Quotient (`DIV`) | `125 / 8` (quotient) | `15` | `15` | Pass |
| Division Remainder (`DIV`) | `125 % 8` (remainder) | `5` | `5` | Pass |
| Signed Addition (`ADD`) | `-37 + 8` | `-29` | `-29` | Pass |

### SASM Debugger Screenshots
![SASM Memory Inspection 1](docs/screenshots/Снимок%20экрана%202026-12-16%20205743.png)
![SASM Memory Inspection 2](docs/screenshots/Снимок%20экрана%202026-12-16%20205752.png)

---

## E. Instructions to Assemble and Run
1. Open **SASM IDE**.
2. Go to **Settings -> Build**, ensure **Assembler** is set to **NASM** and **Mode** is set to **x64**, then click **OK**.
3. Open `src/numeric_inspector.asm` via **File -> Open**.
4. To run normally, click **Build and run** (`F9`).
5. To inspect registers and memory values, place a breakpoint on the `ret` instruction, press **Debug** (`F5`), and open **Debug -> Show registers** and **Debug -> Show memory**.

---

## F. Reflection
Working on this assignment helped me understand what actually happens at the hardware level behind high-level code. Unlike C++ or Java, where variables and math operations are handled automatically, x86-64 assembly requires explicitly managing data sizes, moving values from memory into registers before doing any math, and preparing specific registers like `RDX:RAX` before division.

The main challenge was getting used to operand sizes and debugger display formats in SASM—for instance, remembering to zero out `RDX` before `DIV` and switching the memory viewer to 64-bit (`q`) hex mode to inspect the full `qword_value`. Overall, inspecting the registers step by step made concepts like two's complement and little-endian byte order much clearer.
