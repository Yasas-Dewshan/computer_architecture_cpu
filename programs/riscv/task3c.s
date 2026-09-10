# RISC-V Assembly Lab
# E Numbers : E/22/074, E/22/233
# Names :
# Description:

.data
# Matrix A (4x4, row-major)
A: .word 1, 2, 3, 4
   .word 5, 6, 7, 8
   .word 9, 10, 11, 12
   .word 13, 14, 15, 16

# Matrix B Column major
B: .word 1, 0, 0, 0
   .word 2, 1, 0, 0
   .word 3, 2, 1, 0
   .word 4, 3, 2, 1

# Matrix C (4x4, initialized to 0)
C: .word 0, 0, 0, 0
   .word 0, 0, 0, 0
   .word 0, 0, 0, 0
   .word 0, 0, 0, 0

.text
.globl _start

_start:
# ---------------------------------------------------------
# YOUR CODE GOES HERE:
# ---------------------------------------------------------

    la s0, A
    la s1, B
    la s2, C
    li s3, 4          # Loop stopper

    li t0, 0          # i = 0

loop1:
    bge t0, s3, done  # Condition check
    li t1, 0          # j = 0

loop2:
    bge t1, s3, next_i
    li t3, 0          # k = 0
    li t4, 0          # sum = 0

loop3:
    bge t3, s3, store

    # A[i][k]
    slli t5, t0, 2    # t5 = i * 4
    add  t5, t5, t3   # Get the element index
    slli t5, t5, 2    # Move t5 to next address
    add  t5, s0, t5   # Add t5 to the base A address
    lw   a0, 0(t5)    # Load to a0

    # B[k][j] After column major
    slli t6, t1, 2
    add  t6, t6, t3   
    slli t6, t6, 2    
    add  t6, s1, t6   
    lw   a1, 0(t6)    
    
    # Multiply
    mul a0,a0,a1

    add  t4, t4, a0   # sum += product

    addi t3, t3, 1    # k++
    j    loop3


store:
    # C[i][j]
    slli t5, t0, 2    # t5 = i * 4
    add  t5, t5, t1   # Index of the element
    slli t5, t5, 2    # Address calc
    add  t5, s2, t5   # Add the offset to base address of C

    sw   t4, 0(t5)    # C[i][j] = sum

    addi t1, t1, 1    # j++
    j    loop2


next_i:
    addi t0, t0, 1    # i++
    j    loop1

done:
    nop            # Main program complete