DEF INPUT PARAMETER PI_SERNO AS INT  NO-UNDO.

{INCL\SYSVAR.I}

DEF VAR lretry      AS INT  NO-UNDO.


DEF SHARED TEMP-TABLE T-POLCOM    LIKE POLCOM
    FIELD PolStatus    AS CHAR
    INDEX I-DATE AS PRIMARY STATUS_DATE.
DEF SHARED TEMP-TABLE T-SMAALP    LIKE SMAALP.


DEFINE BUFFER b-polcom FOR t-polcom.
DEFINE BUFFER b-smaalp FOR t-smaalp.

ASSIGN  lretry      = 0.

REPL-POL:
DO TRANSACTION 
    ON ERROR   UNDO REPL-POL, RETURN "ERROR"
    ON QUIT    UNDO REPL-POL, RETURN "ERROR QUIT"
    ON STOP    UNDO REPL-POL, RETURN "ERROR STOP"
    ON ENDKEY  UNDO REPL-POL, RETURN "ERROR ENDKEY":
    
    IF  RETRY THEN DO:
        lretry = lretry + 1.
        IF lretry > 100 THEN DO:
           UNDO REPL-POL, RETURN "Could not Update Contract, at least one record is locked".
        END.
    END.

    /* new policy */
    FIND T-polcom WHERE T-polcom.pol_serno = PI_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE T-POLCOM THEN DO:
       IF LOCKED T-POLCOM THEN do:
          UNDO REPL-POL, RETRY.
       END.
       ELSE do:
          UNDO REPL-POL, RETURN "Proposal not available !".
       END.   
    END.
    IF T-polcom.rec_type <> "0"  /*or Polcom.proposal = 0*/ THEN do:
       UNDO REPL-POL, RETURN "Discrepancy between Proposal and record type !".
    END.

    /* new sma */
    FIND T-smaalp WHERE T-SMAALP.pol_serno = T-polcom.pol_serno EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF  NOT AVAILABLE T-smaalp THEN DO:
        IF LOCKED T-smaalp THEN DO:
           UNDO REPL-POL, RETRY.
        END.
        ELSE do:
           UNDO REPL-POL, RETURN "SMA file not available !".
        END.   
    END.
    
    IF INDEX("F9",T-polcom.status_code) = 0 THEN DO:
        UNDO REPL-POL, RETURN "Invalid Proposal Status !".
    END.
    

    /* old policy image */
    FIND b-polcom WHERE b-polcom.rec_type   = "1"
                    AND b-polcom.product    = T-polcom.product
                    AND b-polcom.policy_no  = T-polcom.policy_no
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF  NOT AVAILABLE b-polcom THEN DO:
        IF LOCKED b-POLCOM THEN DO:
           UNDO REPL-POL, RETRY.
        END.
        ELSE do:
           UNDO REPL-POL, RETURN "Original Contract is not available !".
        END.   
    END.
    ASSIGN b-polcom.rec_type = "2".
    
    /* old sma image */
    FIND b-smaalp WHERE b-smaalp.pol_serno = b-polcom.pol_serno
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF  NOT AVAILABLE b-smaalp THEN DO:
        IF LOCKED b-smaalp THEN do:
           UNDO REPL-POL, RETRY.
        END.
        ELSE do:
           UNDO REPL-POL, RETURN "Original SMA file is not available !".
        END.   
    END.
    ASSIGN b-smaalp.plamd  = NO
           B-SMAALP.Lstupd = TODAY.
        
    ASSIGN T-POLCOM.Rec_Type      = "1"
           T-polcom.status_code   = "I"
           /*T-POLCOM.Status_Date   = TODAY*/
           T-POLCOM.Issued        = TODAY
           T-POLCOM.OtherData     = "".
           

    ASSIGN T-smaalp.plamd  = no
           T-SMAALP.Lstupd = TODAY.

    RELEASE T-POLCOM.
END. /* Transaction */

RETURN "".
