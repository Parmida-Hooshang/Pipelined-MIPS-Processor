.data

.text
.globl main

main:

    addi	$t0,    $zero,   0
    addi	$t2,    $zero,   0
    addi    $t3,    $zero,   12

loop:
    
    lw      $t1,    0($t0)

    add     $t2,    $t2,    $t1
    addi    $t0,    $t0,    4

    beq     $t0,    $t3,    quit

    beq     $zero,  $zero,  loop
    
quit:

    addi	$t0,    $zero,   -1

