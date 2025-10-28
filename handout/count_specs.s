
/*  Name: Samara Vassell
    Pledge: I pledge my honor that I have abided by the Stevens Honor System - Samara Vassell
 */

.global count_specs

count_specs: //X0 holds pointer to format string. Iterate over each byte until we reach a % -> ascii code = 37
    SUB SP, SP, 8 //make space on de stack
    STR X30, [SP, 0] //store ret addr on stack
    MOV X1, 0 //n = num_specifiers
    MOV X2, 0 //i = 0
    LDRB W3, [X0, X2] //str[i]
    MOV W4, 37 //ascii code for %
    MOV W5, 97 //ascii code for 'a'
    loop1: CMP W3, W4 //compare str[i] and %
    B.EQ check_a //branch if it is a %
    B final_check //otherwise j go to final check for null terminator
    check_a:  ADD X2, X2, 1 // i += 1
    LDRB W3, [X0, X2] //str[i]
    CMP W3, W5 //compare str[i] to 'a'
    B.NE dec_x2 //branch to decrement x2 AND check for null terminator if next char is not 'a'
    ADD X1, X1, 1 //num_specifiers += 1
    dec_x2: SUB X2, X2, 1 //decrement X2 so we can later check if that value that is NOT a is acc %
    final_check: ADD X2, X2, 1 // i += 1
    LDRB W3, [X0, X2] //str[i]
    CBNZ X3, loop1 //restart loop if not null terminator

    //By now X1 holds the number of specifiers. move it to X0 as the return value
    MOV X0, X1 //num of specifiers now in X0

    LDR X30, [SP, 0] //place ret addr back into X30
    ADD SP, SP, 8 //deallocate stack space
    RET //return 




/*
    Declare .data here if you need.
*/
