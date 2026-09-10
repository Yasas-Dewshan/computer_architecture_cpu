// R1 = 5
loadi 1 0x05

// R2 = 7
loadi 2 0x07

// R3 = R1 + R2
add 3 1 2

// Loop forever to the previous instruction
j 0xFF