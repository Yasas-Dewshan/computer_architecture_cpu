# RISC-V Assembly Lab
# E Numbers :
# Names :
# Description: 

.data
# Matrix A (4x4, row-major)
A:  .word 1, 2, 3, 4
    .word 5, 6, 7, 8
    .word 9, 10, 11, 12
    .word 13, 14, 15, 16

# Matrix B (4x4, row-major)
B:  .word 1, 2, 3, 4
    .word 0, 1, 2, 3
    .word 0, 0, 1, 2
    .word 0, 0, 0, 1

# Matrix C (4x4, initialized to 0)
C:  .word 0, 0, 0, 0
    .word 0, 0, 0, 0
    .word 0, 0, 0, 0
    .word 0, 0, 0, 0

.text
.globl _start

_start:
# ---------------------------------------------------------
# YOUR CODE GOES HERE:
# ---------------------------------------------------------

    li t0, 0          # i = 0
    li t2, 4
    
loop1:
    
    beq t0, t2, done

    li t1, 0          # j = 0

loop2:
    beq t1, t2, next_i

    li t2, 0          # sum = 0
    li a2, 0          # k = 0

loop3:
    li t3, 4
    beq a2, t3, store

    slli t3, t0, 2
    add t3, t3, a2
    slli t3, t3, 2
    la t4, A
    add t4, t4, t3
    lw a0, 0(t4)

    slli t3, a2, 2
    add t3, t3, t1
    slli t3, t3, 2
    la t4, B
    add t4, t4, t3
    lw a1, 0(t4)
    
    jal ra, mymul

    add t2, t2, a0

    addi a2, a2, 1
    j loop3

store:
    slli t3, t0, 2
    add t3, t3, t1
    slli t3, t3, 2
    la t4, C
    add t4, t4, t3
    sw t2, 0(t4)

    addi t1, t1, 1
    j loop2

next_i:
    addi t0, t0, 1
    j loop1

done:
    j done              # Main program complete


mymul:
    li t0,0        # Initialize t0 to 0
    
loop:
    beq a1,zero,finish        # Check if the multiplier is 0
    
    andi t1,a1,1              # LSB check the multiplier
    
    beq  t1,zero,shift        # If LSB is 0, Shift
    
    add t0,t0,a0              # Add the multiplicand to the product
    
shift:
    slli a0,a0,1              # Left shift the multiplicand
    srli a1,a1,1              # Right shift the multiplier
    
    j loop                    # Loops again
    
finish:
    mv a0,t0                  # Move the value to product
    jr ra                     # Return

