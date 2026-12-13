* SPDX-License-Identifier: GPL-3.0-or-later
* Copyright (C) 2026 Robert Tiismus

* ======================================================
*  Project:     line
*  Description: HP28S line drawing primitive
*		%x1 %y1 %x2 %y2 ->
*  Platform:    HP28S calculator
*  Language:    SysRPL / Saturn Assembly
* ======================================================

ASSEMBLE
SSIZEERR	EQU	#203
LCD_SLAVE	EQU	#FF840	Starting address of the slave controller screen buffer
LCD_MASTER	EQU	#FFC00	Starting address of the master controller screen buffer
X_MAX		EQU	136	Max value for the screen x coordinate
Y_MAX		EQU	31	Max value of the screen y coordinate
LCD_SPLIT	EQU	68	Slave/Master controller split x value
SwapMainDir	EQU	0	Flag to indicate main update direction (Horizontal/Vertical)

ClearFlags MACRO
	ST=0	SwapMainDir
	A=0	S
	C=0	S
	ENDM

SetRevXDir MACRO
	A=A+1	S
	ENDM

SetRevYDir MACRO
	C=C+1	S
	ENDM

SwapRevXYDir MACRO
	ACEX	S
	ENDM

?RevXDir MACRO	( Address to jump )
	?A#0	S
	GOYES	$1
	ENDM

?RevYDir MACRO	( Address to jump )
	?C#0	S
	GOYES	$1
	ENDM
RPL
::
  0LASTOWDOB!

  DEPTH FOUR #< case :: SETSTACKERR ERRORSTO ERRJMP ;
  FIVE ONE_DO (DO)
    INDEX@ PICK
    TYPEREAL? NOTcase :: SETTYPEERR ERRORSTO ERRJMP ;
  LOOP

  ( Rounding and converting to BINT )
  FOUR ZERO_DO (DO)
    4PICK % .5 %+ %IP COERCE
  LOOP

  CODE
	GOSBVL	=POP2#
	R2=A.F	A	R2.A = x2
	R3=C.F	A	R3.A = y2
	GOSBVL	=POP2#
	R0=A.F	A	R0.A = x1
	R1=C.F	A	R1.A = y1

*    Check boundaries
	LC(5)	X_MAX
	A=R0.F	A
	?A>C	A
	GOYES	SZEERR
	A=R2.F	A
	?A>C	A
	GOYES	SZEERR
	LC(5)	Y_MAX
	A=R1.F	A
	?A>C	A
	GOYES	SZEERR
	A=R3.F	A
	?A<=C	A
	GOYES	+

SZEERR	LC(5)	SSIZEERR
	GOVLNG	=ErrjmpC

+	GOSBVL	=SAVPTR

	ClearFlags

	A=R0.F	A
	C=R2.F	A
	C=C-A	A
	GONC	+

	SetRevXDir
	C=-C	A

+	D=C	A	D.A = |dx|

	A=R1.F	A
	C=R3.F	A
	C=C-A	A
	GONC	+

	SetRevYDir
	C=-C	A

+	B=C	A	B.A = |dy|

	?C<=D	A
	GOYES	+

	ST=1	SwapMainDir
	CDEX	A
	B=C	A

***** Swap x1<->y1 and x2<->y2
	C=R0.F	A
	CR1EX.F	A
	R0=C.F	A
	C=R2.F	A
	CR3EX.F	A
	R2=C.F	A

	SwapRevXYDir

***** Calculate Bresenham Delta, 2*dx and 2*dy
+	B=B+B	A	B.A = 2*dy
	A=B	A
	R3=A.F	A	R3.A = 2*dy
	C=D	A
	C=A-C	A
	R4=C.F	A	R4.A = d

	C=D	A	D.A = Iteration counter
	C=C+C	A
	R2=C.F	A	R2.A = 2*dx

--	
**** Plot the pixel ****************************
	A=R0.F	A
	C=R1.F	A

	?ST=0	SwapMainDir
	GOYES	+
	ACEX	A
	
+	B=C	A

	LC(5)	LCD_SPLIT	Choose the controller, slave/master
	?A<C	A
	GOYES	+

	A=A-C	A
	LC(5)	LCD_MASTER
	GOTO	++

+	LC(5)	LCD_SLAVE

++	A=A+A	A
	A=A+A	A
	A=A+A	A
	A=A+C	A

	C=B	A
	CSRB.F	A
	CSRB.F	A
	A=A+C	A
	D0=A

	A=DAT0	1	A.P = current nibble value
	LCHEX	3
	B=B&C	P	B.P = y % 4

****  Calculate the bitmask for pixel
	LCHEX	84210
-	CSR	A
	B=B-1	P
	GONC	-

	A=A!C	P
	DAT0=A	1	Display the pixel

**** Calculate the coordinates of the next pixel
	C=R0.F	A	C.A = x
	C=C-1	A
	?RevXDir +
	C=C+CON	A,2
+	R0=C.F	A	Update x

	A=R4.F	A	Calculate next d and y
	C=R3.F	A
	C=C+A	A	d += 2*dy
	?ABIT=1	15
	GOYES	++	Skip if d < 0

	A=R2.F	A
	C=C-A	A	d -= 2*dx

	A=R1.F	A
	A=A-1	A
	?RevYDir +

	A=A+CON	A,2

+	R1=A.F	A	Update y

++	R4=C.F	A	Update d

	D=D-1	A
	GOC	+
	GOTO	--
+
	GOVLNG	=GETPTRLOOP
  ENDCODE

  4DROP
;
