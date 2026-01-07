/* =======================================================================
      FILE: lib\GetCov.p
   PURPOSE: Get Cover
    AUTHOR: Cosette AR
==========================================================================*/
DEF INPUT  PARAMETER P_Code     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_Desc     AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
FIND COVERAGE WHERE COVERAGE.Cover = P_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE COVERAGE THEN DO:
   P_Desc = "*** ERROR ***".
   IF P_Message THEN 
      {\dqprog\incl\MsgErr.i "RS0921"}  /* Product Not Found */
   RETURN "ERROR".
END.
P_Desc = COVERAGE.Eng_Desc.
  
RETURN "".

/* EOF lib\GetCov.p */
