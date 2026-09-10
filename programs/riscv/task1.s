# RISC-V Assembly Lab
# E Numbers : E/22/074, E/22/233
# Names : W. Y. N. Dewshan, T. S. P. Matharaarachchi
# Description: 

.data
# Initialize the array with 5 sample integers
array:  .word 12, 7, 4, 15, 8   
length: .word 5                 

.text
.globl _start

_start:
    la   t0, array      # t0 = base address of the array
    lw   t1, length     # t1 = length of the array (5)
    li   t2, 0          # t2 = loop counter (i = 0)

# ---------------------------------------------------------
# YOUR CODE GOES HERE:
# Write the logic to iterate through the array.
# Check if each element is even or odd using 'andi'.
# Apply the addition or subtraction, and store it back.
    
loop:
    # Check the loop condition
    beq t2,t1,done
    
    # Load the first integer of the array
    lw t3,0(t0)
    
    # Load the LSB to t4
    andi t4,t3,1
    
    # Check if the LSB is 0
    beq t4,zero,even
    
odd:
    addi t3,t3,-5
    sw t3,0(t0)       # Store into the array
    j next            # Join to next
    
even:
    addi t3,t3,10
    sw t3,0(t0)
    
next:
    addi t0,t0,4
    addi t2,t2,1
    j loop            # Loops again
    
# ---------------------------------------------------------

done:
    nop                 # Jump here when the array processing is complete