.data

.text
.globl main

main:

    addi	$t0,    $zero,   0
    addi	$t1,    $zero,   0
    addi    $t2,    $zero,   12

loop:

    addi    $t0,    $t0,    1
    add     $t1,    $t1,    $t0

    beq     $t0,    $t2,    quit

    beq     $zero,  $zero,  loop
    
quit:

