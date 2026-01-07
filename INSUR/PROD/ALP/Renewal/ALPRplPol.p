DEF INPUT PARAMETER PI_SERNO AS INT  NO-UNDO.

{INCL\SYSVAR.I}

DEF VAR lretry      AS INT  NO-UNDO.
DEF VAR LI_EndorsNo AS INT  NO-UNDO.
DEF VAR LR_RECID    AS RECID.
DEF VAR li_i        AS INT   NO-UNDO.
DEF BUFFER X-POLCOM FOR POLCOM.
DEFINE BUFFER b-polcom FOR polcom.
DEFINE BUFFER b-smaalp FOR smaalp.
DEFINE BUFFER B-CESSION FOR cession.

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
    FIND polcom WHERE polcom.pol_serno = PI_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN DO:
       IF LOCKED POLCOM THEN do:
          UNDO REPL-POL, RETRY.
       END.
       ELSE do:
          UNDO REPL-POL, RETURN "Proposal not available !".
       END.   
    END.
    IF polcom.rec_type <> "0"  /*or Polcom.proposal = 0*/ THEN do:
       UNDO REPL-POL, RETURN "Discrepancy between Proposal and record type !".
    END.

    /* new sma */
    FIND smaalp WHERE SMAALP.pol_serno = polcom.pol_serno EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF  NOT AVAILABLE smaalp THEN DO:
        IF LOCKED smaalp THEN DO:
           UNDO REPL-POL, RETRY.
        END.
        ELSE do:
           UNDO REPL-POL, RETURN "SMA file not available !".
        END.   
    END.
    
    IF INDEX("F9",polcom.status_code) = 0 THEN DO:
        UNDO REPL-POL, RETURN "Invalid Proposal Status ! " + polcom.status_code.
    END.

    /* old policy image */
    FIND b-polcom WHERE b-polcom.rec_type   = "1"
                    AND b-polcom.product    = polcom.product
                    AND b-polcom.policy_no  = polcom.policy_no
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF  NOT AVAILABLE b-polcom THEN DO:
        IF LOCKED b-POLCOM THEN DO:
           UNDO REPL-POL, RETRY.
        END.
        ELSE do:
           UNDO REPL-POL, RETURN "Original Contract is not available !".
        END.   
    END.
    /*ASSIGN b-polcom.rec_type = "2".*/
    /***/
    ASSIGN B-POLCOM.Rec_Type = "2" NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
       li_i = 2.
       REPEAT:
           li_i = li_i + 1.
           FIND X-POLCOM WHERE X-POLCOM.Rec_Type   = STRING(li_i)
                           AND X-POLCOM.Product    = B-POLCOM.Product
                           AND X-POLCOM.Policy_No  = B-POLCOM.Policy_No
                           AND X-POLCOM.Policy_Seq = B-POLCOM.Policy_Seq NO-LOCK NO-ERROR.
           IF NOT AVAIL X-POLCOM THEN LEAVE.
       END.
       FIND X-POLCOM WHERE X-POLCOM.Rec_Type   = "2"
                       AND X-POLCOM.Product    = B-POLCOM.Product
                       AND X-POLCOM.Policy_No  = B-POLCOM.Policy_No
                       AND X-POLCOM.Policy_Seq = B-POLCOM.Policy_Seq EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAIL X-POLCOM THEN
           X-POLCOM.Rec_Type = STRING(li_i).
       ASSIGN B-POLCOM.Rec_Type = "2".
    END.
    /****/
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
           B-SMAALP.AMND_DATA = ""
           B-SMAALP.Lstupd = TODAY.
        
    ASSIGN POLCOM.Rec_Type      = "1"
           polcom.status_code   = "I"
           polcom.inception     = polcom.firstInception
           POLCOM.Status_Date   = TODAY
           POLCOM.Issued        = TODAY
           POLCOM.OtherData     = "".
           

    ASSIGN smaalp.plamd  = no
           SMAALP.Lstupd = TODAY.

    /* update new R/I cession */
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAIL PRODUCT THEN UNDO REPL-POL, RETURN "PRODUCT is not available !".

    /*FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
    IF NOT AVAILABLE POLGEN THEN DO:
       IF LOCKED POLGEN THEN
          UNDO REPL-POL, RETURN "GEN-LOCKED".
       UNDO REPL-POL, RETURN "GEN-MISSING".
    END.
    ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen + 1
           POLGEN.End_SeqGen = LI_EndorsNo.*/

    ASSIGN LI_EndorsNo       = POLCOM.endors_no.

    FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                       AND CESSION.Policy_No = POLCOM.Policy_No
                       AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                       AND CESSION.Rec_Type  < "2" NO-LOCK:
       ASSIGN LR_RECID = RECID(CESSION).
       FIND B-CESSION WHERE RECID(B-CESSION) = LR_RECID
                      EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
       IF NOT AVAILABLE B-CESSION THEN DO:
          IF LOCKED B-CESSION THEN
             UNDO REPL-POL, RETURN "CESSION-LOCKED".
          UNDO REPL-POL, RETURN "CESSION-MISSING".
       END.
       ASSIGN B-CESSION.Rec_Type   = "1"                /* Policy */
              B-CESSION.Created_On = TODAY
              B-CESSION.EndorsNo   = LI_EndorsNo.
       FIND B-CESSION WHERE RECID(B-CESSION) = LR_RECID NO-LOCK NO-ERROR.
    END.

    /******* UPDATE FACULTATIVE Cessions if Any *******************/
    FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                      AND FACESS.FCStatus  = "3":    /* Confirmed */
        ASSIGN FACESS.FCStatus   = "5"                  /* Issued */
               FACESS.StatusDate = TODAY.
    END.

    /* UPDATE OLD INSURED*/
    FOR EACH ALPINS  WHERE ALPINS.POL_SERNO  = B-POLCOM.POL_SERNO NO-LOCK,
        EACH INSURED WHERE INSURED.Product   = B-POLCOM.Product
                       AND INSURED.Policy_No = B-POLCOM.Policy_No
                       AND INSURED.PIN       = alpins.pin :
        ASSIGN INSURED.InsStatus = "2".    /* Not Covered */
    END.
    /* UPDATE NEW INSURED*/
    FOR EACH ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
        FIND INSURED WHERE INSURED.Product = POLCOM.Product
                       AND INSURED.Policy_No = POLCOM.Policy_No
                       AND INSURED.PIN       = alpins.pin /*B-POLCOM.InsPIN*/
                       NO-WAIT NO-ERROR.
        IF NOT AVAILABLE INSURED THEN DO:
            CREATE INSURED.
            ASSIGN INSURED.Product   = POLCOM.Product
                   INSURED.Policy_No = POLCOM.Policy_No
                   INSURED.PIN       = alpins.pin
                   INSURED.CertNo    = 0
                   INSURED.Dep_no    = 0.
        END.
        ASSIGN INSURED.InsStatus = "1".                /* Covered */
    END.

    RELEASE POLCOM.
END. /* Transaction */

RETURN "".
