/*   File: lib\CkPinClm.p
  Purpose: Check PIN Claims under a Given Policy at a Given Date
*/

DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT  PARAMETER PI_PIN       AS INT  NO-UNDO.
DEF INPUT  PARAMETER PD_Date      AS DATE NO-UNDO.
DEF INPUT  PARAMETER PL_Msg       AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PL_OK        AS LOG  NO-UNDO.


ASSIGN PL_OK = yes.
FOR EACH CLAIMS WHERE CLAIMS.PIN       = PI_PIN
                  AND CLAIMS.DateOccured >= PD_Date
                  AND CLAIMS.Product   = POLCOM.Product
                  AND CLAIMS.Policy_No = POLCOM.Policy_No 
                  USE-INDEX CLMBYPIN NO-LOCK:
    PL_OK = no.
    IF PL_Msg THEN DO:
       MESSAGE "PIN:" TRIM(STRING(PI_PIN)) "insured under Policy:" TRIM(CLAIMS.Product) "/" TRIM(STRING(POLCOM.Policy_No)) "have the" SKIP(1)
               "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
               " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") SKIP(1)
               "Transaction is Not Possible!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
    END.
    LEAVE.
END.
RETURN "".
