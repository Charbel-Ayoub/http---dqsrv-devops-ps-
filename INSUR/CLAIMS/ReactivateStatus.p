/* File: insur\claims\ReactivateStatus.p
   Purpose: Reactivate Policy and Persons status after a void action on a policy.
*/


DEF INPUT PARAMETER PI_Claimserno AS INT NO-UNDO.
DEF INPUT PARAMETE pc_type        AS CHAR NO-UNDO.

DEF VAR LC_OrgStatus    AS CHAR NO-UNDO.
DEF VAR LC_Deceased     AS CHAR NO-UNDO.
DEF VAR LL_DeathFound   AS LOG  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.

DEF BUFFER B-CLAIMS FOR claims.

{incl\sysvar.i}
{incl\Dq-lookup.i}

FIND Claims WHERE Claims.Claimserno = pi_claimserno NO-LOCK NO-ERROR.
IF NOT AVAILABLE Claims THEN DO:
   MESSAGE "No Claim Record is available".
   RETURN "error".
END.

FIND polcom WHERE polcom.pol_serno = Claims.pol_serno EXCLUSIVE NO-WAIT NO-ERROR.
IF NOT AVAILABLE polcom THEN DO:
   MESSAGE "No Polcom Record is avaialble".
   RETURN "error".
END.

FIND product WHERE product.product = polcom.product NO-LOCK NO-ERROR.
IF NOT AVAILABLE product THEN DO:
   MESSAGE "No product Record is avaialble".
   RETURN "error".
END.

/*Reactivate Polcom Status*/
LC_OrgStatus = "".
IF NOT PRODUCT.Group_Pol THEN DO:
    ASSIGN LC_OrgStatus = dq-lookup("Polcom_status",Claims.StatusNotes,"","=|").
    IF LC_OrgStatus <> "" THEN DO:
        FIND codes WHERE codes.tbl_name = "_Pol-status" AND 
                         codes.CODE     = LC_OrgStatus NO-LOCK NO-ERROR.
        IF AVAILABLE codes THEN ASSIGN polcom.STATUS_code = LC_OrgStatus. 
    END.
END.
ELSE DO:
   FIND FIRST GRPMBR WHERE GRPMBR.Grp_SerNo  = POLCOM.Proposal
                       AND GRPMBR.Grp_CertNo = CLAIMS.SMA_No
                       AND GRPMBR.RecType    = "0" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GRPMBR THEN DO:
      MESSAGE "ATTENTION!" SKIP(1)
              "Could Not Locate Group Member Record." SKIP(1)
              "Transaction WILL BE COMMITTED." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      ASSIGN GRPMBR.Cancelled     = NO
             GRPMBR.Last_Modified = TODAY /*CLAIMS.DateOccured*/.
      FIND FIRST GRPMBR WHERE GRPMBR.Grp_SerNo  = POLCOM.Proposal
                          AND GRPMBR.Grp_CertNo = CLAIMS.SMA_No
                          AND GRPMBR.RecType    = "0" NO-LOCK NO-ERROR.
   END.
END.
    
IF LC_OrgStatus <> "" OR PRODUCT.Group_Pol THEN DO:
    /*Reactivate Persons Status*/
    IF pc_type <> "R" THEN DO:
        FIND CODES WHERE CODES.Tbl_Name = "_CLAIMS"
                     AND CODES.Code     = "DEATH" NO-LOCK NO-ERROR.
        IF AVAILABLE CODES THEN DO:
            LC_Deceased = CODES.Eng_Full.
        END.
        ELSE DO:
            MESSAGE "Missing Setup data!!!".
            RETURN "Error".
        END.
        LL_DeathFound = FALSE.
        FOR EACH B-CLAIMS WHERE B-CLAIMS.PIN        = CLAIMS.PIN 
                            AND B-CLAIMS.VoidClaim  = NO 
                            AND RECID(B-CLAIMS)     <> RECID(CLAIMS) NO-LOCK:
            DO i = 1 TO NUM-ENTRIES(LC_Deceased):
                FIND CLAIMRI WHERE CLAIMRI.ClaimSerNo = B-CLAIMS.ClaimSerNo
                               AND CLAIMRI.RecType    = "1"
                               AND CLAIMRI.CoverClass = ENTRY(i, LC_Deceased) NO-LOCK NO-ERROR.
                IF AVAIL CLAIMRI THEN DO:
                    LL_DeathFound = TRUE.
                    LEAVE.
                END.
            END.
            IF LL_DeathFound THEN LEAVE.
        END.
        IF NOT LL_DeathFound THEN DO:
            FIND PERSONS WHERE PERSONS.Pin = CLAIMS.PIN EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAILABLE PERSONS THEN DO:
                MESSAGE "No Persons Record is available".
                RETURN "Error".
            END.
            ASSIGN PERSONS.Status_Code = "0".
            FIND PERSONS WHERE PERSONS.Pin = CLAIMS.PIN NO-LOCK NO-ERROR.
        END.
    END.
    /*IF NOT CAN-FIND (FIRST B-CLAIMS WHERE B-CLAIMS.PIN        = CLAIMS.PIN 
                                      AND B-CLAIMS.VoidClaim  = NO 
                                      AND RECID(B-CLAIMS)     <> RECID(CLAIMS) NO-LOCK) AND pc_type <> "R" THEN DO: /* Pc_type <> "R" => <> "Rejection"*/
         
         FIND persons WHERE persons.pin = CLAIMS.PIN EXCLUSIVE NO-WAIT NO-ERROR.
         IF NOT AVAILABLE persons THEN DO:
            MESSAGE "No Persons Record is available".
            RETURN "Error".
         END.
    
         ASSIGN PERSONS.Status_Code = "0".
    END.*/
END.
RETURN "".
/*EOF ReactivateStatus.p*/
