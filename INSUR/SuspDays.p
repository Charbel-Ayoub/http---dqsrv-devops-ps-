/*  File: insur\SuspDays.p
 Purpose: Get #Days Policy was Suspended
*/
DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF OUTPUT PARAMETER iDays      AS INT NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
DEF VAR LD_SusFrom  AS DATE  NO-UNDO.
DEF VAR LD_SusTo    AS DATE  NO-UNDO.
DEF VAR cPolSerNo   AS CHAR  NO-UNDO.
DEF VAR i           AS INT   NO-UNDO.

ASSIGN iDays = 0.
FIND CODES WHERE CODES.Tbl_Name = "_NT-ENDORSEMENTS"
             AND CODES.Code     = "SUSPEND-POLICY" NO-LOCK NO-ERROR.
IF AVAILABLE CODES AND
   LOOKUP(POLCOM.Product, CODES.Eng_Full) = 0 THEN RETURN "".

FOR EACH POLEND WHERE POLEND.Product = POLCOM.Product
                  AND POLEND.Policy_No = POLCOM.Policy_No
                  AND ENTRY(1,POLEND.EndType) = "SUS" NO-LOCK,
    EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLEND.Pol_SerNo
                    AND B-POLCOM.Rec_Type > "0"
                    AND B-POLCOM.Inception = POLCOM.Inception 
                    AND B-POLCOM.Expiry   <= POLCOM.Expiry NO-LOCK:
    ASSIGN LD_SusFrom = DATE(ENTRY(2,POLEND.EndType))
           LD_SusTo   = DATE(ENTRY(3,POLEND.EndType))
           iDays      = iDays + (LD_SusTo - LD_SusFrom).
    /* MESSAGE "Suspended From:" LD_SusFrom "To:" LD_SusTo SKIP
               "#Days Suspended:" (LD_SusTo - LD_SusFrom) SKIP
               "Total #Days:" iDays. */
END.
/* OLD CODE ****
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
                  LD_SusTo   = DATE(ENTRY(3,POLEND.EndType))
                  iDays      = iDays + (LD_SusTo - LD_SusFrom).
           /* MESSAGE "Suspended From:" LD_SusFrom "To:" LD_SusTo SKIP
                   "#Days Suspended:" (LD_SusTo - LD_SusFrom) SKIP
                   "Total #Days:" iDays. */
       END.
   END.
END.
*** OLD CODE */
RETURN "".
