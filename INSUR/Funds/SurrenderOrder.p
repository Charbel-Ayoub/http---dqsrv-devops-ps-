/* =======================================================================
      FILE: insur\Funds\SurrenderOrder.p
   PURPOSE: Place Order based on Premiums and Fund Distributions.
    AUTHOR: A.El-Khoury
==========================================================================*/
DEF PARAMETER BUFFER UNPAID FOR UNPAID.
{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
{insur\funds\placeorder.i}
DEF BUFFER B-ULPTRANS   FOR ULPTRANS.
DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR     NO-UNDO.
DEF VAR LC_FLT_SEQ      AS INT      NO-UNDO.
DEF VAR LD_OPAMT        AS DEC      NO-UNDO.
DEF VAR LR_RECID        AS RECID    NO-UNDO.
DEF VAR LC_REF          AS CHAR     NO-UNDO.
DEF VAR li_work         AS INT      NO-UNDO.
DEF VAR LC_FUND         AS CHAR     NO-UNDO.

RETURN "".

IF NOT AVAILABLE UNPAID OR 
   UNPAID.ReferCode <> "SRV#" OR
   UNPAID.Prm_Status <> "P" OR 
   UNPAID.PaidFC > 0 THEN RETURN "".
LC_REF = "#U" + TRIM(STRING(UNPAID.SerialNo)).
FOR EACH ulptrans WHERE ULPTRANS.TRN_HDR CONTAINS LC_REF NO-LOCK:
    LR_RECID = RECID(ULPTRANS).
    LEAVE.
END.
IF LR_RECID = ? THEN RETURN "".
FIND ULPTRANS WHERE RECID(ULPTRANS) = LR_RECID NO-LOCK NO-ERROR.
FIND POLCOM WHERE POLCOM.POL_SERNO = ULPTRANS.Pol_SerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "".

    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LC_FLT_SEQ).
    ASSIGN LC_ACCKEY = trim(ULPTRANS.Product) + "/" + trim(string(ULPTRANS.Policy_No))
           LD_OPAMT  = abs(UNPAID.PaidFC).
    FOR EACH Placeorder:
        DELETE Placeorder.
    END.
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
        FIND B-ULPTRANS WHERE RECID(B-ULPTRANS) = LR_RECID EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-ULPTRANS THEN DO:
           UNDO, RETURN "TRANSACTION NOT FOUND".
        END.
        
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TODAY
               Placeorder.PLORD_ACCKEY       = LC_ACCKEY
               Placeorder.PLORD_ACCCUR       = unpaid.CUR_CODE
               Placeorder.PLORD_PIN          = ULPTRANS.PIN
               Placeorder.PLORD_PRODUCT      = LC_PRDSTR
               Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
               Placeorder.PLORD_TRNSTYP      = "T"
               Placeorder.PLORD_DETTRNSACT   = "S"
               Placeorder.PLORD_LIBELE       = "Transfer A/c" 
               Placeorder.PLORD_OPDATE       = UNPAID.PaidDate
               Placeorder.PLORD_OPDATEFIX    = "Y"
               Placeorder.PLORD_AMOUNT       = LD_OPAMT
               Placeorder.PLORD_AMTCUR       = unpaid.CUR_CODE
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = 0
               Placeorder.PLORD_FUNDS        = "#IA#"
               Placeorder.PLORD_FUNDPCT      = "100|".

        /*******************/
        RUN Insur\Funds\Placeorder.p.
        IF RETURN-VALUE <> "" THEN DO:
           /*MESSAGE RETURN-VALUE.*/
           UNDO, RETURN "ERROR".
        END.
        /******************/
        RUN INSUR\FUNDS\GET_IA_FUND.P (LC_PRDSTR,LC_FLT_SEQ,unpaid.CUR_CODE, OUTPUT LC_FUND).
        IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
        RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",ULPTRANS.PIN, LC_ACCKEY,LC_FUND,unpaid.CUR_CODE,TODAY,LD_OPAMT).
        IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.

        ASSIGN li_work = lookup(LC_REF,B-ulptrans.trn_HDR," ")
               ENTRY(LI_WORK,B-ulptrans.trn_SHDR) = "3".
        IF B-ulptrans.trn_SHDR = SUBSTR(FILL(",3",NUM-ENTRIES(B-ulptrans.trn_HDR," ")),2) THEN 
           ASSIGN B-ulptrans.trn_rectyp = "3".

    END.  /*TRANSACTION*/
RETURN "".
