/* Switching from one fund to other funds */
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT PARAMETER PC_FUNDLIST   AS CHAR      NO-UNDO.
DEF INPUT PARAMETER PC_FUNDPRCT   AS CHAR      NO-UNDO.
DEF INPUT PARAMETER PC_FROMFUND   AS CHAR      NO-UNDO.
DEF INPUT PARAMETER PD_TRANSFER   AS DEC       NO-UNDO.
DEF INPUT PARAMETER Plibelle      AS CHAR      NO-UNDO.
DEF INPUT PARAMETER PC_AccKeyType AS CHAR      NO-UNDO.

{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
{insur\funds\placeorder.i "NEW"}
{INSUR\prod\alp\transactions\ULPTRANS.I}


DEFINE NEW SHARED TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.

DEF VAR PD_SOPAMOUNT    AS DEC      NO-UNDO.
DEF VAR LC_FUNDCODE     AS CHAR     NO-UNDO.
DEF VAR LC_ListPct      AS CHAR     NO-UNDO.
DEF VAR LC_LISTFUND     AS CHAR     NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.
DEF VAR LC_ACCKEYTYP    AS CHAR     NO-UNDO.
DEF VAR LD_OPAMT        AS DEC      NO-UNDO.
DEF VAR LD_OPdate       AS DATE     NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR     NO-UNDO.
DEF VAR LC_FLT_SEQ      AS INT      NO-UNDO.
DEF VAR li_seq          AS INT      NO-UNDO.
DEF VAR LC_work         AS CHAR     NO-UNDO.
DEF VAR RUN-DATE        AS DATE INIT TODAY  NO-UNDO.
DEF VAR LD_GOPAMT       AS DEC      NO-UNDO.
DEF VAR LI_I            AS INT      NO-UNDO.
DEF VAR LI_NB           AS INT INIT 2 NO-UNDO.
DEF VAR PC_LSTFND       AS CHAR     NO-UNDO.
DEF VAR LI_SERIALNO     AS INT      NO-UNDO.
DEF VAR LC_REFERNO      AS CHAR     NO-UNDO.
DEF VAR LC_LSTCUR       AS CHAR     NO-UNDO.
DEF VAR LD_SALUNIT      AS DEC      NO-UNDO.
DEF VAR LD_PURUNIT      AS DEC      NO-UNDO.
DEF VAR LD_BALUNIT      AS DEC      NO-UNDO.
DEF VAR LD_SALVALUE     AS DEC      NO-UNDO.
DEF VAR LD_PURVALUE     AS DEC      NO-UNDO.
DEF VAR LD_BALVALUE     AS DEC      NO-UNDO.
DEF VAR LD_HoldUNIT     AS DEC      NO-UNDO.
DEF VAR LC_fiscal       AS CHAR     NO-UNDO.
DEF VAR LC_HDRLIST      AS CHAR     NO-UNDO.
DEF VAR LC_REF          AS CHAR     NO-UNDO.

DEF VAR Pc_prod     AS char NO-UNDO.
DEF VAR Pi_prodstr  AS int  NO-UNDO.
DEF VAR Lc_Dealfrq  AS CHAR NO-UNDO.

DEF BUFFER B-ALPSUBS FOR ALPSUBS.
DEF BUFFER B-SMAALP  FOR SMAALP.

TRN-SWI:
DO TRANSACTION
    ON ERROR  UNDO, RETURN "ERROR"
    ON ENDKEY UNDO, RETURN "ERROR"
    ON STOP   UNDO, RETURN "ERROR"
    ON QUIT   UNDO, RETURN "ERROR":   
    
       FIND CURRENT POLCOM NO-LOCK NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "No Policy Record".
            UNDO trn-swi,RETURN "ERROR".
       END.
       IF AVAILABLE POLCOM AND index("IL",POLCOM.STATUS_CODE) = 0 THEN DO:
          Message "Policy not In Force".
          UNDO trn-swi,RETURN "ERROR".
       END.
       FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
       IF NOT AVAILABLE SMAALP THEN DO:
            MESSAGE "No SMAALP Record IS Available".
            UNDO trn-swi,RETURN "ERROR".
       END.
       RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT Lc_FLT_SEQ).
       IF RETURN-VALUE <> "" THEN RETURN "Could not find U/W Strategy".

       ASSIGN LC_REFERNO   = ""
              LI_SERIALNO  = 0
              li_seq       = 0
              LC_fiscal    = "".  

       
       ASSIGN LC_ACCKEYTYP = (PC_AccKeyType).
       RUN Lib\GetOrderKey.p (INPUT-OUTPUT LC_ACCKEYTYP,OUTPUT LC_work).
       
       ASSIGN LC_ACCKEY  = (TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/" + LC_ACCKEYTYP)
              LD_OPdate  = TODAY.

       /*reina*/

       RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT Pc_prod,OUTPUT Pi_prodstr).
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

       FIND PRODFUND WHERE PRODFUND.Product     = Pc_prod AND 
                           PRODFUND.Str_No      = Pi_prodstr AND
                           PRODFUND.FundCode    = PC_FromFund 
                           NO-LOCK NO-ERROR.

       IF NOT AVAILABLE PRODFUND OR PRODFUND.DealingFrq = "" then DO:
          RUN INSUR\PROD\ALPGETSTR.P (Pc_prod,Pi_prodstr,"DealingFrq","",output lc_work).
          if return-value <> "" THEN ASSIGN LC_WORK = "".
          ASSIGN Lc_Dealfrq = LC_WORK.
       END. 
       ELSE DO:
            ASSIGN Lc_Dealfrq = PRODFUND.DealingFrq.
       END.
       /*reina*/

       IF index("I,D",Lc_Dealfrq) = 0 /* <> "D"*/ THEN DO:
           /*original code*/
           ASSIGN LD_OPAMT    = PD_TRANSFER
                  LC_ListPct  = "100|"
                  LC_ListFund = PC_FromFund
                  LC_fiscal   = "SAME".
           RUN PLC_ORD("FUND","S").

           ASSIGN LD_OPAMT    = 0
                  LC_ListPct  = PC_FUNDPRCT
                  LC_ListFund = PC_FUNDLIST
                  LC_fiscal   = "SAME".
                  
           RUN PLC_ORD("FUND","P").
           /**/
       END.
       ELSE DO:

           ASSIGN LD_OPAMT    = 0
              LC_ListPct  = PC_FUNDPRCT
              LC_ListFund = PC_FUNDLIST
              LC_fiscal   = "SAME".
           RUN PLC_ORD("FUND","P").
        
           ASSIGN LD_OPAMT    = PD_TRANSFER
                 LC_ListPct  = "100|"
                 LC_ListFund = PC_FromFund
                 LC_fiscal   = "SAME". 
           RUN PLC_ORD("FUND","S").
       END.


       RUN Insur\Funds\Placeorder.p.
       IF RETURN-VALUE <> "" THEN DO:    
          IF GL_Develop THEN MESSAGE "Fund-swi.p: " RETURN-VALUE.
          UNDO trn-swi, RETURN RETURN-VALUE.
       END.

       FOR EACH PLACEORDER NO-LOCK:
           ASSIGN LC_REF = " #O" + PLACEORDER.PLORD_FISCAL       + "-" + 
                           PLACEORDER.PLORD_Station + "-" + STRING(PLACEORDER.PLORD_OrdNo).
           IF INDEX(LC_HDRLIST,LC_REF) = 0 THEN
               ASSIGN LC_HDRLIST = LC_HDRLIST + " #O" +  PLACEORDER.PLORD_FISCAL       + "-" + 
                                   PLACEORDER.PLORD_Station + "-" + STRING(PLACEORDER.PLORD_OrdNo) .
       END.
       RUN UPDATE_ULPTRANS.
       IF RETURN-VALUE <> "" THEN UNDO trn-swi, RETURN "UPD-ULPTRANS".

END. /*Transaction*/

RETURN "".

PROCEDURE PLC_ORD:
    DEFINE INPUT PARAMETER PFUNDTYPE AS CHAR NO-UNDO.
    DEFINE INPUT PARAMETER PTRNSTYPE AS CHAR NO-UNDO.    
    
    DEFINE VAR LC_VARFEES AS CHAR NO-UNDO.
    assign li_seq = li_seq + 1.
   
    Create Placeorder.
    Assign Placeorder.PLORD_DATE         = TODAY                                                    
           Placeorder.PLORD_ACCKEY       = LC_ACCKEY
           Placeorder.PLORD_ACCCUR       = POLCOM.CUR_CODE
           Placeorder.PLORD_PIN          = POLCOM.PIN
           /*Placeorder.PLORD_seq          = li_seq*/
           Placeorder.PLORD_PRODUCT      = LC_PRDSTR
           Placeorder.PLORD_PRODSTR      = LC_FLT_SEQ
           Placeorder.PLORD_TRNSTYP      = "8"
           Placeorder.PLORD_DETTRNSACT   = PTRNSTYPE
           Placeorder.PLORD_LIBELE       = Plibelle 
           Placeorder.PLORD_OPDATE       = LD_OPdate
           Placeorder.PLORD_OPDATEFIX    = "N"
           Placeorder.PLORD_AMOUNT       = (IF PTRNSTYPE = "P" THEN ABS(LD_OPAMT) ELSE 0)
           Placeorder.PLORD_AMTCUR       = POLCOM.CUR_CODE
           Placeorder.PLORD_UNITS        = (IF PTRNSTYPE = "P" THEN 0 ELSE ABS(LD_OPAMT))

           PLACEORDER.PLORD_REFER        = ""
           PLACEORDER.PLORD_SERIAL       = 0
           Placeorder.PLORD_FEESADJ      = 0 
           Placeorder.PLORD_FUNDS        = LC_ListFund 
           Placeorder.PLORD_FUNDPCT      = LC_ListPct
           PLACEORDER.PLORD_FISCAL       = LC_fiscal.
     /*MESSAGE PTRNSTYPE SKIP 
            "AMT = " Placeorder.PLORD_AMOUNT "UNIT = " Placeorder.PLORD_UNITS SKIP 
            "Placeorder.PLORD_FUNDS : " Placeorder.PLORD_FUNDS  SKIP 
            "Placeorder.PLORD_FUNDPCT: " Placeorder.PLORD_FUNDPCT SKIP
            .*/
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
           /*ULPTRANS.TRN_SHDR     = "3".*/
    ASSIGN tt-ULPTRANS.TRN_HDR      = trim(tt-ULPTRANS.TRN_HDR + LC_HDRLIST)
           tt-ULPTRANS.trn_status   = "P"
           tt-ULPTRANS.trn_rectyp   = "3".
           /*tt-ULPTRANS.TRN_SHDR     = "3".*/

END.
END PROCEDURE.
