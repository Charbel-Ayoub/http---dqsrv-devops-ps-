/************************************************************************
PURPOSE:TO PLACEORDER FOR APS SRV LOAN
************************************************************************/

{insur\funds\placeorder.i "NEW"}
{INSUR\prod\alp\transactions\ULPTRANS.I}

DEF VAR LC_work         AS CHAR NO-UNDO. 
DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR NO-UNDO.
DEF VAR LC_FLT_SEQ      AS INT  NO-UNDO.
DEF VAR LD_OPdate       AS DATE NO-UNDO.
DEF VAR LD_OPAMT        AS DEC  NO-UNDO.
DEF VAR LD_OPUNITS      AS DEC  NO-UNDO.
DEF VAR LC_PRDWRK       AS CHAR NO-UNDO.
DEF VAR LD_DRGFEES      AS DEC  NO-UNDO.
DEF VAR LC_ListFund     AS CHAR NO-UNDO.
DEF VAR LC_ListPct      AS CHAR NO-UNDO.
DEF VAR LC_ACCKEYTYP    AS CHAR NO-UNDO.
DEF VAR LD_CostAmt      AS DEC  NO-UNDO.
DEF VAR Lc_feesstruc    AS CHAR NO-UNDO.
DEF VAR Lc_crdtsetl     AS CHAR NO-UNDO.
DEF VAR LD_FEESAMT      AS DEC  NO-UNDO.
DEF VAR Ld_feescom      AS DEC  NO-UNDO.
DEF VAR LD_AMT          AS DEC  NO-UNDO.
DEF VAR LC_FRQ          AS CHAR NO-UNDO.
DEF VAR LC_VARFEES      AS CHAR NO-UNDO.
DEF VAR LC_VARDRG       AS CHAR NO-UNDO.
DEF VAR LC_LIBELLE      AS CHAR NO-UNDO.
DEF VAR LC_HDRLIST      AS CHAR NO-UNDO.
DEF VAR LC_REF          AS CHAR NO-UNDO.
DEF VAR ll_surtrns      AS LOG  NO-UNDO.

DEF BUFFER T-POLCOM FOR POLCOM.
DEF BUFFER ULPTRANS FOR ULPTRANS.
FOR EACH Placeorder:
    DELETE Placeorder.
END.

PLACE_ORDER:
DO TRANSACTION
        ON ERROR  UNDO PLACE_ORDER, RETURN "ERROR-1"
        ON ENDKEY UNDO PLACE_ORDER, RETURN "ERROR-2"
        ON STOP   UNDO PLACE_ORDER, RETURN "ERROR-3"
        ON QUIT   UNDO PLACE_ORDER, RETURN "ERROR-4":
    FOR EACH TT-ULPTRANS:
        
        FIND T-POLCOM WHERE T-POLCOM.POL_SERNO = TT-ULPTRANS.POL_SERNO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE T-POLCOM THEN UNDO PLACE_ORDER, RETURN "NO-POLCOM".
        FIND SMAALP WHERE SMAALP.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE SMAALP THEN UNDO PLACE_ORDER,RETURN "SMAALP RECORD NOT FOUND".
        ASSIGN LC_ACCKEYTYP = TT-ULPTRANS.Acc_Type
               ll_surtrns = (TT-ULPTRANS.Trn_Type = "9" OR TT-ULPTRANS.Trn_Type = "C").
/* MESSAGE "do placeorder: " SKIP "ll_surtrns: " ll_surtrns SKIP "TT-ULPTRANS.Trn_Type: " TT-ULPTRANS.Trn_Type.  */
        /*CASE TT-ULPTRANS.Trn_Type:
            WHEN "W" THEN DO:
                ASSIGN LC_LIBELLE = "Automatic Premium Settelment".
            END.
            WHEN "9" THEN DO:
                ASSIGN LC_LIBELLE = "Surrender".
            END.
        END CASE.*/
        
        FIND CODES WHERE CODES.TBL_NAME = "_TRANS-CODE"
                     AND CODES.CODE     = TT-ULPTRANS.Trn_Type
                   NO-LOCK NO-ERROR.
        IF AVAILABLE CODES THEN ASSIGN LC_LIBELLE = CODES.Eng_Full.
        ELSE ASSIGN LC_LIBELLE = "".
        
        RUN PRE_PLACEORDER.
        IF RETURN-VALUE <> "" THEN UNDO PLACE_ORDER, RETURN RETURN-VALUE.
    END.

    RUN Insur\Funds\Placeorder.p.
    IF RETURN-VALUE <> "" THEN DO:
       UNDO, RETURN RETURN-VALUE.
    END.
    FOR EACH PLACEORDER NO-LOCK:
        ASSIGN LC_REF = " #O" + PLACEORDER.PLORD_FISCAL       + "-" + 
                        PLACEORDER.PLORD_Station + "-" + STRING(PLACEORDER.PLORD_OrdNo).
        IF INDEX(LC_HDRLIST,LC_REF) = 0 THEN
            ASSIGN LC_HDRLIST = LC_HDRLIST + " #O" +  PLACEORDER.PLORD_FISCAL       + "-" + 
                                PLACEORDER.PLORD_Station + "-" + STRING(PLACEORDER.PLORD_OrdNo) .
    END.
    RUN UPDATE_ULPTRANS.
    IF RETURN-VALUE <> "" THEN UNDO PLACE_ORDER, RETURN "UPD-ULPTRANS".

RETURN "".
END. /*TRANSACTION*/

PROCEDURE PRE_PLACEORDER:
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR-5"
        ON ENDKEY UNDO, RETURN "ERROR-6"
        ON STOP   UNDO, RETURN "ERROR-7"
        ON QUIT   UNDO, RETURN "ERROR-8":
        
            RUN INSUR\PROD\GETFLEETPRD.P (BUFFER T-POLCOM, OUTPUT LC_PRDSTR, OUTPUT LC_FLT_SEQ).
            IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Could not find U/W Strategy".
            ASSIGN LC_PRDWRK  = (LC_PRDSTR + "/" + TRIM(STRING(T-POLCOM.POL_SERNO)) + "/" + SMAALP.PolDeroga)
                   LC_ListFund = TT-ULPTRANS.Fund_out
                   LC_VARDRG   = ""
                   LD_DRGFEES  = 0.

            /*RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK,LC_FLT_SEQ,LC_VARDRG,T-POLCOM.CUR_CODE,output LD_DRGFEES).
            IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Could not find ALPGETSTR".*/
            RUN Lib\GetOrderKey.p (INPUT-OUTPUT LC_ACCKEYTYP,OUTPUT LC_work).
            ASSIGN LC_ListPct  = ENTRY(2,TT-ULPTRANS.Fund_out,"|")  
                   LC_ListFund = ENTRY(1,TT-ULPTRANS.Fund_out,"|")  
                   LC_ACCKEY  = TRIM(T-POLCOM.PRODUCT) + "/" + TRIM(STRING(T-POLCOM.POLICY_NO))
                   LC_ACCKEY  = LC_ACCKEY  + "/" + LC_ACCKEYTYP
                   LD_OPAMT   = TT-ULPTRANS.Trn_Amount
                   LD_OPUNITS = TT-ULPTRANS.Trn_Fees
                   LD_OPdate  = TT-ULPTRANS.TRN_VDATE.

                    IF LD_OPAMT > 0 THEN DO:
                       RUN PLC_ORD("IA","P").
                       IF TT-ULPTRANS.Surr_out_Acc <> "3" OR 
                          (NOT ll_surtrns /*TT-ULPTRANS.Trn_Type <> "9"*/ AND TT-ULPTRANS.Trn_Type <> "A") THEN 
                          RUN PLC_ORD("FUND","P").
                    END.
                    ELSE DO:
                       IF TT-ULPTRANS.Surr_out_Acc <> "3" OR 
                          (NOT ll_surtrns /*TT-ULPTRANS.Trn_Type <> "9"*/ AND TT-ULPTRANS.Trn_Type <> "A") THEN 
                          RUN PLC_ORD("FUND","S").
                        RUN PLC_ORD("IA","S").
                    END.
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE PLC_ORD:
    DEFINE INPUT PARAMETER PFUNDTYPE AS CHAR NO-UNDO.
    DEFINE INPUT PARAMETER PTRNSTYPE AS CHAR NO-UNDO.
    
    DEFINE VAR LC_VARFEES AS CHAR NO-UNDO.

    IF  PFUNDTYPE = "IA" THEN DO:
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TODAY
               Placeorder.PLORD_ACCKEY       = LC_ACCKEY
               Placeorder.PLORD_ACCCUR       = T-POLCOM.CUR_CODE
               Placeorder.PLORD_PIN          = T-POLCOM.PIN
               Placeorder.PLORD_PRODUCT      = LC_PRDSTR
               Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
               Placeorder.PLORD_TRNSTYP      = TT-ULPTRANS.Trn_Type
               Placeorder.PLORD_DETTRNSACT   = PTRNSTYPE
               Placeorder.PLORD_LIBELE       = LC_LIBELLE
               Placeorder.PLORD_OPDATE       = LD_OPdate
               Placeorder.PLORD_OPDATEFIX    = "Y"
               Placeorder.PLORD_AMOUNT       = ABS(LD_OPAMT)
               Placeorder.PLORD_AMTCUR       = T-POLCOM.CUR_CODE
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = 0
               PLACEORDER.PLORD_REFER        = tt-ULPTRANS.ReferCode
               PLACEORDER.PLORD_SERIAL       = tt-ULPTRANS.SerialNo
               Placeorder.PLORD_FUNDS        = "#IA#"
               PLACEORDER.PLORD_FISCAL       = "SAME".
               Placeorder.PLORD_FUNDPCT      = "100|".
    END.
    IF  PFUNDTYPE <> "IA" THEN DO:
        ASSIGN LC_VARFEES = (IF PTRNSTYPE = "P" THEN "DscAskFees" ELSE "DscPurFees").
        RUN INSUR\PROD\ALPGETSTR.P (LC_PRDWRK,LC_FLT_SEQ,LC_VARFEES,T-POLCOM.CUR_CODE,output LD_DRGFEES).
        IF RETURN-VALUE <> "" THEN ASSIGN LD_DRGFEES = 0. /*UNDO ,RETURN "Could not find ALPGETSTR".*/
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = TODAY
               Placeorder.PLORD_ACCKEY       = LC_ACCKEY
               Placeorder.PLORD_ACCCUR       = T-POLCOM.CUR_CODE
               Placeorder.PLORD_PIN          = T-POLCOM.PIN
               Placeorder.PLORD_PRODUCT      = LC_PRDSTR
               Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
               Placeorder.PLORD_TRNSTYP      = TT-ULPTRANS.Trn_Type
               Placeorder.PLORD_DETTRNSACT   = PTRNSTYPE
               Placeorder.PLORD_LIBELE       = LC_LIBELLE
               Placeorder.PLORD_OPDATE       = LD_OPdate
               Placeorder.PLORD_OPDATEFIX    = (IF NOT ll_surtrns /*TT-ULPTRANS.Trn_Type <> "9"*/ THEN "N" ELSE "P")
               Placeorder.PLORD_AMOUNT       = (IF TT-ULPTRANS.Surr_out_Acc = "2" AND TT-ULPTRANS.Trn_Type = "9" THEN 0 ELSE ABS(LD_OPAMT))
               Placeorder.PLORD_AMTCUR       = T-POLCOM.CUR_CODE
               Placeorder.PLORD_UNITS        = (IF TT-ULPTRANS.Surr_out_Acc = "2" AND TT-ULPTRANS.Trn_Type = "9" THEN abs(LD_OPUNITS) ELSE 0)
               PLACEORDER.PLORD_REFER        = tt-ULPTRANS.ReferCode
               PLACEORDER.PLORD_SERIAL       = tt-ULPTRANS.SerialNo
               Placeorder.PLORD_FEESADJ      = LD_DRGFEES
               Placeorder.PLORD_FUNDS        = LC_ListFund
               Placeorder.PLORD_FUNDPCT      = LC_ListPct
               PLACEORDER.PLORD_FISCAL       = "SAME".
    END.
    RELEASE Placeorder.
    RETURN "".
END PROCEDURE.

PROCEDURE UPDATE_ULPTRANS:
FOR EACH TT-ULPTRANS:
    FIND ULPTRANS WHERE ULPTRANS.Trn_Type    = TT-ULPTRANS.Trn_Type 
                    AND ULPTRANS.Trn_Fiscal  = TT-ULPTRANS.Trn_Fiscal
                    AND ULPTRANS.Trn_refer   = TT-ULPTRANS.Trn_refer
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE ULPTRANS THEN DO:
        IF LOCKED ULPTRANS THEN RETURN "ULPTRANS-LOCKED".
        ELSE NEXT.
    END.

    ASSIGN ULPTRANS.TRN_HDR      = trim(ULPTRANS.TRN_HDR + LC_HDRLIST)
           ULPTRANS.trn_status   = "P"
           ULPTRANS.trn_rectyp   = "3".
    ASSIGN tt-ULPTRANS.TRN_HDR      = trim(tt-ULPTRANS.TRN_HDR + LC_HDRLIST)
           tt-ULPTRANS.trn_status   = "P"
           tt-ULPTRANS.trn_rectyp   = "3".

END.
END PROCEDURE.
