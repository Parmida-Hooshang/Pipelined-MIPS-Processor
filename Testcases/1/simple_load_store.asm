.data

.text
.globl main

main:
    lw      $t1,    0($zero)

    add     $t0,    $t0,    $t1
    sw      $t0,    0($zero)

    add     $t0,    $t0,    $t1
    sw      $t0,    8192($zero)

    add     $t0,    $t0,    $t1
    sw      $t0,    16384($zero)

    lw      $t0,    0($zero)
    lw      $t0,    8192($zero)
    lw      $t0,    16384($zero)
    
     
    
    