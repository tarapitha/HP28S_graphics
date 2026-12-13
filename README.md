![HP28S Screenshot](hp28s_lcd.png)

# HP28S_graphics
Graphics utilities and primitives for HP28S calculator

Currently consists of only one utility, LINE primitive 'line28'. The HP28S does not include LINE function natively.
This program is written in Saturn assembly language for improved speed and size.

Utility draws a line across the screen from (0,0) to (136,31) in about 120ms.

'LINE' expects four real numbers from the stack:
- X1
- Y1
- X2
- Y2

Allowed ranges for the coordinates are 0 &le; X &le; 136 and 0 &le; Y &le; 31

The utility checks for parameter count, for the type of the parameters and for the parameter boundaries.

For installing the line28 on your calculator, use the programs authored by **Christoph Giesselink**
from the [hpmuseum.org](https://www.hpmuseum.org/forum/attachment.php?aid=4529) document.

The following utility from the linked document will calculate the checksum of saved object on your calculator. Save it under name 'CHK' and test it by
running ```<< 'CHK' CHK >>``` , the result should be ```"1142"```:
```
CHK [1142] for HP28S Rev. 2BB
<< RCLF STD HEX 64 STWS 48 CF SWAP RCL ->STR 16 STWS
 DUP # 0h 1 ROT SIZE
 FOR j
 OVER j j SUB NUM R->B XOR RL
 NEXT
 ->STR 3 OVER SIZE 1 - SUB ROT STOF SWAP DROP
>>
```
The following utility from the linked document will convert the string with the hexadecimal characters into binary object. Save it under name 'ASS'
and run ```<< 'ASS' CHK >>``` to get the checksum ```"BE22"```:
```
ASS [BE22] for HP28S Rev. 2BB
<< -> lm
 << HEX "" 1 lm SIZE
 FOR i
 "#" lm i DUP2 1 + DUP SUB 3 ROLLD
 DUP SUB + + STR-> B->R CHR + 2
 STEP
 # 3CEAAh SYSEVAL # 4F3Dh SYSEVAL
 >>
>>
```

Type the hexedecimal characters from [line28.hex](line28.hex), without a whitespace, as a string object, on your calculator. Save it into 'LINEHEX' variable and run ```<< 'LINEHEX' CHK >>```
The result should be ```"CF83"```. If the checksum differs, check carefully that the inputted text matches with line28.hex file.

If the checksum matches, recall the 'LINEHEX' content onto stack and run ASS utility on it. The result should display "System Object"
over several lines. Save the result into variable 'LINE' and you are good to go. Test it with ```<< CLLCD 0 0 136 31 LINE 0 31 136 0 >>``` .
'LINEHEX' variable can be removed if so desired.

The included demo application [squares_28s_line.rpl](squares_28s_line.rpl) will demonstrate the functionality of the 'LINE'. Type it into your calculator and run.
When it prompts, input the number greater than 0 and less than 1, for example 0.8 or 0.5 will produce pretty grid,
then press left menu button (M), followed by Shift+1 (CONT) and enjoy the result.
