/*  File: insur\Suspended.p
 Purpose: Get #Days Policy was Suspended
*/
DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF INPUT  PARAMETER dDate      AS DATE NO-UNDO.
DEF INPUT  PARAMETER lMsg       AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER lSuspended AS LOG  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
DEF VAR LD_SusFrom  AS DATE  NO-UNDO.
DEF VAR LD_SusTo    AS DATE  NO-UNDO.
DEF VAR i           AS INT   NO-UNDO.

ASSIGN lSuspended = no.
FIND CODES WHERE CODES.Tbl_Name = "_NT-ENDORSEMENTS"
             AND CODES.Code     = "SUSPEND-POLICY" NO-LOCK NO-ERROR.
IF AVAILABLE CODES AND
   LOOKUP(POLCOM.Product, CODES.Eng_Full) = 0 THEN 
   RETURN "".

DO i = 1 TO 2:
   FOR EACH B-POLCOM WHERE B-POLCOM.Rec_Type = STRING(i,"9") 
                       AND B-POLCOM.Product  = POLCOM.Product
                       AND B-POLCOM.Policy_No = POLCOM.Policy_No 
                       AND B-POLCOM.Inception = POLCOM.Inception
                       AND B-POLCOM.Expiry   <= POLCOM.Expiry NO-LOCK:
       FOR EACH POLEND WHERE POLEND.Pol_SerNo = B-POLCOM.Pol_SerNo 
                         AND POLEND.Sub_SerNo > 0 
                         AND ENTRY(1,POLEND.EndType) = "SUS" NO-LOCK:
           ASSIGN LD_SusFrom = DATE(ENTRY(2,POLEND.EndType))
                  LD_SusTo   = DATE(ENTRY(3,POLEND.EndType)).
           IF dDate >= LD_SusFrom AND
              dDate <  LD_SusTo THEN DO:
              lSuspended = yes.
              IF lMsg THEN DO:
                 MESSAGE "Policy was Suspended" SKIP(1)
                         "From:" STRING(LD_SusFrom,"99/99/9999") " To:" STRING(LD_SusTo,"99/99/9999") SKIP(1)
                         "Invalid Operation at:"  STRING(dDate,"99/99/9999") SKIP(1)
                    VIEW-AS ALERT-BOX.
              END.
              RETURN "".
           END.
       END.
   END.
END.
RETURN "".
