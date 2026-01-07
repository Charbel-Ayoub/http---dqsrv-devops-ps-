/* Program : Lib\HasCRClaims.p
   Purpose : Checks if a given policy has a critical claim
             (Consider Claim on Renewal) */
             
DEFINE INPUT  PARAMETER PI_PolSerNo AS INT NO-UNDO.
DEFINE OUTPUT PARAMETER PL_Critical AS LOG NO-UNDO.


ASSIGN PL_Critical = FALSE.
FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
IF AVAIL POLCOM THEN DO:
    FOR EACH CLAIMS FIELDS(DateOccured VoidClaim CriticalClaim)
                     WHERE CLAIMS.Product   = POLCOM.Product
                       AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK:

        IF CLAIMS.DateOccured < POLCOM.Inception
             OR CLAIMS.DateOccured > POLCOM.Expiry
             OR CLAIMS.VoidClaim THEN DO:
            NEXT.
        END.
        IF CLAIMS.CriticalClaim THEN DO:
            PL_Critical = TRUE.
            LEAVE.
        END.
    END.
END.
