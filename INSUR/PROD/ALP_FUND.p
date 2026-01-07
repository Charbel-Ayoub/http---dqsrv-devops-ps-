/*   File: insur\prod\ALP_FUND.P
  Purpose: FUND List
*/

DEF INPUT-OUTPUT PARAMETER PC_List   AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_PROD   LIKE ALPSTR.Product  NO-UNDO.
DEF INPUT        PARAMETER PI_str    LIKE ALPSTR.Str_no   NO-UNDO.
DEF INPUT        PARAMETER PC_ACTION AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PC_Dlist  AS CHAR NO-UNDO.

DEF VAR LI_I    AS INT  NO-UNDO.
DEF VAR LC_WORK AS CHAR NO-UNDO.
/******VIEW*********/
IF PC_ACTION = "V" THEN DO:
   RUN insur\funds\StrFund.w (PC_PROD, PI_STR,"VIEW").
END.
/******UPDATE*********/
IF PC_ACTION = "U" THEN DO:
   RUN insur\funds\StrFund.w (PC_PROD, PI_STR,"").
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   PC_LIST = "".
   FOR EACH PRODFUND WHERE PRODFUND.Product = PC_PROD
                       AND PRODFUND.STR_NO  = PI_STR NO-LOCK:
       PC_LIST = PC_LIST + "," + PRODFUND.FUNDCODE.
   END.
   PC_LIST = SUBSTR(PC_LIST,2).
END.
/********SAVE*****REMOVE********/
IF PC_ACTION = "S" OR PC_ACTION = "R" THEN DO:
   FOR EACH PRODFUND WHERE PRODFUND.Product = PC_PROD
                       AND PRODFUND.STR_NO  = PI_STR
                       AND PRODFUND.ProdFund_Status = "N" EXCLUSIVE:
       IF PC_ACTION = "S" THEN DO:
          PRODFUND.ProdFund_Status = "".
       END.                       
       ELSE DO:
          DELETE PRODFUND.
       END.
   END.
END.
/***********DESCRIPTION*********/
LOOP-List:
DO LI_I = 1 TO NUM-ENTRIES(PC_LIST):
   ASSIGN LC_WORK = ENTRY(LI_I,PC_LIST).
   FIND FUNDS WHERE FUNDS.FundCode = ENTRY(LI_I,PC_LIST) NO-LOCK NO-ERROR.
   /************CHECK********/
   IF NOT AVAILABLE FUNDS AND PC_ACTION = "C" THEN DO:
      PC_DLIST = "".
      RETURN "ERROR".
   END.
   PC_DLIST = PC_DLIST + "," + (IF AVAILABLE FUNDS THEN FUNDS.FundDesc + (IF PC_ACTION = "D" THEN " (" + LC_WORK + ")" ELSE "")
                                                      ELSE "***Not Found '" + LC_WORK + "' ***").
END.
PC_DLIST = SUBSTR(PC_DLIST,2).
RETURN "".

/* eof insur\prod\alp_FUND.p */
