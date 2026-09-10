// ---------------------------------------------------------
// Fibonacci Sequence (First 10 Numbers)
// Stores: 0,1,1,2,3,5,8,13,21,34
// ---------------------------------------------------------

// Initialize registers
loadi 0 0x00      // R0 = current Fibonacci number (a = 0)
loadi 1 0x01      // R1 = next Fibonacci number (b = 1)

loadi 3 0x00      // R3 = memory address
loadi 4 0x01      // R4 = constant 1

loadi 5 0x00      // R5 = loop counter
loadi 6 0x0F      // R6 = total numbers to generate (10)

// ---------------- LOOP ----------------

swd 0 3           // Store current Fibonacci number at Memory[R3]

add 2 0 1         // R2 = R0 + R1

mov 0 1           // R0 = R1
mov 1 2           // R1 = R2

add 3 3 4         // Memory address++
add 5 5 4         // Counter++

beq 0x01 5 6      // If counter == 10, skip next instruction

j 0xF8            // Jump back to LOOP (-7 instructions)


// ---------------- END ----------------

j 0xFF            // Infinite loop