/************************************************************************************
 PROCEDURE: lib\DecTAWrd.p
   PURPOSE: Converts a decimal value into Arabic words
    SYNTAX: RUN wording.p (INPUT Amount, OUTPUT Result).

PARAMETERS: INPUT    Decimal Value to Convert
            OUTPUT   Character string of the number in words

   AUTHORS: Nabil Salloum
      DATE: August 1997

 ************************************************************************************/
DEF INPUT  PARAMETER PD_Amount  AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PC_Result  AS CHAR NO-UNDO.

DEF VAR LD_Amt      AS DEC  FORMAT ">>>,>>>,>>>,>>9.999" NO-UNDO.
DEF VAR LC_Amt      AS CHAR FORMAT "X(15)"  NO-UNDO.
DEF VAR LC_Dec      AS CHAR FORMAT "X(2)"   NO-UNDO.
DEF VAR LI_Offset   AS INT                  NO-UNDO.
DEF VAR LC_Billion  AS CHAR FORMAT "X(50)"  NO-UNDO.
DEF VAR LC_Million  AS CHAR FORMAT "X(50)"  NO-UNDO.
DEF VAR LC_Thousand AS CHAR FORMAT "X(50)"  NO-UNDO.
DEF VAR LC_Hundred  AS CHAR FORMAT "X(50)"  NO-UNDO.
DEF VAR LC_Decimal   AS CHAR FORMAT "X(50)" NO-UNDO.
DEF VAR LC_Result   AS CHAR FORMAT "X(150)" NO-UNDO INIT "".
DEF VAR LN_NUMBER   AS INT.

ASSIGN LD_Amt = PD_Amount
       LC_Amt = STRING(LD_Amt, "999999999999.999")
       LC_Dec = SUBSTR(LC_Amt,14,3)
       LC_Amt = SUBSTR(LC_Amt, 1,12).
       
RUN lib\ArWording.p (LC_Amt, 1, INPUT-OUTPUT LC_Billion).
CASE INTEGER(SUBSTR(LC_Amt,2,2)) + (IF LC_BILLION <> "" AND INTEGER(SUBSTR(LC_Amt,2,2)) = 0 THEN 100 ELSE 0):
   WHEN 1 THEN
      LC_Result = LC_BILLION + " »·ÌÊ‰".  
   WHEN 2 THEN 
      LC_Result = LC_BILLION + " »·ÌÊ‰«‰".
   WHEN 3 OR WHEN 4 OR WHEN 5 OR WHEN 6 OR WHEN 7 OR WHEN 8 OR WHEN 9 OR WHEN 10 THEN
      LC_Result = LC_Billion + 
                 (IF LC_Billion <> "" THEN " »·«ÌÌ‰" ELSE "").
   OTHERWISE
      LC_Result = LC_Billion + 
                 (IF LC_Billion <> "" THEN " »·ÌÊ‰" ELSE "").
END CASE.                 

RUN lib\ArWording.p (LC_Amt, 4, INPUT-OUTPUT LC_Million).
IF INTEGER(SUBSTR(LC_Amt,4,3)) > 0 AND LC_RESULT <> "" THEN LC_RESULT = LC_RESULT + " Ê ".
CASE INTEGER(SUBSTR(LC_Amt,5,2))  + (IF LC_MILLION <> "" AND INTEGER(SUBSTR(LC_Amt,5,2)) = 0 THEN 100 ELSE 0):
   WHEN 0 THEN  
      LC_Result = LC_Result.
   WHEN 1 THEN
      LC_Result = LC_Result + LC_MILLION + " „·ÌÊ‰".  
   WHEN 2 THEN 
      LC_Result = LC_Result + LC_MILLION + " „·ÌÊ‰«‰".
   WHEN 3 OR WHEN 4 OR WHEN 5 OR WHEN 6 OR WHEN 7 OR WHEN 8 OR WHEN 9 OR WHEN 10 THEN
      LC_Result = LC_Result + LC_Million + 
                 (IF LC_Million <> "" THEN " „·«ÌÌ‰" ELSE "").
   OTHERWISE
      LC_Result = LC_Result + LC_Million + 
                 (IF LC_Million <> "" THEN " „·ÌÊ‰" ELSE "").
END CASE.                 


RUN lib\ArWording.p (LC_Amt, 7, INPUT-OUTPUT LC_THOUSAND).
IF INTEGER(SUBSTR(LC_Amt,7,3)) > 0 AND LC_RESULT <> "" THEN LC_RESULT = LC_RESULT + " Ê ".
CASE INTEGER(SUBSTR(LC_Amt,8,2)) + (IF LC_THOUSAND <> "" AND INTEGER(SUBSTR(LC_Amt,8,2)) = 0 THEN 100 ELSE 0):
   WHEN 0 THEN  
      LC_Result = LC_Result.
   WHEN 1 THEN
      LC_Result = LC_Result + LC_THOUSAND + " √·›".  
   WHEN 2 THEN 
      LC_Result = LC_Result + LC_THOUSAND + " √·›«‰".
   WHEN 3 OR WHEN 4 OR WHEN 5 OR WHEN 6 OR WHEN 7 OR WHEN 8 OR WHEN 9 OR WHEN 10 THEN
      LC_Result = LC_Result + LC_THOUSAND + 
                 (IF LC_THOUSAND <> "" THEN " √·«›" ELSE "").
   OTHERWISE
      LC_Result = LC_Result + LC_THOUSAND + 
                 (IF LC_THOUSAND <> "" THEN " √·›" ELSE "").
END CASE.                 


RUN lib\ArWording.p (LC_Amt, 10, INPUT-OUTPUT LC_HUNDRED).
IF INTEGER(SUBSTR(LC_Amt,10,3)) > 0 AND LC_RESULT <> "" THEN LC_RESULT = LC_RESULT + " Ê ".
CASE INTEGER(SUBSTR(LC_Amt,10,3)):
   WHEN 0 THEN  
      LC_Result = LC_Result.
   OTHERWISE
      LC_Result = LC_Result + LC_HUNDRED.  
END CASE.                 

IF SUBSTR(LC_DEC,3,1) = "0" THEN
   LC_DEC = SUBSTR(LC_DEC,1,2).

ASSIGN LC_AMT = STRING(INTEGER(LC_DEC), "999999999999").
   
RUN lib\ArWording.p (LC_AMT, 10, INPUT-OUTPUT LC_DECIMAL).

LC_RESULT = LC_RESULT + (IF INTEGER(LC_Dec) > 0 THEN "# Ê  " + LC_Decimal + (IF LENGTH(LC_DEC) = 2 THEN " ﬁ—‘ " ELSE " ›·”") ELSE " #").

/*
DISPLAY LD_AMT      SKIP
        LC_AMT      SKIP(2)
        LC_BILLION  SKIP
        LC_Million  SKIP
        LC_Thousand SKIP
        LC_Hundred  SKIP(2)
        SUBSTR(LC_RESULT,  1,50) FORMAT "X(50)" LABEL "Result-1"
        SUBSTR(LC_RESULT, 51,50) FORMAT "X(50)" LABEL "Result-2"
        SUBSTR(LC_RESULT,101,50) FORMAT "X(50)" LABEL "Result-3"
   WITH FRAME XXX SIDE-LABELS STREAM-IO.
*/

PC_RESULT = LC_RESULT.
RETURN "".
/* eof lib\DecTFWrd.p */   
