.MODEL SMALL
.STACK 100H

.DATA
    ; Features 1 & 2: Interface and Course List Initialization [cite: 1011, 149]
    WELCOME_MSG DB 0DH, 0AH, '--- COURSE REGISTRATION SYSTEM ---$'
    MENU_MSG1   DB 0DH, 0AH, '1. Register$'
    MENU_MSG2   DB 0DH, 0AH, '2. Drop$'
    MENU_MSG3   DB 0DH, 0AH, '3. View$'
    MENU_MSG4   DB 0DH, 0AH, '4. Exit$'
    MENU_MSG5   DB 0DH, 0AH, 'What option do you choose? : $'
    
    ; NEW Strings for Registration Menu
    HEADER_MSG      DB 0DH, 0AH, 0DH, 0AH, 'ID|COURSE|CREDIT$'
    ROW_SPACING     DB '     $'             ; Spacing between columns
    LIMIT_SHOW_MSG  DB 0DH, 0AH, 0DH, 0AH, 'CREDIT_LIMIT: $'
    TAKEN_MSG       DB 0DH, 0AH, 'CREDIT_TAKEN: $'
    NEW_LINE        DB 0DH, 0AH, '$'

    PROMPT_ID   DB 0DH, 0AH, 'Enter Course ID (0-4): $'
    LIMIT_MSG   DB 0DH, 0AH, 'Error: Credit Limit Exceeded (Max 9)!$'
    TOTAL_MSG   DB 0DH, 0AH, 'Total Credits: $'
    SUCCESS_MSG DB 0DH, 0AH, 'Operation Successful!$'
    CRS_TAKEN_MSG  DB 0DH, 0AH, 'DUPLICATE COURSE!$'
    ; Data Structures 
    COURSE_LIST  DB 'A', 'B', 'C', 'D', 'E' ; Fixed course codes
    CREDITS_LIST DB 3, 2, 4, 3, 2           ; Corresponding credit hours
    ENROLLED     DB 0, 0, 0, 0, 0           ; Array: 1 if enrolled, 0 otherwise
    TOTAL_CREDITS DB 0
    MAX_CREDITS   DB 9

.CODE
; Feature 1: Main Interface Logic [cite: 413, 799]
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

START_MENU:
    LEA DX, WELCOME_MSG
    CALL PRINT_STRING
    LEA DX, MENU_MSG1
    CALL PRINT_STRING
    LEA DX, MENU_MSG2
    CALL PRINT_STRING
    LEA DX, MENU_MSG3
    CALL PRINT_STRING
    LEA DX, MENU_MSG4
    CALL PRINT_STRING
    LEA DX, MENU_MSG5
    CALL PRINT_STRING

    ; Single Character Input for Menu [cite: 138, 141]
    MOV AH, 1
    INT 21H
    SUB AL, 30H ; Convert ASCII to digit [cite: 144]

    CMP AL, 1
    JE REGISTER_FLOW
    CMP AL, 2
    JE DROP_FLOW
    CMP AL, 3
    JE VIEW_FLOW
    CMP AL, 4
    JE EXIT_PROG
    JMP START_MENU

REGISTER_FLOW:
    CALL ENROLL_COURSE
    JMP START_MENU

DROP_FLOW:
    CALL DROP_COURSE
    JMP START_MENU

VIEW_FLOW:
    CALL CALC_TOTAL
    JMP START_MENU

EXIT_PROG:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; --- NEW PROCEDURE: REGISTRATION_MENU ---
REGISTRATION_MENU PROC
    ; 1. Print Header [cite: 122]
    LEA DX, HEADER_MSG
    CALL PRINT_STRING
    LEA DX, NEW_LINE
    CALL PRINT_STRING

    ; 2. Initialize Loop Counter (using CX would be easier for LOOP instruction, 
    ;    but we need an index for arrays, so we use BX as index) [cite: 748, 752]
    MOV CX, 5      ; Loop 5 times (0 to 4)
    MOV BX, 0      ; Array Index Start at 0

    SHOW_COURSES_LOOP:
    ; A. Print ID (Index is in BX)
    MOV DL, BL
    ADD DL, 30H    ; Convert Index to ASCII [cite: 601]
    MOV AH, 2
    INT 21H

    ; B. Print Spacing
    LEA DX, ROW_SPACING
    CALL PRINT_STRING

    ; C. Print Course Code from Array [cite: 752]
    MOV DL, COURSE_LIST[BX]
    MOV AH, 2
    INT 21H

    ; D. Print Spacing
    LEA DX, ROW_SPACING
    CALL PRINT_STRING

    ; E. Print Credit from Array
    MOV DL, CREDITS_LIST[BX]
    ADD DL, 30H    ; Convert Credit number to ASCII
    MOV AH, 2
    INT 21H

    ; F. New Line
    LEA DX, NEW_LINE
    CALL PRINT_STRING

    ; Increment Index and Loop
    INC BX
    LOOP SHOW_COURSES_LOOP  ; Decrements CX, Jumps if CX != 0 [cite: 614]

    ; 3. Show Credit Stats
    ; Show Limit
    LEA DX, LIMIT_SHOW_MSG
    CALL PRINT_STRING
    MOV DL, MAX_CREDITS
    ADD DL, 30H
    MOV AH, 2
    INT 21H

    ; Show Taken
    LEA DX, TAKEN_MSG
    CALL PRINT_STRING
    MOV DL, TOTAL_CREDITS
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    
    ; Add a final newline for spacing
    LEA DX, NEW_LINE
    CALL PRINT_STRING

    RET
REGISTRATION_MENU ENDP

; Feature 3: Course Enrollment
ENROLL_COURSE PROC
    ; *** CALL THE NEW MENU HERE ***
    CALL REGISTRATION_MENU

    LEA DX, PROMPT_ID
    CALL PRINT_STRING
    MOV AH, 1
    INT 21H
    SUB AL, 30H
    MOV BL, AL
    MOV BH, 0

    ; Feature 4: Credit Limit Validation [cite: 80, 440]
    CMP ENROLLED[BX], 1
    JE SHOW_TAKEN_MSG
    
    MOV AL, TOTAL_CREDITS
    ADD AL, CREDITS_LIST[BX]
    CMP AL, MAX_CREDITS
    JG OVER_LIMIT
    
    
    MOV ENROLLED[BX], 1 ; Mark as enrolled
    MOV TOTAL_CREDITS, AL
    LEA DX, SUCCESS_MSG
    JMP NEX
    SHOW_TAKEN_MSG:
    LEA DX, CRS_TAKEN_MSG
    NEX:
    CALL PRINT_STRING
    RET

OVER_LIMIT:
    LEA DX, LIMIT_MSG
    CALL PRINT_STRING
    RET
ENROLL_COURSE ENDP

; Feature 5: Course Drop Option [cite: 83]
DROP_COURSE PROC
    LEA DX, PROMPT_ID
    CALL PRINT_STRING
    MOV AH, 1
    INT 21H
    SUB AL, 30H
    MOV BL, AL
    MOV BH, 0

    CMP ENROLLED[BX], 1
    JNE NOT_FOUND
    
    MOV ENROLLED[BX], 0 ; Unmark enrollment
    MOV AL, CREDITS_LIST[BX]
    SUB TOTAL_CREDITS, AL ; Update total [cite: 80]
    LEA DX, SUCCESS_MSG
    CALL PRINT_STRING
    RET

NOT_FOUND:
    RET
DROP_COURSE ENDP

; Feature 6: Total Credit Calculation & Display [cite: 146]
CALC_TOTAL PROC
    LEA DX, TOTAL_MSG
    CALL PRINT_STRING
    
    MOV DL, TOTAL_CREDITS
    ADD DL, 30H ; Convert to ASCII [cite: 147]
    MOV AH, 2
    INT 21H
    RET
CALC_TOTAL ENDP

; Procedure for String Output [cite: 138, 149]
PRINT_STRING PROC
    MOV AH, 9
    INT 21H
    RET
PRINT_STRING ENDP

END MAIN