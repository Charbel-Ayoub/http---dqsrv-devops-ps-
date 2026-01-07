/* =======================================================================
      FILE: lib\GetAProd.p
   PURPOSE: Get Product arabic Description
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Code     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_Desc     AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
FIND PRODUCT WHERE PRODUCT.Product = P_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
   P_Desc = "*** ERROR ***".
   IF P_Message THEN 
      {incl\MsgErr.i "RS0921"}  /* Product Not Found */
   RETURN "ERROR".
END.
P_Desc = PRODUCT.Arab_Desc.
RETURN "".

/* EOF lib\GetAProd.p */
