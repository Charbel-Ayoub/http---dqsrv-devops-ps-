/* =======================================================================
      FILE: lib\GetGLAcc.p
   PURPOSE: Get G/L Acc No from Control Acc.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Table LIKE CODES.Tbl_Name NO-UNDO.
DEF INPUT  PARAMETER P_Code  LIKE CODES.Code     NO-UNDO.
DEF INPUT  PARAMETER P_Suffix  AS CHAR           NO-UNDO.
DEF OUTPUT PARAMETER P_RetVal  AS CHAR           NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.

FIND CODES WHERE CODES.Tbl_Name = P_Table
             AND CODES.Code = P_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN DO:
   MESSAGE "Conrol A/c: " + P_Table + "/" + P_Code SKIP
           "          was Not Found!".
   RETURN "ERROR".
END.
IF CODES.Repl_With = "LC" 
   THEN P_RetVal = CODES.Eng_Short.
   ELSE P_RetVal = CODES.Eng_Short + P_Suffix.
FIND FIRST CHART WHERE CHART.GL_NO BEGINS P_RetVal NO-LOCK NO-ERROR.
IF NOT AVAILABLE CHART THEN DO:
   MESSAGE "Conrol A/c: " + P_Table + "/" + P_Code SKIP
           "G/L No: " + STRING(P_RetVal,"99-999-99.9") SKIP
           "          was Not Found!".
   P_RetVal = "".
   RETURN "ERROR".
END.
IF NOT CHART.GL_Detail THEN DO:
   MESSAGE "Conrol A/c: " + P_Table + "/" + P_Code SKIP
           "G/L No: " + STRING(CHART.GL_NO,"99.999.99.9") SKIP
           "      is Not a Detail A/c!".
   P_RetVal = "".
   RETURN "ERROR".
END.
ASSIGN P_RetVal = CHART.GL_NO.

RETURN "".

/* eof lib\GetParam.p */
