.data

.text
.globl main

main:
    lw      $t0,    0($zero)
    lw      $t1,    4($zero)
    lw      $t2,    8($zero)

    add     $t0,    $t0,    $t1
    sub     $t0,    $t0,    $t2

    or      $t0,    $t0,    $t1
    and     $t0,    $t0,    $t2
    
    sw      $t0,    0($zero)
    sw      $t1,    8192($zero)
    sw      $t2,    16384($zero)

    lw      $t3,    0($zero)

