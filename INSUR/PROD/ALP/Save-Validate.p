/************************************************************************************************************
    Purpose: Save The Kynetic Tables And Do The Calculation
************************************************************************************************************/
DEF INPUT PARAMETER PC_TABDIS       AS CHAR     NO-UNDO.

DEF VAR PC_MESSAGE      AS CHAR     NO-UNDO.
DEF VAR PI_NUMBER       AS INT      NO-UNDO.
DEF VAR LC_PROG         AS CHAR     NO-UNDO.
DEF VAR LC_msg          AS CHAR     NO-UNDO.

DEFINE SHARED TEMP-TABLE T-POLSPCL      NO-UNDO LIKE POLSPCL. /*SH*/
DEFINE SHARED TEMP-TABLE T-POLCOM       NO-UNDO LIKE POLCOM.
{INSUR\PROD\ALP\kyn-smaalp.i}
{INSUR\PROD\ALPSTR.I "SHARED"}

FIND FIRST T-POLSPCL NO-WAIT NO-ERROR. /*SH*/
FIND FIRST T-POLCOM  NO-WAIT NO-ERROR.
FIND FIRST T-SMAALP  NO-WAIT NO-ERROR.
FIND FIRST T-STRALP  NO-WAIT NO-ERROR.

IF PC_TABDIS = "" THEN DO:
    ASSIGN LC_PROG = "INSUR\PROD\ALP\SAVE-" + TRIM(T-STRALP.PrefixCode) + ".P".
    
    RUN VALUE(LC_PROG).
    IF RETURN-VALUE <> "" THEN DO:
       ASSIGN LC_msg = RETURN-VALUE.
       RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,LC_msg).
       RUN util\viewedit.w("Errors Occured While Saving","Please correct these errors before saving",LC_msg).
       RETURN LC_msg.
    END.
  
    /*ASSIGN LL_RECMODIFIED = NO.*/
    RUN INSUR\PROD\ALP\KYN-VAL.P("",OUTPUT PC_MESSAGE).
    IF PC_MESSAGE <> ""  THEN DO:
       ASSIGN LC_msg = PC_MESSAGE.
       RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,LC_msg).
       RUN util\viewedit.w("Errors Occured after Saving","Please correct these errors ",PC_MESSAGE).
       RETURN LC_msg.
    END.
    
    /***** we have to remove the set-wait-state in precompute!!!!!!!!! **********/
        RUN INSUR\PROD\ALP\PRECOMPUT.P(T-POLCOM.Pol_SerNo,TRUE,"","1").
        IF RETURN-VALUE <> "" THEN DO:
           ASSIGN LC_msg = RETURN-VALUE.
           RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,LC_msg).
           RUN util\viewedit.w("Errors Occured While Computing Technical data","Please correct these errors then try again",LC_msg).
           RETURN LC_msg.
        END.
    RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,"").
END.
ELSE DO:
    CASE PC_TABDIS:
        WHEN "FUNDS" THEN DO:
            FIND SMAALP WHERE SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo 
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE SMAALP THEN DO:
                IF LOCKED SMAALP THEN MESSAGE "Subject Mattered Assured Is Locked".
                ELSE MESSAGE "Subject Mattered Assured Is Not Available".
                RETURN "ERROR".
            END.
            ASSIGN smaalp.PrmFnd = T-smaalp.PrmFnd
                   smaalp.BstFnd = T-smaalp.BstFnd.
        END.
        WHEN "BENEFICIARY" THEN DO:
            /*SH*/
            FIND POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLSPCL.Pol_SerNo 
                           AND POLSPCL.RecType   = T-POLSPCL.RecType
                           AND POLSPCL.RecNo     = T-POLSPCL.RecNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAIL POLSPCL THEN DO:
                IF LOCKED POLSPCL THEN MESSAGE "Subject Mattered Assured Is Locked".
                ELSE MESSAGE "Subject Mattered Assured Is Not Available".
                RETURN "ERROR".
            END.

            FIND SMAALP WHERE SMAALP.Pol_SerNo = T-SMAALP.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAIL SMAALP THEN DO:
                IF LOCKED SMAALP THEN MESSAGE "Subject Mattered Assured Is Locked".
                ELSE MESSAGE "Subject Mattered Assured Is Not Available".
                RETURN "ERROR".
            END.

            ASSIGN POLSPCL.Details  = T-POLSPCL.Details
                   SMAALP.BenfCvbl  = T-SMAALP.BenfCvbl 
                   SMAALP.Amnd_Data = T-SMAALP.Amnd_Data.
            /*SH*/
        END.
    END CASE.
END.
RETURN "".
