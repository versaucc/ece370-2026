;***********************************************************
;*	This is the skeleton file for Lab 3 of ECE 370
;*
;*	 Author: Oliver Grenon
;*	   Date: 01/27/2026
;***********************************************************

.include "m32U4def.inc"			; Include definition file

;***********************************************************
;*	Internal Register Definitions and Constants
;***********************************************************
.def	mpr = r16				; Multipurpose register is required for LCD Driver
.def	loop_cnt = r17

.equ	bitfour = 4
.equ	bitfive = 5
.equ	bitseven = 7
;***********************************************************
;*	Start of Code Segment
;***********************************************************
.cseg							; Beginning of code segment

;***********************************************************
;*	Interrupt Vectors
;***********************************************************
.org	$0000					; Beginning of IVs
		rjmp INIT				; Reset interrupt

.org	$0056					; End of Interrupt Vectors

;***********************************************************
;*	Program Initialization
;***********************************************************
INIT:							; The initialization routine
		; Initialize Stack Pointer

		ldi		mpr, low(RAMEND)
		out		SPL, mpr		; Load SPL with low byte of RAMEND
		ldi		mpr, high(RAMEND)
		out		SPH, mpr		; Load SPH with high byte of RAMEND

		ldi		mpr, $00		; Set Port D Data Direction Register !
		out		DDRD, mpr		; for input
		ldi		mpr, $FF		; Initialize Port D Data Register !
		out		PORTD, mpr		; so all Port D inputs are Tri-State

		; Initialize LCD Display

		rcall LCDInit					; Initialize LCD 
		;rcall LCDClr




		; NOTE that there is no RET or RJMP from INIT,
		; this is because the next instruction executed is the
		; first instruction of the main program

;***********************************************************
;*	Main Program
;***********************************************************
MAIN:							; The Main program
		; LCDWrite note: 
		; Line 1: $0100– $010F
		; Line 2: $0110– $011F

		in mpr, PIND
		; Move strings from Program Memory to Data Memory
		
		sbrs mpr, bitfour
		rcall ClearButton

		sbrs mpr, bitfive
		rcall WriteButton
		; Z pointer to first char 

		sbrs mpr, bitseven
		rcall MarqueeScroll

		;rcall FUNC
		;dec

		; Display the strings on the LCD Display

		rjmp	MAIN			; jump back to main and create an infinite
								; while loop.  Generally, every main program is an
								; infinite while loop, never let the main program
								; just run off

;***********************************************************
;*	Functions and Subroutines
;***********************************************************

;-----------------------------------------------------------
; Func: Template function header
; Desc: Cut and paste this and fill in the info at the
;		beginning of your functions
;-----------------------------------------------------------
FUNC:							; Begin a function with a label
		; Save variables by pushing them to the stack


		ret						; End a function with RET
ClearButton: 
	rcall LCDClr
	ret

WriteButton: 
	push ZH 
	push ZL 
	push YH
	push YL
	push loop_cnt

	; Copy STRING1 to LCD line 1
	ldi ZL, low(STRING1_BEG << 1)
	ldi ZH, high(STRING1_BEG << 1)


	ldi YL, low($0100)
	ldi YH, high($0100)

	ldi loop_cnt, 16

CopyLoop1: 
	lpm		mpr, Z+
	st		Y+, mpr 
	dec		loop_cnt
	brne	CopyLoop1

	; Copy STRING2 to LCD line 2
	ldi ZL, low(STRING2_BEG << 1)
	ldi ZH, high(STRING2_BEG << 1)

	ldi YL, low($0110)
	ldi YH, high($0110)

	ldi loop_cnt, 16

CopyLoop2:
	lpm		mpr, Z+
	st		Y+, mpr
	dec		loop_cnt
	brne	CopyLoop2
	rcall LCDWrite

	; Restore registers
	pop loop_cnt
	pop YL
	pop YH
	pop ZL
	pop ZH

	ret


;***********************************************************
;* Func: MarqueeScroll
;* Desc: Scroll both LCD lines left by 1 character *** 1 char only
;***********************************************************
MarqueeScroll:
	push mpr
	push loop_cnt
	push ZH
	push ZL
	push YH
	push YL


	; line 1 ($0100–$010F)
	ldi YL, low($0100)
	ldi YH, high($0100)
	ldi ZL, low($0101)
	ldi ZH, high($0101)

	ld mpr, Y        ; save first char
	ldi loop_cnt, 15

ScrollL1:
	ld r18, Z+
	st Y+, r18
	dec loop_cnt
	brne ScrollL1

	st Y, mpr        ; wrap first char to end

	
	; line 2 ($0110–$011F)
	ldi YL, low($0110)
	ldi YH, high($0110)
	ldi ZL, low($0111)
	ldi ZH, high($0111)

	ld mpr, Y        ; save first char
	ldi loop_cnt, 15

ScrollL2:
	ld r18, Z+
	st Y+, r18
	dec loop_cnt
	brne ScrollL2

	st Y, mpr        ; wrap first char to end

	rcall LCDWrite  

	pop YL
	pop YH
	pop ZL
	pop ZH
	pop loop_cnt
	pop mpr
	ret

	; WIP: delay for scroll
ScrollDelay:
	push r17
	push r18

	ldi r17, 120        ; outer loop (adjust speed)
DelayOuter:
	ldi r18, 255
DelayInner:
	dec r18
	brne DelayInner
	dec r17

;***********************************************************
;*	Stored Program Data
;***********************************************************

;-----------------------------------------------------------
; An example of storing a string. Note the labels before and
; after the .DB directive; these can help to access the data
;-----------------------------------------------------------
STRING1_BEG:
.DB		"1234567887654321"		; Declaring data in ProgMem 
STRING1_END:

STRING2_BEG:
.DB		"abcdefghijklmnop"		; Declaring data in ProgMem 
STRING2_END:

;***********************************************************
;*	Additional Program Includes
;***********************************************************
.include "LCDDriver.asm"		; Include the LCD Driver


; Notes
; Left off stuck at moving string from program memory to data memory. 
; Note the example above. 
; * Use two pointers * 