
/***** Calculate commission amount  *****/
/***** according to commission type *****/

PROCEDURE GetComAmt:

DEF PARAM BUFFER POLCOM FOR POLCOM.
DEF OUTPUT PARAM LD_ComAmt AS DEC NO-UNDO.

DEF VAR LI_CurDec          AS INT  NO-UNDO.
DEF VAR LC_Work            AS CHAR NO-UNDO.
DEF VAR LD_Work            AS DEC  NO-UNDO.

CASE POLCOM.COM_TYPE:
    WHEN ""  THEN ASSIGN LD_WORK = POLCOM.Net_Premium.
    WHEN "1" THEN ASSIGN LD_WORK = POLCOM.Net_Premium + POLCOM.Charges.
    WHEN "2" THEN ASSIGN LD_WORK = POLCOM.Net_Premium + POLCOM.Charges + POLCOM.Policy_Cost.
    WHEN "3" THEN ASSIGN LD_WORK = POLCOM.Total_Premium.
END CASE.
  
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

ASSIGN LI_CurDec   = INTEGER(ENTRY(3,LC_Work)).
       LD_ComAmt   = ROUND(LD_WORK * POLCOM.Com1_Rate / 100, LI_CurDec).

END PROCEDURE.

