# 128-Bit Arbitrary Precision Arithmetic Processor (IBM Assembly)

An advanced low-level programming project focused on implementing arbitrary-precision arithmetic operations (**Addition, Subtraction, and Multiplication**) on **128-bit signed numbers** using **IBM Assembly (HLASM / System z Architecture)**. 

Since hardware registers in this architecture cannot natively hold 128-bit integers, this project treats large numbers as numeric strings, performing digit-by-digit arithmetic using custom software-level logic.

---

## 🎯 Project Objectives

* **Memory Management:** To gain a profound understanding of IBM Mainframe memory allocation, data representation, and base-displacement addressing.
* **Register Optimization:** Learning to manage limited architectural registers effectively under heavy constraints.
* **Large Number Representation:** Implementing robust logic to handle signed/unsigned integers exceeding the standard 64-bit boundary.

---

## ⚙️ Core Implementation & Logic

Because standard IBM registers (32-bit/64-bit) cannot directly store 128-bit values, inputs are captured as **strings** from the user. The program then processes these strings from right to left (least significant digit to most significant digit) to simulate hardware-level arithmetic.

### 1. Addition Logic
* Implements a standard carry-lookahead style digit-by-digit addition.
* Handles overflow detection beyond the 128-bit boundary.
* Corrects sign-bit representation issues inside binary storage during state transitions.

### 2. Subtraction Logic (Borrow-and-Correct)
* Evaluates subtrahend digits against minuend digits.
* **Borrow Mechanism:** If a digit result drops below zero, the system dynamically adds `10` to the current result, stores a `-1` borrow flag in a temporary register, and applies it as a decrement in the subsequent iteration loop.
* **String Reversal:** The output buffer naturally populates in reverse order; a specialized reverse-printing pointer algorithm is used to format the final string correctly.

### 3. Multiplication Logic (Nested-Loop Convolution)
* Implements string-based multiplication using dynamic memory updates.
* **Manual Address Decoupling:** Instead of passing nested loop counters directly to memory offsets (which caused invalid memory displacement references), the program manually decrements base address pointers to safely process string characters backwards.

---

## ⚡ Technical Challenges & Optimizations

### 🛑 Register Scarcity & Dynamic Reuse
Using nested loops for multiplication exhausted the available general-purpose registers (GPRs). Registers tracking the outer loop had to remain isolated, leaving the inner loop starving for resources.
* **Solution:** Implemented **Dynamic Register Re-use**. As soon as a register completed its transient life-cycle within a block, it was repurposed on-the-fly, reducing the reliance on stack pushing/popping and memory swapping.

### 🛑 Memory Access Latency
Continually writing intermediate multiplication products back to memory cells created processing bottlenecks. Efficient address indexing from the tail-end of the strings was required to maintain algorithmic accuracy.

### 🛑 Sign-Bit Corruption
During high-bit operations, shifting boundaries caused the sign bit to miscalculate, accidentally converting positive values to negative twos-complement forms. This was resolved via conditional mask checking before final storage.

---

## 🛠️ Tech Stack & Environment
* **Language:** IBM Assembly (HLASM / High Level Assembler)
* **Architecture:** IBM System/360, S/370, or z/Architecture (Mainframe)
* **Key Concepts:** Arbitrary-precision arithmetic, Base-Displacement Addressing, Character-to-Numeric Parsing.
