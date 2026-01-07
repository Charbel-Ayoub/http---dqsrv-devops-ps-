/*   File: lib\CkPolClm.p
  Purpose: Check Policy Claims at a Given Date
*/

DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT  PARAMETER PL_OpenCover AS LOG  NO-UNDO.
DEF INPUT  PARAMETER PD_Date      AS DATE NO-UNDO.
DEF INPUT  PARAMETER PL_Msg       AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PL_OK        AS LOG  NO-UNDO.

ASSIGN PL_OK = yes.
FOR EACH CLAIMS WHERE CLAIMS.Product   = POLCOM.Product
                  AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK:
    IF CLAIMS.DateOccured >= PD_Date THEN DO:
       IF PL_OpenCover AND 
          CLAIMS.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT.
       PL_OK = no.
       IF PL_Msg THEN DO:
          MESSAGE "Policy" TRIM(CLAIMS.Product) "/" TRIM(STRING(POLCOM.Policy_No)) "have the" SKIP(1)
                  "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
                  " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") SKIP(1)
                  "Transaction is Not Possible!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
       END.
       LEAVE.
    END.
END.
RETURN "".
