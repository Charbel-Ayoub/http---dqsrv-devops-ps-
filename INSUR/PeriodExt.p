/*  File: insur\PeriodExt.p
 Purpose: Check if Amendment is a Period Extension?
*/
DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF OUTPUT PARAMETER lExtension AS LOG  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
DEF VAR LI_Work      AS INT   NO-UNDO.
DEF VAR LL_Amendment AS LOG   NO-UNDO.
DEF VAR i            AS INT   NO-UNDO.
ASSIGN LI_Work       = (POLCOM.Policy_Seq MODULO 100)
       LL_Amendment  = (POLCOM.Rec_Type = "0") AND (LI_Work > 0)
       lExtension = no.
IF LL_Amendment THEN DO:
   FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                   AND B-POLCOM.Product = POLCOM.Product
                   AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF AVAILABLE B-POLCOM THEN DO:
      IF B-POLCOM.Expiry = POLCOM.EndInception THEN
         lExtension = yes.
   END.
END.
RETURN "".
