TITLE String Primitives and Macros   (Proj6_chavezfe.asm)

; Author: Felix Chavez
; Last Modified: 08/15/2025
; OSU email address: chavezfe@oregonstate.edu
; Course number/section:   CS271 Section 401
; Project Number: 6               Due Date: 08/15/2025
; Description: This program will read in temperature measurements from a file, convert the 
;              ASCII values to numerical values, and print them out in the corrected order. 

INCLUDE Irvine32.inc

; -------------------------------------------------------------------------------------------
; Name: mGetString
;
; Displays a prompt, then get's user's keyboard input and stores it into a memory location. 
;
; Preconditions: do not use eax, ecx, esi as arguments
;
; Receives:
;   prompt = string address of a prompt to user
;   count  = the max number of characters that can be read
;
; returns: 
;   inputToMem = string address where user input is stored
; -------------------------------------------------------------------------------------------
mGetString MACRO prompt, count, inputToMem
  PUSH  ECX                  ; Preserve ECX and EDX
  PUSH  EDX

  mDisplayString  prompt     ; Call macro to display string and pass string address prompt

  MOV   EDX, inputToMem      ; Point to buffer 
  MOV   ECX, count           ; Specify max characters that can be read in 
  CALL  ReadString           ; Read string from keyboard
  CALL  CrLf

  POP   EDX
  POP   ECX  
ENDM

; -------------------------------------------------------------------------------------------
; Name: mDisplayString
;
; Displays a prompt given a string address.
;
; Receives:
;   prompt = strinng address of string to be displayed
;
; returns: None
; -------------------------------------------------------------------------------------------
mDisplayString MACRO prompt:REQ
  PUSH  EDX             ; Preserve EDX

  MOV   EDX, prompt     ; Move string address of prompt to EDX
  CALL  WriteString

  POP   EDX             ; Restore EDX
ENDM

; -------------------------------------------------------------------------------------------
; Name: mDisplayChar
;
; Prints an ASCII-formatted character given an immediate or constant. 
;
; Receives:
;   asciiVal = an immediate or constant or register 
;
; returns: None
; -------------------------------------------------------------------------------------------
mDisplayChar MACRO asciiVal:REQ
  PUSH  EAX             ; Preserve EAX

  MOV   AL, asciiVal    ; Move byte to AL 
  CALL  WriteChar

  POP   EAX             ; Restore EAX
ENDM



; Constants
TEMPS_PER_DAY        = 24                      ; Number of readings taken in a day
DELIMITER            = ','                     ; Character sperating string-formatted integer values

INVALID_HANDLE_VALUE = -1
MAX_FILE_NAME        = 100
MAX_BUFFER_SIZE      = (TEMPS_PER_DAY * 4) + 1 ; The max bytes that can be read from file, accounts 
                                               ;  for sign, up to 3 digit places, and null character.

.data
greeting	         BYTE	"Welcome to the Intern error-corrector! By Felix Chavez",13, 10, 0
description          BYTE   "This program will read a delimited file of a series of temperature values. "
                     BYTE   "The file must be ASCII-formatted. The program will then reverse the ordering "
					 BYTE   "and printout the corrected temperature ordering!", 13, 10, 13, 10, 0
promptUser           BYTE   "Enter the name of the file to be read: ", 0
correctedTitle       BYTE   "Here is the corrected temperature order!", 13, 10, 0
goodbye              BYTE   "Hope that helps resolve the issue. Goodbye!", 13, 10, 0  
fileErrorHandle      BYTE   "There was an error opening the file. Now exiting.",13, 10, 0

fileName             BYTE    MAX_FILE_NAME   DUP(?)
fileBuffer           BYTE    MAX_BUFFER_SIZE DUP(?)
tempArray            SDWORD  TEMPS_PER_DAY   DUP(?)
tempArraySize        DWORD   SIZEOF tempArray


.code
main PROC
  ;---------------------------------------------------------------------
  ; Introduce the name of the program and programmer
  ;---------------------------------------------------------------------
  mDisplayString OFFSET greeting      
  mDisplayString OFFSET description

  ;---------------------------------------------------------------------
  ; Get the name of the file from user
  ;---------------------------------------------------------------------
  mGetString OFFSET promptUser, MAX_FILE_NAME, OFFSET fileName

  ;---------------------------------------------------------------------
  ; Open file and read the temperatures into fileBuffer
  ;---------------------------------------------------------------------
  ; Open File
  MOV   EDX, OFFSET fileName         ; Move address of fileName to EDX
  CALL  OpenInputFile                ; open the file
  CMP   EAX, INVALID_HANDLE_VALUE    ; Compare EAX and INVALID_HANDLE_VALUE 
  JE    _fileError                   ; Jump to _fileError if error opening file

  ; Read from file
  MOV   EDX, OFFSET fileBuffer       ; Points to fileBuffer
  MOV   ECX, MAX_BUFFER_SIZE         ; max bytes to be read
  PUSH  EAX                          ; Preserves EAS which is holding the file handle
  CALL  ReadFromFile                 ; read the file

  ; Close the file
  POP   EAX                          ; Restore the file handle to EAX
  CALL  CloseFile                    ; close the file

  ;---------------------------------------------------------------------
  ; Parse the fileBuffer, converting ASCII temperature to numeric value.
  ;---------------------------------------------------------------------
  PUSH   OFFSET tempArray
  PUSH   OFFSET fileBuffer
  CALL   ParseTempsFromString

  ;---------------------------------------------------------------------
  ; Print the temperature values in reverse order that they were stored
  ;---------------------------------------------------------------------
  mDisplayString OFFSET correctedTitle

  PUSH   OFFSET tempArray
  PUSH   tempArraySize
  CALL   WriteTempsReverse

  ;---------------------------------------------------------------------
  ; Display Farewell message and exit program
  ;---------------------------------------------------------------------
  mDisplayString OFFSET goodbye
  JMP    _done

_fileError:
  mDisplayString OFFSET fileErrorHandle
_done:
	Invoke ExitProcess,0	; exit to operating system
main ENDP

; -----------------------------------------------------------------------------------------------------------
; Name: introduction
;
; Used to display the name of the program and programmer followed by a description of the program.
;
; Preconditions: A string address, another string address, and return address of introduction proc are in the stack
;
; Receives: 
;   [ebp+8] = String address of name of program and programmer
;   [ebp+12] = String address of program description
;
; Returns: None
; -----------------------------------------------------------------------------------------------------------
introduction PROC
  PUSH  EBP						; Store previous EBP value
  MOV   EBP, ESP                ; base pointer for stacked-parameter

  mDisplayString [EBP + 8]
  mDisplayString [EBP + 12]
  CALL  CrLf

  POP   EBP                     ; Restore EBP
  RET   8
introduction ENDP

; -----------------------------------------------------------------------------------------------------------
; Name: ParseTempsFromString
;
; Converts the string of ASCII-formatted numbers to their numeric value representations (negative and positive).
; Will then store the convertewd temperatures in an SDWORD arrar.
;
; Preconditions: A string address, an SDWORD array address, and return address of ParseTempsFromString 
;                proc are in the stack.
;
; Receives: 
;   [ebp+24] = (fileBuffer) A string address
;
; Returns: 
;   [ebp+28] = (tempArray) An SDWORD array address
; -----------------------------------------------------------------------------------------------------------
ParseTempsFromString PROC USES EAX EBX ECX EDX
  PUSH  EBP						; Store previous EBP value
  MOV   EBP, ESP                ; base pointer for stacked-parameter

  MOV   ESI, [EBP + 24]          ; Move the start address of fileBuffer into ESI
  MOV   EDI, [EBP + 28]         ; Move the start address of tempArray into EDI
  MOV   ECX, TEMPS_PER_DAY      ; Set up the loop-counter 
  CLD                           ; Clear direction flag

  ; Start loop for converting string ints to SDWORD values
_str2IntLoop:
  ; Setup ECX as accumulator, EAX to hold read integers
  PUSH  ECX                     ; Preserve ECX
  MOV   ECX, 0                  ; Clear ECX (accumulator)
  MOV   EAX, 0                  ; Clear EAX (read ints)
  LODSB                         ; Loads byte into AL

  ; Check sign
_checkSign:
  MOV   EBX, 1                  ; Mov imm 1 to EBX (used to carry sign)
  CMP   AL, 45                  ; CMP AL, with imm 45['-'] (checks if negative)
  JNE   _convertNum             ; if not negative then jump to _convertNum
  MOV   EBX, -1                 ; else if negative, Move imm -1 to EBX
  LODSB                         ; Load next BYTE

  ; Convert string to Int
_convertNum:
  SUB   AL, 48                  ; Subtract 48 ('0') from AL
  ADD   ECX, EAX                ; Add EAX (converted integer) to ECX (accumulator)
  LODSB                         ; Load next string into AL

 ; Check for delimiter
_checkDelimiter:
  CMP   AL, DELIMITER           ; Compare AL to DELIMITER 
  JE    _storeNum               ; if delimiter reached, store value
  XCHG  EAX, ECX                ; Swap contents of EAX and ECX (EAX is now accumulator and ECX is now loaded string)
  MOV   EDX, 10                 ; Move imm 10 to EDX (multiplier)
  MUL   EDX                     ; Multiply EAX by 10 to plae the digit in the correct digits place
  XCHG  EAX, ECX                ; Swap EAX and ECX (EAX is now loaded string and ECX is accumulator)
  JMP   _convertNum             ; jump to conver num 

  ; Store the value into tempArray
_storeNum:
  MOV   EAX, ECX                ; Move ECX (accumulator) into EAX to multiply     
  IMUL   EBX                    ; Signed multiplication EAX * EBX (holds sign)
  MOV   [EDI], EAX              ; Move EAX into address of EDI (stores converted int at EDI)
  ADD   EDI, 4                  ; Add imm 4 to EDI to shift to next index of SDWORD array
  POP   ECX                     ; Restore ECX value (used for loop)
  LOOP  _str2IntLoop

  POP   EBP                     ; Restore EBP
  RET   8
ParseTempsFromString ENDP


; -----------------------------------------------------------------------------------------------------------
; Name: WriteTempsReverse
;
; Prints an SDWORD integer array to the screen in reversed order that they are stored in. Integers will be 
; seperated by a CONSTANT-defined DELIMITER.
;
; Preconditions: An SDWORD array address and return address of WriteTempsReverse proc are in the stack.
;
; Receives: 
;   [ebp+16] = (tempArraySize) An SDWORD value that is the array size of tempArray.
;   [ebp+20] = (tempArray) An SDWORD array address.
;
; Returns: None
; -----------------------------------------------------------------------------------------------------------
WriteTempsReverse PROC USES EAX ECX
  PUSH  EBP						; Store previous EBP value
  MOV   EBP, ESP                ; base pointer for stacked-parameter

  ; Setup loopcounter and indexes
  MOV   ECX, [EBP + 16]         ; Move the contents of memory at the address 16 bytes after adress in EBP (tempArraySize)
  MOV   ESI, [EBP + 20]         ; Move the contents of memory at the address 20 bytes after adress in EBP (tempArray)
  ADD   ESI, ECX                ; Add ECX to ESI (tempArray first index address + tempArraySize = points at address after tempArray)
  SUB   ESI, 4                  ; Subtract imm 4 from ESI (moves the pointer from address after tempArray to the address of last index)
  MOV   ECX, TEMPS_PER_DAY      ; Move TEMPS_PER_DAY into ECX (sets up loop counter)

  _printArray:
  MOV	EAX, [ESI]              ; Move the contents of memory at the address held by ESI to EAX
  CALL	WriteInt                ; Writes signed integer to screen
  mDisplayChar DELIMITER        ; Macro that prints the delimiter to screen
  SUB   ESI, 4                  ; decrements ESI by 4 to grab next index (each element is 4 bytes as the type is DWORD and pointer is moving backwards)
  LOOP  _printArray             ; Loop for TEMPS_PER_DAY

  CALL  CrLf                    ; Display empty lines for formatting
  CALL  CrLf
  POP   EBP                     ; Restore EBP
  RET   8
WriteTempsReverse ENDP

END main