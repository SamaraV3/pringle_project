
/*  Name: Samara Vassell
    Pledge: I pledge my honor that I have abided by the Stevens Honor System - Samara Vassell
 */

.global concat_array

concat_array:
   /*Assumption is that:
   X0 = addr of array
   X1 = length of array*/

   SUB SP, SP, 80 //allocate stack space for 10 registers
   STR X30, [SP, 0] //place return addr on stack
   //below lines store X19-X27 onto stack since this is a callee function that uses those registers
   STR X19, [SP, 8]
   STR X20, [SP, 16]
   STR X21, [SP, 24]
   STR X22, [SP, 32]
   STR X23, [SP, 40]
   STR X24, [SP, 48]
   STR X25, [SP, 56]
   STR X26, [SP, 64]
   STR X27, [SP, 72]

   /*Pseudocode:
   for num in array:
         char_num = itoascii(num)
         for char_val in char_num:
            if char_val not null terminator:
               concat_array_outstr[index] = char_val
            else:
               concat_array_outstr[index] = " "
            index++
   return concat_array_outstr addr
   Idea: Use X19-X29
   */
   MOV X19, X0 //move addr of array into X19
   MOV X20, 8 //move size of 1 quadd into X20
   MUL X20, X20, X1 //move length of array * 8 bytes into X20 for comparison in outer loop
   ADR X21, concat_array_outstr //move addr of str that will hold converted array into X21
   MOV X22, 0 //i = 0 for enumerating every num in array
   MOV X23, 0 //index = 0 for enumerating every byte offset for WRITING TO concat_array_outstr
   MOV X24, 32 //ascii code for blank space

   LDR X0, [X19, X22] //num = array[i]
   outer_loop: BL itoascii //run itoascii on num. Now X0 holds addr of buffer that holds that num as a str
   MOV X25, 0 //j = 0 for enumerating every char in buffer
   LDRB W26, [X0, X25] //char_val = buffer[j]
   inner_loop: STRB W26, [X21, X23] //concat_array_outstr[index] = char_val = buffer[j]
   ADD X25, X25, 1 //j += 1
   ADD X23, X23, 1 //index += 1
   LDRB W26, [X0, X25] //char_val = buffer[j]
   CBNZ X26, inner_loop //restart inner loop if NOT a null terminator
   
   //otherwise we have reached a null terminator. Save a " " instead of that null terminator to concat_array_outstr
   STRB W24, [X21, X23] //concat_array_outstr[index] = " "
   ADD X23, X23, 1 //index += 1 to account for the space

   //Now we decide whether or not to restart the outer loop
   ADD X22, X22, 8 //TECHNICALLY i += 8 BUT rlly i += 1 since every quad is 8 bytes
   LDR X0, [X19, X22] //num = array[i]
   CMP X22, X20 //compare i to length of array (technically i*8 to arrlength*8)
   B.LT outer_loop //restart outer_loop with X0 = num input for itoascii IF i is less than the length of the array

   //getting here means we have finished the outer loop. So Store a null terminator to the end of the str
   MOV X27, 0 //for null terminator
   STRB W27, [X21, X23] //store null terminator to end of concat_array_outstr
   MOV X0, X21 //move addr of concat_array_outstr to X0 for return value

   //restore x19-x27
   LDR X19, [SP, 8]
   LDR X20, [SP, 16]
   LDR X21, [SP, 24]
   LDR X22, [SP, 32]
   LDR X23, [SP, 40]
   LDR X24, [SP, 48]
   LDR X25, [SP, 56]
   LDR X26, [SP, 64]
   LDR X27, [SP, 72]
   LDR X30, [SP, 0]//place return addr back into X30
   ADD SP, SP, 80 //deallocate stack space
   RET //return


.data
    /* Put the converted string into concat_array_outstrr,
       and return the address of concat_array_outstr */
    concat_array_outstr:  .fill 1024, 1, 0

