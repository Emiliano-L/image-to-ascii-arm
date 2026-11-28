
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
@ Original author: Gordon Griesel
@ Date:            Fall 2024
@ Purpose:         Open and read a file
@                  If a valid PPM file, display image information.
@
@ Usage: ./lab8            <---- will default to filename stored in fname:
@        ./lab8 some.ppm   <---- will process some.ppm file
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
@   Registers: 
@       r0: function argument and return value
@       r1: 
@       r2: 
@       r3: 
@       r4: argc - number of command-line arguments (temporary)
@       r5: fd for file
@       r6: address of string of characters read from file
@       r7: reserved for svc
@       r8:
@       r9:
@      r10: 
@      r11: FP - frame pointer, if needed 
@      r12: 
@      r13: SP - stack pointer
@      r14: LR - link register
@      r15: PC - program counter
@
@ notes:
@      end-of-file status is stored in a data variable named eof_flag.
@
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
@   .include "./files/write.s"
@   Outputs a null terminated string to stdout
@
@   r0  -   output str address
@   r1  -   search address
@   r2  -   tmp search bit
@   r3  -   str length
@
@   labels:
@       1: Length loop
@       2: Output syscall
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
.macro swrite outstr
                            @ Find length of string
    ldr   r0, =\outstr      @ load outstring address
    mov   r1, r0            @ copy address for len calc later
1:
    ldrb  r2, [r1]          @ load first char
    cmp   r2, #0            @ check to see if we have a null char 
    beq   2f                @ branch to label 2 forward
                            @ branch if null terminator
    add   r1, #1            @ Increment search address 
    b     1b                @ branch to label 1 backwards (beginning of loop)
2:
    sub   r3, r1, r0        @ calculate string length. Subtract left address
                            @ from right address.
    mov   r7, #4            @ 4 = write. Setup write syscall
    mov   r0, #1            @ 1 = stdout 
    ldr   r1, =\outstr      @ outstr address of string to be displayed
    mov   r2, r3            @ load length
    svc   0                 @ system call
.endm
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
@ write the string at an address. addr can be passed in as a register.
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
.macro swrite_address addr
                            @ Find length of string
    mov   r0, \addr           @ load outstring address
    mov   r1, r0            @ copy address for len calc later
1:
    ldrb  r2, [r1]          @ load first char
    cmp   r2, #0            @ check to see if we have a null char 
    beq   2f                @ branch to label 2 forward
                            @ branch if null terminator
    add   r1, #1            @ Increment search address 
    b     1b                @ branch to label 1 backwards (beginning of loop)
2:
    sub   r3, r1, r0        @ calculate string length. Subtract left address
                            @ from right address.
    mov   r7, #4            @ 4 = write. Setup write syscall
    mov   r0, #1            @ 1 = stdout 
    mov   r1, \addr           @ outstr address of string to be displayed
    mov   r2, r3            @ load length
    svc   0                 @ system call
.endm
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
.macro newline
    mov     r7, #4          @ 4 = write
    mov     r0, #1          @ 1 = stdout
    ldr     r1, =nline      @
    mov     r2, #1          @ load length of write to r2
    svc     0
.endm
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@
@ Program starts here
@
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

.equ    O_RDONLY, 0x0

.global _start

_start:
							@ check for command-line argument
	ldr r4, [sp]			@ load number of command-line arguments
	cmp r4, #1				@ is there more than one?
	beq go					@ no. use the default file name (fname:)
							@ get the second command-line argument
	ldr r5, [sp, #8]		@ here is the address of it.
    swrite_address r5       @ display the string
    newline
    mov r0, r5
    ldr r7, =arg1           @ Address of `arg1`
	b counter
go:
                            @ open a file 
    ldr     r0, =fname      @ file name
    ldr r7, =arg1           @ Address of `arg1`
counter:
    mov r6, #0
copy_file_name:
    ldrb r3, [r0, r6]       @ Load byte from file name and post-increment pointer
    strb r3, [r7, r6]       @ Store byte in `arg1` and post-increment pointer
    add r6, r6, #1
    cmp r3, #0              @ Check for null terminator
    bne copy_file_name      @ Continue copying until null terminator
got_name:
    mov     r1, #O_RDONLY   @ mode = readonly
    mov     r2, #0          @ not needed for read only
    mov     r7, #5          @ 5 = open syscall
    svc     0               @ 
    mov     r5, r0          @ move fd to store for use later

                            @ read 1st character
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    ldrb    r0, [r1]        @ get byte from read buffer
    cmp     r0, #'P'        @ check for 'P'
    bne     not_ppm         @
@ ------------- checking for 3 now ------------------
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    ldrb    r0, [r1]        @ get byte from read buffer
    cmp r0, #'3'            @ check for 'P'
    bne     not_ppm         @
    swrite  mess4
@ ------------- getting the width -------------------
    swrite wid                  
    bl parse                @ look for width
    ldr r0, =string
    bl atoi                 @ want the number to use it to multiply later
    mov r8, r0              @ saving the number we got  
    swrite string           @ writing width
    newline
@ ------------- getting the height --------------------   
    swrite hgt
    bl parse                @ look for height
    ldr r0, =string
    bl atoi                 @ want the number to use it to multiply later
    mov r9, r0              @ saving the number we got  
    swrite string           @writing the height
    newline
@ ------------- getting the color ----------------------
    swrite col
    bl parse                @ look for color
    swrite string           @ writing color
    newline
@ ------------- finding the image size -------------------
    swrite size
    mul r0, r8, r9          @ multiplying the width and height to get the size
    ldr r1, =printsize
    bl itoa                 @ need to make it a string in order to print it out
    swrite printsize
@ ------------ displaying rectangle with width and height of image ----------------
                            @ have to write nested loop
    mov r12, #0              @ counter for height
@ ------------ display one line loop --------------------------
boop:
    cmp r12, r9
    beq displayPic
    add r12 , r12, #1
    newline
    push {r12}
    mov r4, #0             @ second counter for length of rectnagle
booper:
      
    cmp r4, r8              @ check if counter equal length
    beq boope                @ if equal restart the loop 
    push {r4}                        @ want to parse three times in order to get the three numbers which form a pixel
    mov r12, #0             @ counter for the value of the color
@ ------------- getting first number ---------------------------- 
    bl parse                @ got the first number must convert
    ldr r0, =string
    bl atoi                 @ got the number and turned it into an int
    add r12, r12, r0        @ now adding the number into the counter
@ ------------- getting second number ----------------------------      
    bl parse                @ got the first number must convert
    ldr r0, =string
    bl atoi                 @ got the number and turned it into an int
    add r12, r12, r0        @ now adding the number into the counter
@ ------------- getting third number ----------------------------      
    bl parse                @ got the first number must convert
    ldr r0, =string
    bl atoi                 @ got the number and turned it into an int
    add r12, r12, r0        @ now adding the number into the counter
@ -------------- all the numbers have now been added into counter -------------------------
                            @ want to now find what the value actually is and compare it
    
    mov r12, r12, lsr #7     @ result should now be something between 0 and 5
 
    ldr r1, =palette
    add r1, r1, r12
    ldrb r2, [r1]
 
    pop {r4}
    @swrite r2             @ printing the color
    mov r12, #0
doagain:
    add r12, r12, #1
    mov r7, #4          @ Syscall number for write (for ARM Linux)
    mov r0, #1          @ File descriptor 1 (stdout)
    mov r1, r1          @ Move the character to r1 to be written
    mov r2, #1          @ Number of bytes to write (1 byte for 1 character)
    svc 0               @ Make the syscall to print the character
    cmp r12, #1
    beq doagain

    add r4, r4, #1          @ incriment the counter
    b booper                @ if not keep printing
    

@ ------------- end of program ---------------------------
    b end_of_program        @ end program
                            @ program for info only
boope:
    pop {r12}
    b boop

foundp6:
    swrite fou6
@ ------------- getting the width -------------------
    swrite wid                  
    bl parse                @ look for width
    ldr r0, =string
    bl atoi                 @ want the number to use it to multiply later
    mov r8, r0              @ saving the number we got  
    swrite string           @ writing width
    newline
@ ------------- getting the height --------------------   
    swrite hgt
    bl parse                @ look for height
    ldr r0, =string
    bl atoi                 @ want the number to use it to multiply later
    mov r9, r0              @ saving the number we got  
    swrite string           @writing the height
    newline
@ ------------- getting the color ----------------------
    swrite col
    bl parse                @ look for color
    swrite string           @ writing color
    newline
@ ------------- finding the image size -------------------
    swrite size
    mul r0, r8, r9          @ multiplying the width and height to get the size
    ldr r1, =printsize
    bl itoa                 @ need to make it a string in order to print it out
    swrite printsize
    newline
    
readagain:
    mov     r3, #0         @ counter for height
height_count:
    cmp     r3, r9         @ compare to see if equal
    beq     displayPic  @ go to end if equal
    newline
    add     r3, r3, #1    @incriment
    mov     r11, #0         @lenght counter 
printagain:
@ ------------- want to read 3 numbers, adding each every time to a counter --------------------
    mov     r12, #0         @ counter for color value
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    ldrb    r0, [r1]        @ getting the number 
    add     r12, r12, r0
    
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    ldrb    r0, [r1]        @ getting the number 
    add     r12, r12, r0

    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    ldrb    r0, [r1]        @ getting the number 
    add     r12, r12, r0
@ -------------------- done reading the three values ------------------------------- 
    mov r12, r12, lsr #7     @ result should now be something between 0 and 5
 
    ldr r1, =palette
    add r1, r1, r12
    ldrb r2, [r1]
    mov r12, #0
doagainn:
    add r12, r12, #1
    mov r7, #4          @ Syscall number for write (for ARM Linux)
    mov r0, #1          @ File descriptor 1 (stdout)
    mov r1, r1          @ Move the character to r1 to be written
    mov r2, #1          @ Number of bytes to write (1 byte for 1 character)
    svc 0               @ Make the syscall to print the character
    cmp r12, #1
    beq doagainn    

    add r11, r11, #1
    cmp r11, r8         @ comparing lenght counter to length
    beq height_count    @ if equal, lenght is done for that row go to next row
    b printagain      @ if falls through then lenght is not done yet

main_loop:
                            @ nested loops through colors

    bl parse
    swrite string           @ display the string
    newline

                            @ check for eof
    ldr r1, =eof_flag       @ get address of eof variable
    ldr r2, [r1]            @ get the value at the address
    cmp r2, #1              @ 1 == end of file
    beq end_of_program
    b main_loop
@-----------------------------------------------------------------------------
@ function
@-----------------------------------------------------------------------------
parse:
    push { lr }                 @ save return address
    ldr r6, =string             @ address of string for input
    bl read_past_whitespace     @
    bl read_until_whitespace    @
    pop { lr }                  @
    bx lr                       @

@-----------------------------------------------------------------------------
@ function
@-----------------------------------------------------------------------------
read_until_whitespace:
                            @ this is a function
                            @ read 1 character at a time
                            @ concatenate each character to a string at r6
                            @ r6 contains address of string
ruw:
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    cmp r0, #0              @ check for eof
    beq eof1                @ if eof, treat as a whitespace
    ldrb    r4, [r1]        @ load char into r4
    cmp     r4, #35         @ checking for #
    beq      read_until_newline
    cmp     r4, #32         @ space?
    beq     whitesp
    cmp     r4, #9          @ tab?
    beq     whitesp
    cmp     r4, #10         @ newline?
    beq     whitesp
    cmp     r4, #13         @ carriage return?
    beq     whitesp
                            @ not a white space
    str     r4, [r6]        @ concatenate 1 char to string
    add     r6, r6, #1
    b       ruw
eof1:
                            @ set eof flag in data variable
    ldr r1, =eof_flag       @ get address of variable
    mov r0, #1
    str r0, [r1]            @ store a 1 - true
                            @ fall through
whitesp:
    mov r10, #0             @ move null to
    str r10, [r6]           @ store the null terminator to the string
    bx lr

@-----------------------------------------------------------------------------
@ function
@-----------------------------------------------------------------------------
read_past_whitespace:
                            @ this is a function
                            @ read 1 character at a time
                            @ store the first non-whitespace in r0
                            @ then return
rpw:
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0               @
    cmp r0, #0              @ check for eof
    beq eof2                @ if eof, treat as no character

                            @ is this character a non-white space?
    ldrb    r4, [r1]        @ load char into r4
    cmp     r4, #35         @ checking for #
    beq      read_until_newline2
    cmp     r4, #32         @ space?
    beq     rpw             @
    cmp     r4, #9          @ tab?
    beq     rpw             @
    cmp     r4, #10         @ newline?
    beq     rpw             @
    cmp     r4, #13         @ carriage return?
    beq     rpw             @
    @ldr     r6, =string    @ address of string for input
                            @ found a non whitespace
                            @ save and return
    ldr     r10, [r1]       @ get char
    str     r10, [r6]       @ put the char in string
    add     r6, r6, #1      @ increment string address
    b rpw_done
eof2:
                            @ set eof flag in data variable
    ldr r1, =eof_flag       @ get address of variable
    mov r0, #1
    str r0, [r1]            @ store a 1 - true
                            @ fall through
rpw_done:
    bx lr                   @
@--------------------------------------------------------------------------
@function
@--------------------------------------------------------------------------
read_until_newline:
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    cmp r0, #0              @ check for eof
    beq eof1                @ if eof, treat as a whitespace
                            @ is this character a white space?
    ldrb    r4, [r1]        @ load char into r4
    cmp     r4, #10         @ newline?
    beq     read_until_whitespace          @if equal to newline go back to where it was called
    @want to keep reading until newline is found and we go back to where it was called
    b read_until_newline

read_until_newline2:
    mov     r7, #3          @ 3 = read
    mov     r0, r5          @ r5 = fd of open file
    ldr     r1, =readbuf    @ read buffer
    mov     r2, #1          @ length is 1 character
    svc     0 
    cmp r0, #0              @ check for eof
    beq eof1                @ if eof, treat as a whitespace
                            @ is this character a white space?
    ldrb    r4, [r1]        @ load char into r4
    cmp     r4, #10         @ newline?
    beq     read_past_whitespace        @if equal to newline go back to where it was called
    @want to keep reading until newline is found and we go back to where it was called
    b read_until_newline2
@-----------------------------------------------------------------------------
@ function
@-----------------------------------------------------------------------------
show_register_value:
    push { lr }         @
    mov r0, r0          @ setup itoa to display the number in register r0
    ldr r1, =outbuf     @
    mov r2, #0          @ store zero
    str r2, [r1]        @ fill buffer with zeros
    str r2, [r1, #4]    @
    str r2, [r1, #8]    @
    bl itoa             @
    swrite outbuf       @
    pop { lr }          @
    bx lr               @


displayPic:
     mov r7, #2           @ for sys call
    swi 0                @ a system call
    cmp r0, #0
    beq child1               @ f after label means its going to fork
   @ mov r7, #4           @ do a write
   @ mov r0, #1           @ standard out stdout
  @  ldr r1, =parent
  @  mov r2, #16
  @  swi 0
   @ b end_of_program
                         @ fork makes two processess
child1:                       @ forked into the child statement
   @ mov r7, #4
   @ mov r0, #1
    ldr r1, =child
   @ mov r2, #14
   @ swi 0

execve:                    @ a lavel that can be called like a function
    mov r7, #11             @execve sys call
    ldr r0, =pathname       @program to execute
    ldr r1, =args            @ command-line arguments arrays
    ldr r2, =envs
   @ move r2, #0            @ store a zero
    @eor r2, r2              @ zero-out a register
    swi 0    

    b end_of_program
    
not_ppm:
    cmp r0, #'6'
    beq foundp6
    swrite mess3
    newline


end_of_program:
							@ close file 
    mov     r7, #6			@ 6 = close syscall
    mov     r0, r5			@ file descriptor
    svc     0				@ 
    @ setup exit 
    newline

very_end:
    mov     r7, #1          @ 1 = exit 
    mov     r0, #0          @ 0 = no error 
    svc     0 


.data
                    @ the default file-name
fname:    .asciz    "csub.ppm"
                    @ some messages to use if you need them
                    @ you may delete these messages, and make your own
                    @ these were used during the original program development


child:    .asciz "I'm the child \n"
parent:   .asciz "I'm the parent\n"
pathname: .asciz "/usr/bin/display"
@arg1:     .asciz "cat.jpg"
arg1:     .fill 256
env1:     .asciz "DISPLAY=:0"
env2:     .asciz "XDG_SESSION_CLASS=user"
env3:     .asciz ""
env4:     .asciz ""
args:     .word  pathname
          .word  arg1
          .word  0
envs:     .word  env1
          .word  0

mess1:    .asciz    "char\n"
mess2:    .asciz    "whitespace\n"
mess3:    .asciz    "Not a P3 file. Ending.\n"
mess4:    .asciz    "Found a P3 image file.\n"
mess5:    .asciz    "get 3 values...\n"
mess6:    .asciz    "out of loops.\n"
mess7:    .asciz    "end-of-pic.  \n"
mess8:    .asciz    "end-of-row.  \n"
mess9:    .asciz    "r8 is not 2! \n"
read1:    .asciz    "reading file...\n"
read2:    .asciz    "returned from read.\n"
wid:      .asciz    "Width: "
hgt:      .asciz    "Height: "
col:      .asciz    "Max color value: "
size:     .asciz    "Image size in pixels: "
star:     .asciz    "*"
at:       .asciz    "@"
hash:     .asciz    "#"
fou6:    .asciz    "Found a P6 image file.\n"
palette:  .asciz    " .:o#@"

                    @ data below is more useful or required 
nline:    .asciz    "\n"
outbuf:   .fill     256
string:   .fill     256
readbuf:  .fill     256
eof_flag: .word     0
printsize: .fill    256
printpal:  .fill    256

