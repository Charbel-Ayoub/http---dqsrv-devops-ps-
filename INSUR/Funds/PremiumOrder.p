/* =======================================================================
      FILE: insur\Funds\PremiumOrder.p
   PURPOSE: Place Order based on Premiums and Fund Distributions.
    AUTHOR: A.El-Khoury
==========================================================================*/
DEF PARAMETER BUFFER UNPAID FOR UNPAID.
{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
{insur\funds\placeorder.i}
DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR NO-UNDO.
DEF VAR LC_FLT_SEQ      AS INT  NO-UNDO.
DEF VAR LC_PRDWRK       AS CHAR NO-UNDO.
DEF VAR LD_DRGFEES      AS DEC  NO-UNDO.
DEF VAR LD_OPAMT        AS DEC  NO-UNDO.
DEF VAR LD_CostAmt      AS DEC  NO-UNDO.
DEF VAR LD_OPdate       AS DATE NO-UNDO.
DEF VAR Lc_feesstruc    AS CHAR NO-UNDO.
DEF VAR LD_FEESAMT      AS DEC  NO-UNDO.
DEF VAR Ld_feescom      AS DEC  NO-UNDO.
DEF VAR LD_AMT          AS DEC  NO-UNDO.
DEF VAR LC_ListFund     AS CHAR NO-UNDO.
DEF VAR LC_ListPct      AS CHAR NO-UNDO.
DEF VAR LC_FRQ          AS CHAR NO-UNDO.
DEF VAR LC_VARFEES      AS CHAR NO-UNDO.
DEF VAR LC_VARDRG       AS CHAR NO-UNDO.
DEF VAR LC_ACCKEYTYP    AS CHAR NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.

IF NOT AVAILABLE UNPAID OR 
   UNPAID.Prm_Status <> "P" OR 
   UNPAID.PaidFC <= 0 THEN RETURN "".
FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo no-lock no-error.
IF NOT AVAILABLE SUBFYL THEN RETURN "".
IF SUBFYL.FC_Net <= 0  THEN RETURN "".
FIND POLCOM WHERE POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "".
FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
IF NOT AVAILABLE SMAALP THEN RETURN "".

    ASSIGN LC_ListFund = DQ-LOOKUP("I/Fund",UNPAID.OtherData,"",":|").
    IF LC_ListFund <> "" THEN DO:
       ASSIGN LC_ListPct  = REPLACE( ENTRY(2,LC_ListFund,";") , "," , "|" )
              LC_ListFund = REPLACE( ENTRY(1,LC_ListFund,";") , "," , "|" )
              LC_FRQ      = "I"
              LC_VARFEES  = "IrregularPrmFees"
              LC_VARDRG   = "DscIrregularPrmFees"
              .
    END.
    ELSE DO:     
       ASSIGN LC_ListFund = REPLACE( ENTRY(3,smaalp.PrmFnd,"|") , "," , "|" )
              LC_ListPct  = REPLACE( ENTRY(4,smaalp.PrmFnd,"|") , "," , "|" )
              LC_FRQ      = POLCOM.Pay_Frq
              LC_VARFEES  = (IF LC_FRQ = "S" THEN "SinglePrmFees"    ELSE "RegularPrmFees")
              LC_VARDRG   = (IF LC_FRQ = "S" THEN "DscSinglePrmFees" ELSE "DscRegularPrmFees")
              .
    END.
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LC_FLT_SEQ).
    LC_ACCKEYTYP = (IF LC_FRQ = "I" THEN "BST" ELSE "PRM").
    RUN Lib\GetOrderKey.p (INPUT-OUTPUT LC_ACCKEYTYP,OUTPUT LC_work).

    ASSIGN LC_ACCKEY  = TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO))
           LC_ACCKEY  = LC_ACCKEY + "/" + LC_ACCKEYTYP
           LC_PRDWRK  = LC_PRDSTR + "/" + TRIM(STRING(POLCOM.POL_SERNO)) + "/" + SMAALP.PolDeroga
           LD_OPAMT   = SUBFYL.FC_Net
           LD_CostAmt = UNPAID.PaidFC - SUBFYL.FC_Net
           LD_OPdate  = UNPAID.PaidDate.  /*TODAY*/
    FOR EACH Placeorder:
        DELETE Placeorder.
    END.
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TODAY
               Placeorder.PLORD_ACCKEY       = LC_ACCKEY
               Placeorder.PLORD_ACCCUR       = POLCOM.CUR_CODE
               Placeorder.PLORD_PIN          = POLCOM.PIN
               Placeorder.PLORD_PRODUCT      = LC_PRDSTR
               Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
               Placeorder.PLORD_TRNSTYP      = "1"
               Placeorder.PLORD_DETTRNSACT   = "P"
               Placeorder.PLORD_LIBELE       = "Premium Settlement"
               Placeorder.PLORD_OPDATE       = LD_OPdate
               Placeorder.PLORD_OPDATEFIX    = "Y"
               Placeorder.PLORD_AMOUNT       = LD_OPAMT + LD_CostAmt
               Placeorder.PLORD_AMTCUR       = POLCOM.CUR_CODE
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = 0
               Placeorder.PLORD_FUNDS        = "#IA#"
               Placeorder.PLORD_FUNDPCT      = "100|".
        IF LD_CostAmt > 0 THEN DO:
            Create Placeorder.
            Assign Placeorder.PLORD_DATE         = TODAY
                   Placeorder.PLORD_ACCKEY       = LC_ACCKEY
                   Placeorder.PLORD_ACCCUR       = POLCOM.CUR_CODE
                   Placeorder.PLORD_ALT_ACCKEY   = "#FA_COST#"
                   Placeorder.PLORD_PIN          = POLCOM.PIN
                   Placeorder.PLORD_PRODUCT      = LC_PRDSTR
                   Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
                   Placeorder.PLORD_TRNSTYP      = "1"
                   Placeorder.PLORD_DETTRNSACT   = "S"
                   Placeorder.PLORD_LIBELE       = "Cost on Premium Settlement"
                   Placeorder.PLORD_OPDATE       = LD_OPdate
                   Placeorder.PLORD_OPDATEFIX    = "Y"
                   Placeorder.PLORD_AMOUNT       = LD_CostAmt
                   Placeorder.PLORD_AMTCUR       = POLCOM.CUR_CODE
                   Placeorder.PLORD_UNITS        = 0
                   Placeorder.PLORD_FEESADJ      = 0
                   Placeorder.PLORD_FUNDS        = "#IA#"
                   Placeorder.PLORD_FUNDPCT      = "100|"
                   PLACEORDER.PLORD_FISCAL       = "SAME".
        END.       
        RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK,LC_FLT_SEQ,LC_VARFEES,POLCOM.CUR_CODE,output Lc_feesstruc).
        if return-value <> "" THEN ASSIGN Lc_feesstruc = "".
        RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK,LC_FLT_SEQ,LC_VARDRG,POLCOM.CUR_CODE,output LD_DRGFEES).
        
        ASSIGN LD_FEESAMT = 0.
        RUN INSUR\COMPUTEDRGFEES.P (LD_OPAMT,LD_DRGFEES,Lc_feesstruc, 2,OUTPUT Ld_FeesAmt,OUTPUT Ld_feescom).
        IF RETURN-VALUE = "" AND Ld_FeesAmt > 0 THEN DO:
            Create Placeorder.
            Assign Placeorder.PLORD_DATE         = TODAY
                   Placeorder.PLORD_ACCKEY       = LC_ACCKEY
                   Placeorder.PLORD_ACCCUR       = POLCOM.CUR_CODE
                   Placeorder.PLORD_ALT_ACCKEY   = "#FA_SETL#"
                   Placeorder.PLORD_PIN          = POLCOM.PIN
                   Placeorder.PLORD_PRODUCT      = LC_PRDSTR
                   Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
                   Placeorder.PLORD_TRNSTYP      = "1"
                   Placeorder.PLORD_DETTRNSACT   = "S"
                   Placeorder.PLORD_LIBELE       = "Fees on Net Premium Settlement"
                   Placeorder.PLORD_OPDATE       = LD_OPdate
                   Placeorder.PLORD_OPDATEFIX    = "Y"
                   Placeorder.PLORD_AMOUNT       = Ld_FeesAmt
                   Placeorder.PLORD_AMTCUR       = POLCOM.CUR_CODE
                   Placeorder.PLORD_UNITS        = 0
                   Placeorder.PLORD_FEESADJ      = Ld_feescom
                   Placeorder.PLORD_FUNDS        = "#IA#"
                   Placeorder.PLORD_FUNDPCT      = "100|"
                   PLACEORDER.PLORD_FISCAL       = "SAME".
        END.       
        ASSIGN LD_AMT = LD_OPAMT - Ld_FeesAmt.
 
        RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK,LC_FLT_SEQ,"DscAskFees",POLCOM.CUR_CODE,output LD_DRGFEES).
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TODAY
               Placeorder.PLORD_ACCKEY       = LC_ACCKEY
               Placeorder.PLORD_ACCCUR       = POLCOM.CUR_CODE
               Placeorder.PLORD_PIN          = POLCOM.PIN
               Placeorder.PLORD_PRODUCT      = LC_PRDSTR
               Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
               Placeorder.PLORD_TRNSTYP      = "1"
               Placeorder.PLORD_DETTRNSACT   = "P"
               Placeorder.PLORD_LIBELE       = ""
               Placeorder.PLORD_OPDATE       = LD_OPdate
               Placeorder.PLORD_OPDATEFIX    = "N"
               Placeorder.PLORD_AMOUNT       = LD_AMT
               Placeorder.PLORD_AMTCUR       = POLCOM.CUR_CODE
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = LD_DRGFEES
               Placeorder.PLORD_FUNDS        = LC_ListFund
               Placeorder.PLORD_FUNDPCT      = LC_ListPct
               PLACEORDER.PLORD_FISCAL       = "SAME".
        RELEASE Placeorder.
        
        /*******************/
        RUN Insur\Funds\Placeorder.p.
        IF RETURN-VALUE <> "" THEN DO:
           /*MESSAGE RETURN-VALUE.*/
           UNDO, RETURN RETURN-VALUE.
        END.
        /******************/
    END.  /*TRANSACTION*/
RETURN "".
