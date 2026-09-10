# RISC-V Assembly Lab
# E Numbers :
# Names :
# Description: 

.data
# Space to store the final calculated product
result: .word 0

.text
.globl _start

_start:
    # Load test values into a0 (multiplicand) and a1 (multiplier)
    # You can change these numbers to test different cases
    li   a0, 6        
    li   a1, 7        

    # Call the multiplication subroutine
    jal  ra, mymul

    # Store the returned result (in a0) into the data segment
    la   t0, result
    sw   a0, 0(t0)

# ---------------------------------------------------------
# Subroutine: mymul
# Arguments:
#   a0 = multiplicand
#   a1 = multiplier
# Returns:
#   a0 = product (a0 * a1)
# ---------------------------------------------------------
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
# ---------------------------------------------------------
# YOUR CODE GOES HERE:
# ---------------------------------------------------------

done:
    nop              # Main program complete