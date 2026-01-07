/* =======================================================================
      FILE: lib\PrintSAR.p
   PURPOSE: Get whether we Print SAR From Product General Conditions
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Product  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_Date     AS DATE NO-UNDO.
DEF OUTPUT PARAMETER P_Print    AS LOG  NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
FIND FIRST PRODCOND WHERE PRODCOND.Product = P_Product 
                      AND PRODCOND.EffectDate <= P_Date NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODCOND
   THEN P_Print = no.
   ELSE P_Print = PRODCOND.PrintSAR.
 
RETURN "".

/* EOF lib\PrintSAR.p */
