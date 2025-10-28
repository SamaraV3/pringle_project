
/*  Name: Samara Vassell
    Pledge: I pledge my honor that I have abided by the Stevens Honor System - Samara Vassell
 */

.global pringle

pringle:
    SUB SP, SP, 96 //allocate stack space
    STR X30, [SP, 0]//store ret addr on stack
    //Now store X19-X29 onto stack since this is a callee function
    STR X19, [SP, 8]
    STR X20, [SP, 16]
    STR X21, [SP, 24]
    STR X22, [SP, 32]
    STR X23, [SP, 40]
    STR X24, [SP, 48]
    STR X25, [SP, 56]
    STR X26, [SP, 64]
    STR X27, [SP, 72]
    STR X28, [SP, 80]
    STR X29, [SP, 88]
    /*Thought process:
    1: run count_specs to get count of all of them. Store as many as needed in X19-X29 (2 if only 1 spec, 6 if 3 specs)
    2: iterate over input string whose addr is in X0 (will move to X20 or smthn).
        2.1: If its a "%" followed by "a", place necessary values in X0 and X1 then run concat_array. Then iterate thru str pointed to by
        X0 to copy each value into ret_str until a null terminator is reached (Do NOT copy the null terminator)
        2.2: If it is not a spec j copy to ret_str as expected
    3: Once we've reached a null terminator in the input string we copy that null terminator and return the addr of ret_str
    */
    MOV X19, X0 //move format str addr into X19
    ADR X20, ret_str //holds addr for string we will be writing to
    MOV X21, X1 //move first arr argument into X21
    MOV X22, X2 //move first arr length argument into X22
    MOV X23, X3 //move 2nd arr argument into X23 regardless of if it exists
    MOV X24, X4 //move 2nd arr length argument into X24
    MOV X25, X5 //move 3rd arr argument into X25
    MOV X26, X6 //move 3rd arr length argument into X26
    MOV X27, 37 //ascii code for '%'
    MOV X28, 97 //ascii code for 'a'

    BL count_specs // Now we get the count of specs in the format string. That is the value present in X0
    MOV X29, 2 //used for comparing with specs
    CMP X0, X29 //compare spec_count to 2

    //part 2: iterate over format_str pointed to by X19. similar process as in count_specs function
    /*  int i = 0; int index = 0;
        while True {
            j = i + 1
            if (format_str[i]=="%") AND (format_str[j]=="a") {
                x0 = x21 //since x21 holds addr for first array
                x1 = x22 //since x22 holds length of that array
                concat_array(x0, x1) //now x0 holds the addr pointing to the converted array
                k = 0
                while True {
                    ret_str[index] = x0[k];
                    k++; index++;
                    if (x0[k]==null terminator) {index--; break;}
                }


            } else {
                ret_str[index] = format_str[i];
                index++; i++;
            }
            if (format_str[i]==null terminator) {ret_str[index]=null terminator; break;}
        }
    */
    
    //Case 1; spec count is 1
    count1: MOV X2, 0 //i = 0
    MOV X3, 0 //index = 0
    
    outer_loop1: ADD X4, X2, 1 //j = i+1
    LDRB W5, [X19, X2] //format_str[i]
    CBZ X5, end //dont even bother doing the rest if we've reached a null terminator in the format str
    CMP X5, X27 //compare format_str[i] to '%'
    B.NE copy_char1
    LDRB W5, [X19, X4] //format_str[j]
    CMP X5, X28 //compare format_str[j] to 'a'
    B.NE copy_char1
    //Getting here implies there IS a spec starting at i so we need to run the concat_array proc. Save necessary values onto stack first
    //save X2-X5 onto the stack
    SUB SP, SP, 32
    STR X2, [SP, 0]
    STR X3, [SP, 8]
    STR X4, [SP, 16]
    STR X5, [SP, 24]
    //Place array1 and len_array1 into X0 and X1 respectively
    MOV X0, X21 //now X0 holds addr of first array
    MOV X1, X22 //now X1 holds length of first array
    BL concat_array //run concat_array. Now X0 = addr of concat_array_outstr

    //restore values placed on stack back into their respective registers
    LDR X2, [SP, 0]
    LDR X3, [SP, 8]
    LDR X4, [SP, 16]
    LDR X5, [SP, 24]
    ADD SP, SP, 32

    //now we need to carry out the inner loop
    MOV X6, 0 //k = 0 for indexing thru concat_array_outstr
    ADD X2, X2, 2 //i += 2 so that we skip over the "%a" in format_str
    inner_loop1: LDRB W7, [X0, X6] //concat_array_outstr[k]
    CBZ X7, outer_loop2 //if we reach the end of concat_array_outstr we still need to copy the rest of the values in the format_str. So go to outer_loop2
    STRB W7, [X20, X3] //ret_str[index] = concat_array_outstr[k]
    ADD X6, X6, 1 //k += 1
    ADD X3, X3, 1 //index += 1
    B inner_loop1

    //below is the case where we have not seen a spec
    copy_char1: LDRB W5, [X19, X2] //format_str[i]
    STRB W5, [X20, X3] //ret_str[index] = format_str[i]
    ADD X2, X2, 1 //i += 1
    ADD X3, X3, 1 //index += 1
    B outer_loop1 //restart outer_loop1


    //loop2: only adds arr values if there is a 2nd one
    outer_loop2: ADD X4, X2, 1 //j = i+1
    LDRB W5, [X19, X2] //format_str[i]
    CBZ X5, end //dont even bother doing the rest if we've reached a null terminator in the format str
    CMP X5, X27 //compare format_str[i] to '%'
    B.NE copy_char2
    LDRB W5, [X19, X4] //format_str[j]
    CMP X5, X28 //compare format_str[j] to 'a'
    B.NE copy_char2
    //Getting here implies there IS a spec starting at i so we need to run the concat_array proc. Save necessary values onto stack first
    //save X2-X5 onto the stack
    SUB SP, SP, 32
    STR X2, [SP, 0]
    STR X3, [SP, 8]
    STR X4, [SP, 16]
    STR X5, [SP, 24]
    //Place array1 and len_array1 into X0 and X1 respectively
    MOV X0, X23 //now X0 holds addr of second array
    MOV X1, X24 //now X1 holds length of second array
    BL concat_array //run concat_array. Now X0 = addr of concat_array_outstr

    //restore values placed on stack back into their respective registers
    LDR X2, [SP, 0]
    LDR X3, [SP, 8]
    LDR X4, [SP, 16]
    LDR X5, [SP, 24]
    ADD SP, SP, 32

    //now we need to carry out the inner loop
    MOV X6, 0 //k = 0 for indexing thru concat_array_outstr
    ADD X2, X2, 2 //i += 2 so that we skip over the "%a" in format_str
    inner_loop2: LDRB W7, [X0, X6] //concat_array_outstr[k]
    CBZ X7, outer_loop3 //if we reach the end of concat_array_outstr we still need to copy the rest of the values in the format_str. So go back to outer_loop
    STRB W7, [X20, X3] //ret_str[index] = concat_array_outstr[k]
    ADD X6, X6, 1 //k += 1
    ADD X3, X3, 1 //index += 1
    B inner_loop2

    //below is the case where we have not seen a spec
    copy_char2: LDRB W5, [X19, X2] //format_str[i]
    STRB W5, [X20, X3] //ret_str[index] = format_str[i]
    ADD X2, X2, 1 //i += 1
    ADD X3, X3, 1 //index += 1
    B outer_loop2 //restart outer_loop2


    //reach outer_loop3 if there is 2 arrays minimum --> checks for third possible one
    outer_loop3: ADD X4, X2, 1 //j = i+1
    LDRB W5, [X19, X2] //format_str[i]
    CBZ X5, end //dont even bother doing the rest if we've reached a null terminator in the format str
    CMP X5, X27 //compare format_str[i] to '%'
    B.NE copy_char3
    LDRB W5, [X19, X4] //format_str[j]
    CMP X5, X28 //compare format_str[j] to 'a'
    B.NE copy_char3
    //Getting here implies there IS a spec starting at i so we need to run the concat_array proc. Save necessary values onto stack first
    //save X2-X5 onto the stack
    SUB SP, SP, 32
    STR X2, [SP, 0]
    STR X3, [SP, 8]
    STR X4, [SP, 16]
    STR X5, [SP, 24]
    //Place array1 and len_array1 into X0 and X1 respectively
    MOV X0, X25 //now X0 holds addr of third array
    MOV X1, X26 //now X1 holds length of third array
    BL concat_array //run concat_array. Now X0 = addr of concat_array_outstr

    //restore values placed on stack back into their respective registers
    LDR X2, [SP, 0]
    LDR X3, [SP, 8]
    LDR X4, [SP, 16]
    LDR X5, [SP, 24]
    ADD SP, SP, 32

    //now we need to carry out the inner loop
    MOV X6, 0 //k = 0 for indexing thru concat_array_outstr
    ADD X2, X2, 2 //i += 2 so that we skip over the "%a" in format_str
    inner_loop3: LDRB W7, [X0, X6] //concat_array_outstr[k]
    CBZ X7, outer_loop3 //if we reach the end of concat_array_outstr we still need to copy the rest of the values in the format_str. So go back to outer_loop3 since we check for no more arrays
    STRB W7, [X20, X3] //ret_str[index] = concat_array_outstr[k]
    ADD X6, X6, 1 //k += 1
    ADD X3, X3, 1 //index += 1
    B inner_loop3

    //below is the case where we have not seen a spec
    copy_char3: LDRB W5, [X19, X2] //format_str[i]
    STRB W5, [X20, X3] //ret_str[index] = format_str[i]
    ADD X2, X2, 1 //i += 1
    ADD X3, X3, 1 //index += 1
    B outer_loop3 //restart outer_loop3

    //ending where we place a null terminator at the end of ret_str
    end: STRB WZR, [X20, X3] //ret_str[index] = null terminator

    //The below prints the final string
    MOV X0, 1 /*Destination now in X0*/
    MOV X1, X20 /* move address of ret_str into X1 from X20*/
    MOV X2, X3 //moves length of ret_str into x2 from x3
    MOV X8, 64 /*System call number for printing now in X8*/
    SVC 0 /*the actual system call*/
    
    MOV X0, X3 //x0 = length of newly formatted arr = return value

    //now return original values for X19-X29 into those registers
    LDR X19, [SP, 8]
    LDR X20, [SP, 16]
    LDR X21, [SP, 24]
    LDR X22, [SP, 32]
    LDR X23, [SP, 40]
    LDR X24, [SP, 48]
    LDR X25, [SP, 56]
    LDR X26, [SP, 64]
    LDR X27, [SP, 72]
    LDR X28, [SP, 80]
    LDR X29, [SP, 88]

    LDR X30, [SP, 0]//place ret addr back into X30
    ADD SP, SP, 96 //deallocate stack space
    RET




/*
    Declare .data here if you need.
*/
.data
    ret_str:  .fill 1024, 1, 0 //where I will place the final str with all values filled in
