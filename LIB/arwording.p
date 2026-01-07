/************************************************************************************
 PROCEDURE: lib\wording.p
   PURPOSE: Converts a decimal value into words
    SYNTAX: RUN wording.p (INPUT in, INPUT offset, OUTPUT out).
   REMARKS: This code converts a decimal value into words

PARAMETERS: INPUT:        string conversion of a decimal number
            INPUT:        offset into string
            INPUT-OUTPUT: character string of the number in words

   AUTHORS: N.Salloum
      DATE: August 1997

 ************************************************************************************/

/*Code_Start*/

DEF INPUT        PARAMETER word-num AS CHAR NO-UNDO.
DEF INPUT        PARAMETER offset   AS INT  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER words    AS CHAR NO-UNDO.

DEF VAR word-lst  AS CHAR     NO-UNDO 
                    INIT "Ê«Õœ,«À‰«‰,À·«À…,«—»⁄…,Œ„”…,” …,”»⁄…,À„«‰Ì…, ”⁄…".
DEF VAR word-hund AS CHAR     NO-UNDO 
                    INIT "„«∆…,„«∆ «‰,À·«À„«∆…,«—»⁄„«∆…,Œ„”„«∆…,” „«∆…,”»⁄„«∆…,À„«‰„«∆…, ”⁄„«∆…".
DEF VAR word-ten  AS CHAR     NO-UNDO.
DEF VAR l_cont    AS logical.

IF offset + 3 < LENGTH(word-num) AND SUBSTR(word-num,offset + 1 ,1) = "0" AND
    (SUBSTR(word-num,offset + 2 ,1) = "1" OR SUBSTR(word-num,offset + 2 ,1) = "2") THEN    
    l_Cont = TRUE.
ELSE
    l_Cont = FALSE.
        
words = (IF words = "" THEN "" ELSE words) +
        (IF INTEGER(SUBSTR(word-num,offset,1)) = 0 
            THEN "" 
            ELSE (ENTRY(INTEGER(SUBSTR(word-num,offset,1)),word-hund) )).
IF INTEGER(SUBSTR(word-num,offset + 1,2)) = 0 THEN
  word-ten = "".
ELSE DO:
  words = words + (IF words <> "" THEN " Ê" ELSE "").
    IF INTEGER(SUBSTR(word-num,offset + 1,1)) = 0 THEN 
      word-ten = (IF l_cont THEN "" ELSE ENTRY(INTEGER(SUBSTR(word-num,offset + 2,1)),word-lst)).
    ELSE 
    IF SUBSTR(word-num,offset + 1,1) = "1" THEN
      word-ten = ENTRY(INTEGER(SUBSTR(word-num,offset + 2,1)) + 1,
                                   "⁄‘—…,«ÕœÏ ⁄‘—,«À‰Ï ⁄‘—,À·«À… ⁄‘—,«—»⁄… ⁄‘—,Œ„”… ⁄‘—,” … ⁄‘—,"
                                       + "”»⁄… ⁄‘—,À„«‰Ì… ⁄‘—, ”⁄… ⁄‘—").
    ELSE
      word-ten = (IF INTEGER(SUBSTR(word-num,offset + 2,1)) = 0 THEN "" ELSE
                ( ENTRY(INTEGER(SUBSTR(word-num,offset + 2,1)),word-lst) + " Ê "))
                + ENTRY(INTEGER(SUBSTR(word-num,offset + 1,1)) - 1,
                   "⁄‘—Ê‰,À·«ÀÊ‰,«—»⁄Ê‰,Œ„”Ê‰,” Ê‰,”»⁄Ê‰,À„«‰Ê‰, ”⁄Ê‰").
END.               
words = (IF words = "" THEN "" ELSE (words + " ")) + word-ten.
/*IF TRIM(Words) = "Ê" THEN
   Words = "".*/
/* eof lib\wording.p */

