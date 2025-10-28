
/*  
    Name: Samara Vassell
    Pledge: I pledge my honor that I have abided by the Stevens Honor System - Samara Vassell
 */

.global itoascii

itoascii:
   /* We assume X0 holds the QUAD value of the number
   need to divide the number by 10 (to get a digit)
   First need to figure out how many digits there are
   */
   SUB SP, SP, 8 //allocate stack space
   STR X30, [SP, 0] //place return addr on stack
   //Part 1: Counting number of digits
   MOV X1, 0 //n = num_dig = 0
   MOV X3, 10 //number to divide by
   MOV X4, 1 //number we will use for modulo in part 2
   UDIV X2, X0, X3 // number = number // 10
   CBZ X2, done //branch if we've reached the end of the number

   loop: ADD X1, X1, 1 //n += 1
   UDIV X2, X2, X3 // number = number // 10
   MUL X4, X4, X3 // modulo divisor = prev_val * 10
   CBNZ X2, loop //restart loop if it cannot be divided by 10 ==> means we are on the last digit

   done: ADD X1, X1, 1 //num_digit += 1 for last number
   MOV X2, X0 //moves num to convert to X2
   ADR X0, buffer //place addr of buffer into X0
   MOV X7, 0 //i = offset = 0

   //Part 2: converting each digit to a character
   /* Now X0 holds the addr of the buffer
   X1 holds the number of digits in that number
   X2 holds the number to convert
   X3 holds 10 and will be used to decrement X4
   X4 holds divisor to get each digit --> starts at 10^(x1)
   X7 holds offset that we compare to X1 every time we run the loop
   its also used to store bytes in memory
   */
   /* Thought process: since i cannot do modulo i have make the divisor 10^n where n = number of digits left to look at
   in every pass I then need to somehow get rid of the number i previously examined.
   So if get dig = number // 10^n
   must then do number = number - dig * 10^n to get rid of that digit
   */
   loop2: UDIV X5, X2, X4 //digit = number // 10^(x1)
   ADD X6, X5, 48 //char(digit)
   STRB W6, [X0, X7] //buffer[i] = char(digit)
   MUL X5, X5, X4 //dig * 10^n
   SUB X2, X2, X5 //number -= dig * 10^n
   ADD X7, X7, 1 //i += 1
   UDIV X4, X4, X3 // divisor = 10^(n-1)
   CMP X7, X1 //compare i to num_digits n
   B.NE loop2 //go to top of loop if theyre not equal

   //Now we need to save null terminator into buffer with offset X7
   MOV X8, 0 //null terminator value
   STRB W8, [X0, X7] //store null terminator into buffer

   //value in X0 = addr of buffer in memory as necessary

   LDR X30, [SP, 0]//place return addr back into X30
   ADD SP, SP, 8 //deallocate stack space
   RET //return 



.data
    /* Put the converted string into buffer,
       and return the address of buffer */
    buffer: .fill 128, 1, 0


