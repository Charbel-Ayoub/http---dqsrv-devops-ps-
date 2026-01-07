/* 
   Create Accounting Movments caused by fund managment system 
   By: Antoine W. Jabbour 
   On: 26/07/2002 
*/

DEF INPUT PARAMETER pDOCSRC      AS CHAR NO-UNDO.
DEF INPUT PARAMETER pPARAMLIST   AS CHAR NO-UNDO.

{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
{insur\funds\gen_actg.i}

/* Define the values of pDOCSRC */
&SCOPED-DEFINE GL-FUNDS         "_GL-FUNDS"
&SCOPED-DEFINE PLACE_FMGR       "F0"   /* Investement Fund Confirmation */
&SCOPED-DEFINE CA-F0-1          "INV-FUNDS-"
&SCOPED-DEFINE CA-F0-2          "INV-FEES-"
&SCOPED-DEFINE PLACE_GF         "G0"   /* General Fund Allocation */
&SCOPED-DEFINE CA-G0-1          "GF-FUNDS-"
&SCOPED-DEFINE CA-G0-3          "GF-INTR-"
&SCOPED-DEFINE CA-G0-4          "GF-INTDB-"
&SCOPED-DEFINE CA-G0-5          "GF-INTCR-"
&SCOPED-DEFINE CA-G0-2          "GF-TRANSITORY"
&SCOPED-DEFINE MATH_RSRV        "MR"   /* Mathematical Reserves */
&SCOPED-DEFINE CA-MR-U1         "INV-MRV-"
&SCOPED-DEFINE CA-MR-U2         "INV-MR-"
&SCOPED-DEFINE CA-MR-G1         "GF-MRV-"
&SCOPED-DEFINE CA-MR-G3         "GF-MRVI-"
&SCOPED-DEFINE CA-MR-G2         "GF-MR-"
&SCOPED-DEFINE CA-MR-G4         "GF-MRI-"
&SCOPED-DEFINE CA-MR-A1         "IA-MRV-"
&SCOPED-DEFINE CA-MR-A2         "IA-MR-"
&SCOPED-DEFINE P_N_L            "FP"   /* Profit and Loss of Investement Fund */
&SCOPED-DEFINE CA-PL-1          "INV-FUNDS-"
&SCOPED-DEFINE CA-PL-2          "INV-PROFIT"
&SCOPED-DEFINE CA-PL-3          "INV-LOSS"
&SCOPED-DEFINE FAIR_VAL         "FV"   /* FAIR VALUE CHANGE */
&SCOPED-DEFINE CA-FV-1          "INV-FUNDS-"
&SCOPED-DEFINE CA-FV-2          "INV-FV"


/* Define working variables */

DEF VAR pORDPLACENO   AS INTE    NO-UNDO.
DEF VAR pPIN          AS INTE    NO-UNDO.
DEF VAR pORDDATE      AS DATE    NO-UNDO.
DEF VAR pRSRVTYPE     AS CHAR    NO-UNDO.
DEF VAR pRSRVDATE     AS DATE    NO-UNDO.
DEF VAR pACTGDATE     AS DATE    NO-UNDO.
DEF VAR LC_ctr_acc    AS CHAR    NO-UNDO.
DEF VAR LC_ctr_acc_1  AS CHAR    NO-UNDO.
DEF VAR LC_ctr_acc_2  AS CHAR    NO-UNDO.
DEF VAR LC_ctr_acc_3  AS CHAR    NO-UNDO.
DEF VAR LC_ctr_acc_4  AS CHAR    NO-UNDO.
DEF VAR LC_ctr_acc_5  AS CHAR    NO-UNDO.
DEF VAR ld_units      AS DEC     NO-UNDO.
DEF VAR ld_units1     AS DEC     NO-UNDO.
DEF VAR ld_units2     AS DEC     NO-UNDO.
DEF VAR LR_RECID      AS RECID   NO-UNDO.
DEF VAR LI_NDOC       AS INT     INIT 0 NO-UNDO.
DEF VAR LC_LCredit    AS DEC     INIT 0 NO-UNDO.
DEF VAR LC_LDebit     AS DEC     INIT 0 NO-UNDO.
DEF VAR LC_doctype    AS CHAR    NO-UNDO.
DEF VAR LC_doclink    AS CHAR    NO-UNDO.
DEF VAR LC_msg        AS CHAR    NO-UNDO.
DEF VAR LI            AS INT     NO-UNDO.
DEF VAR LC_PERSNAM    AS CHAR    INIT " " NO-UNDO.
DEF VAR LC_WORK       AS CHAR    NO-UNDO.
DEF VAR LC_Libel      AS CHAR    NO-UNDO.
DEF VAR LC_Libel2     AS CHAR    NO-UNDO.
DEF VAR LC_cur        AS CHAR    NO-UNDO.
DEF VAR LC_SHRTcur    AS CHAR    NO-UNDO.
DEF VAR ld_vdat       AS DATE    NO-UNDO.
DEF VAR LD_FCFEES     AS DEC     NO-UNDO.
DEF VAR LD_INTAMT     AS DEC     NO-UNDO.
DEF VAR LD_FCAMT      AS DEC     NO-UNDO.
DEF VAR LD_LCAMT      AS DEC     NO-UNDO.
DEF VAR LD_CCAMT      AS DEC     NO-UNDO.
DEF VAR LD_TFCAMT     AS DEC     NO-UNDO.
DEF VAR LD_TLCAMT     AS DEC     NO-UNDO.
DEF VAR LD_TCCAMT     AS DEC     NO-UNDO.
DEF VAR LD_ORGAMT     AS DEC     NO-UNDO.
DEF VAR LI_PIN        AS INT     NO-UNDO.
DEF VAR LI_PIN_SEQ    AS INT     NO-UNDO.
DEF VAR LC_GLNO       AS CHAR    NO-UNDO.
DEF VAR LC_CCur       AS CHAR    NO-UNDO.
DEF VAR LC_ORGCUR     AS CHAR    NO-UNDO.
DEF VAR LC_LCur       AS CHAR INIT "01"  NO-UNDO.
DEF VAR LI_LCurDEC    AS INT INIT 2 NO-UNDO.
DEF VAR LD_LCURATE    AS DEC     NO-UNDO.
DEF VAR LI_CCurDEC    AS INT INIT 2 NO-UNDO.
DEF VAR LD_CCURATE    AS DEC     NO-UNDO.
DEF VAR LI_CurDEC     AS INT INIT 2 NO-UNDO.
DEF VAR LD_CURATE     AS DEC     NO-UNDO.
DEF VAR LD_Today      AS DATE INIT TODAY NO-UNDO.
DEF VAR ld_eom        AS DATE NO-UNDO.

ASSIGN ld_eom = DATE("01/" + STRING(MONTH(TODAY),"99") + "/" + STRING(YEAR(TODAY),"9999"))
       ld_eom = ld_eom - 1.

GEN-DOC:
DO TRANSACTION 
   ON ERROR  UNDO GEN-DOC, LEAVE GEN-DOC
   ON ENDKEY UNDO GEN-DOC, LEAVE GEN-DOC
   ON STOP   UNDO GEN-DOC, LEAVE GEN-DOC
   ON QUIT   UNDO GEN-DOC, LEAVE GEN-DOC:

/* Prepare variables and position on tables depending on pDOCSRC */
   CASE pDOCSRC:
         WHEN {&PLACE_FMGR} THEN RUN PREPARE_FMGR_ACC.
         WHEN {&PLACE_GF}   THEN RUN PREPARE_GF_ACC.
         WHEN {&MATH_RSRV}  THEN RUN PREPARE_MATH_RSRV.
         WHEN {&FAIR_VAL}   THEN RUN PREPARE_MATH_RSRV.
         WHEN {&P_N_L}      THEN RUN PREPARE_PNL_ACC.
   OTHERWISE
         UNDO GEN-DOC, RETURN "Invalid Document Source ???".
   END.
   IF RETURN-VALUE <> "" THEN UNDO GEN-DOC, RETURN RETURN-VALUE.

/* Prepare Currencies */    
    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR - Invalid Environment".
    ASSIGN LC_CCur = SYSENV.Budget_Cur.
    FIND CURRENCY WHERE CURRENCY.CUR_CODE = LC_CCUR NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN LI_CCURDEC = CURRENCY.Nbr_Dec.
    RUN lib\GetCYRat.p (LD_Today, LC_CCur, OUTPUT LD_CCURATE).
    IF RETURN-VALUE <> "" THEN RETURN "Invalid Currency Rate " + LC_ccur.
    FIND CURRENCY WHERE CURRENCY.CUR_CODE = LC_LCUR NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN LI_LCURDEC = CURRENCY.Nbr_Dec.
    RUN lib\GetCYRat.p (LD_Today, LC_LCur, OUTPUT LD_LCURATE).
    IF RETURN-VALUE <> "" THEN RETURN "Invalid Currency Rate " + LC_Lcur.

/* Complete Header Document 1 */
   RUN GEN_DOC_HDR(0).
   IF RETURN-VALUE <> "" THEN UNDO GEN-DOC, RETURN "Could Not Generate Accounting Document: " + RETURN-VALUE.
   
/* Create Detail Documents depending on pDOCSRC */
   CASE pDOCSRC:
        WHEN {&PLACE_FMGR} THEN RUN PROCESS_INV_ACC.
        WHEN {&PLACE_GF}   THEN RUN PROCESS_GF_ACC.
        WHEN {&MATH_RSRV}  THEN RUN PROCESS_MATH_RSRV.
        WHEN {&FAIR_VAL}   THEN RUN PROCESS_MATH_RSRV.
        WHEN {&P_N_L}      THEN RUN PROCESS_PNL_ACC.
   END.
   IF RETURN-VALUE <> "" THEN UNDO GEN-DOC, RETURN RETURN-VALUE.

/* Complete Header Document 2 */
   RUN GEN_DOC_HDR(1).
   IF RETURN-VALUE <> "" THEN UNDO GEN-DOC, RETURN "Could Not Generate Accounting Document: " + RETURN-VALUE.
   
/* Post Document */   
   RUN acc\gl\Doc-Post.p (LR_RECID).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error [" + RETURN-VALUE + "] Occured While Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
      LC_Work = GC_Dir + "GLDocErr.txt".
      RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
      RUN util\ViewFilD.w (LC_WORK).
      UNDO GEN-DOC, RETURN "ERROR-POSTING".
   END. 

END.
RETURN "".

PROCEDURE GEN_DOC_HDR:
DEFINE INPUT PARAMETER Popt AS INT NO-UNDO.
    IF  Popt = 0 THEN DO:
        IF ld_today = ld_eom THEN DO:
             RUN acc\gl\MakeDocEom.p (0, OUTPUT LR_RECID).
        END.
        ELSE DO:
             RUN acc\gl\MakeDoc.p (0, OUTPUT LR_RECID).
        END.
        IF RETURN-VALUE <> "" THEN RETURN "Could Not Generate Accounting Document".
        FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
        IF NOT AVAILABLE GLDOCHDR THEN RETURN "DOCHDR-MISSING".
        ASSIGN GLDOCHDR.Doc_Desc    = LC_Libel
               GLDOCHDR.Doc_Source  = LC_doctype
               GLDOCHDR.Link_Type   = (IF LC_doclink = "" THEN "" ELSE LC_doctype)
               GLDOCHDR.Link_Refer  = LC_doclink
               GLDOCHDR.LC_Credit   = 0
               GLDOCHDR.LC_Debit    = 0.
    END.
    IF  Popt = 1 THEN DO:
        ASSIGN GLDOCHDR.Nbr_Details = Li_ndoc
               GLDOCHDR.LC_Credit   = ABS(LC_LCredit)
               GLDOCHDR.LC_Debit    = ABS(LC_LDebit).
        FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID NO-LOCK NO-ERROR.
        IF NOT AVAILABLE GLDOCHDR THEN RETURN "DOCHDR-MISSING-1".
        IF li_ndoc < 1 THEN RETURN "No accounting document was generated !".
    END.
    RETURN "".
END.

PROCEDURE GEN_DOC_DET:
    CREATE GLDOCDET.
    ASSIGN LI_NDOC              = LI_NDOC + 1
           GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
           GLDOCDET.Station_No  = GLDOCHDR.Station_No
           GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
           GLDOCDET.Doc_Seq     = LI_NDOC
           GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
           GLDOCDET.Doc_Libelle = LC_Libel
           GLDOCDET.Cur_Code    = LC_CUR 
           GLDOCDET.Org_Cur     = LC_ORGCUR
           GLDOCDET.ValueDate   = LD_VDAT
           GLDOCDET.Anl_Status  = ""
           GLDOCDET.Formula_ID  = ""
           GLDOCDET.FC_Amount   = LD_FCAMT
           GLDOCDET.LC_Amount   = LD_LCAMT
           GLDOCDET.CC_Amount   = LD_CCAMT
           GLDOCDET.PIN         = LI_PIN
           GLDOCDET.PIN_Seq     = LI_PIN_SEQ
           GLDOCDET.GL_No       = LC_GLNO
           GLDOCDET.OC_Amount   = ABSOLUTE(LD_ORGAMT) /*GLDOCDET.FC_Amount)*/
           GLDOCDET.Third_Party = (GLDOCDET.PIN > 0)
           LC_LCredit           = LC_LCredit + (IF GLDOCDET.LC_Amount > 0 THEN GLDOCDET.LC_Amount ELSE 0)
           LC_LDebit            = LC_LDebit  + (IF GLDOCDET.LC_Amount < 0 THEN GLDOCDET.LC_Amount ELSE 0)
           LD_TFCAMT            = LD_TFCAMT + LD_FCAMT
           LD_TLCAMT            = LD_TLCAMT + LD_LCAMT
           LD_TCCAMT            = LD_TCCAMT + LD_CCAMT.
    RETURN "".
END.

PROCEDURE GET_CUR_RATE:
    FIND CURRENCY WHERE CURRENCY.CUR_CODE = LC_CUR NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN ASSIGN LI_CURDEC  = CURRENCY.Nbr_Dec
                                      LC_SHRTcur = CURRENCY.Cur_Short.
    RUN lib\GetCYRat.p (LD_Today, LC_CUR, OUTPUT LD_CURATE).
    IF RETURN-VALUE <> "" THEN RETURN "Invalid Currency Rate " + LC_cur.
    IF LC_CUR = LC_LCUR THEN ASSIGN LD_LCAMT = LD_FCAMT.
                        ELSE ASSIGN LD_LCAMT = ROUND(LD_FCAMT * LD_CURATE / LD_LCURATE ,LI_LCURDEC ).
    IF LC_CUR = LC_CCUR THEN ASSIGN LD_CCAMT = LD_FCAMT.
                        ELSE ASSIGN LD_CCAMT = ROUND(LD_LCAMT * LD_LCURATE / LD_CCURATE ,LI_CCURDEC ). 
END.

PROCEDURE SET_new_header:
    
    RUN GEN_DOC_HDR(1).
    IF RETURN-VALUE <> "" THEN RETURN "Could Not Generate Accounting Document: " + RETURN-VALUE.

 /* Post Document */   
    RUN acc\gl\Doc-Post.p (LR_RECID).
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Error [" + RETURN-VALUE + "] Occured While Posting Document!" SKIP(1)
               "Please Inform Data Quest Immediately." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
       LC_Work = GC_Dir + "GLDocErr.txt".
       RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
       RUN util\ViewFilD.w (LC_WORK).
       RETURN "ERROR-POSTING".
    END. 
    
    ASSIGN li_ndoc = 0.

    RUN GEN_DOC_HDR(0).
    IF RETURN-VALUE <> "" THEN RETURN "Could Not Generate Accounting Document: " + RETURN-VALUE.
    
    RETURN "".
END.

PROCEDURE PREPARE_FMGR_ACC:     /* Place with fund manager */

    ASSIGN pORDPLACENO = INTEGER(DQ-LOOKUP("ORDPLACENO",pPARAMLIST,"-1","=#"))
           pPIN        = INTEGER(DQ-LOOKUP("PIN",pPARAMLIST,"-1","=#"))
           LC_msg = " (" + STRING(pPIN) + "/" + STRING(pORDPLACENO) + ") ".
    
    IF pORDPLACENO < 0 OR pPIN < 0 THEN RETURN "Invalid Parameters Values".

    FIND FIRST A-ORDTRN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE A-ORDTRN THEN RETURN "Could Not Find Records For accounting".

    FIND PERSONS WHERE PERSONS.PIN = pPIN NO-LOCK NO-ERROR. 
    IF AVAILABLE PERSONS THEN LC_PERSNAM = {incl\fullname.i}.

    ASSIGN LC_doctype    = pDOCSRC
           LC_doclink    = STRING(pPIN) + "/" + STRING(pORDPLACENO)
           LC_Libel      = "Confirmation of Placement with Fund Manager: " + LC_PERSNAM + " (Ref: " + LC_msg + ")"
           LC_ctr_acc_1  = {&CA-F0-1}
           LC_ctr_acc_2  = {&CA-F0-2}.
    
    RETURN "".
END.

PROCEDURE PROCESS_INV_ACC:      /* CONFIRMATION WITH FUND MANAGER */
    
    ASSIGN LD_FCAMT  = 0
           ld_units  = 0
           LD_FCFEES = 0.
    
    FOR EACH A-ORDTRN NO-LOCK,
        EACH ORDDET  WHERE ORDDET.FISCAL_YEAR       = A-ORDTRN.Fiscal_year AND
                           ORDDET.STATION_NO        = A-ORDTRN.Station_no AND
                           ORDDET.Order_No          = A-ORDTRN.Order_No AND
                           ORDDET.Order_seq         = A-ORDTRN.Order_seq AND
                           ORDDET.ACTG_DOC_NO       = 0  EXCLUSIVE-LOCK,
        EACH FUNDS   WHERE FUNDS.FUNDCODE           = ORDDET.fundcode  NO-LOCK:
        
        ASSIGN  LD_FCAMT    = A-ORDTRN.ORDTRN_VALUE
                ld_units    = A-ORDTRN.ORDTRN_UNIT
                LD_FCfees   = A-ORDTRN.OrdTrn_Fees
                ORDDET.ACTG_FISCAL_YEAR = GLDOCHDR.Fiscal_Year
                ORDDET.ACTG_STATION_NO  = GLDOCHDR.STATION_NO
                ORDDET.ACTG_DOC_NO      = GLDOCHDR.DOC_NO.
        
        IF  LD_FCAMT <> 0 THEN DO:
            ASSIGN  LC_cur      = ORDDET.ACC_CURCODE
                    LC_ORGCUR   = LC_CUR 
                    LI_PIN      = 0
                    LI_PIN_SEQ  = 0
                    ld_vdat     = LD_TODAY.
            RUN form_libel.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            RUN GET_CUR_RATE.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            LC_CTR_ACC = LC_ctr_acc_1 + STRING(FUNDS.FUND_AC_TYPE).
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_ORGAMT = LD_FCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_FCAMT  = 0
                   ld_units  = 0
                   LC_Libel2 = LC_Libel.
            IF  LD_FCfees <> 0 THEN DO:
                ASSIGN LD_FCfees = -1 * ABS(LD_FCfees)
                       LC_Libel  = "Fees on " + LC_Libel
                       LD_FCAMT = LD_FCfees.
                RUN GET_CUR_RATE.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                LC_CTR_ACC = LC_ctr_acc_2 + STRING(FUNDS.FUND_AC_TYPE).
                RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_ORGAMT = LD_FCAMT.
                RUN GEN_DOC_DET.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_FCAMT  = 0.
            END.

            ASSIGN  LD_FCAMT    = -1 * LD_TFCAMT
                    LD_CCAMT    = -1 * LD_TCCAMT
                    LD_LCAMT    = -1 * LD_TLCAMT
                    LC_Libel    = LC_Libel2
                    LI_PIN      = FUNDS.FundSrcPIN
                    LI_PIN_SEQ  = FUNDS.FundSrcPINSeq
                    ld_vdat     = ORDPLACE.Received_VDATE.
            FIND ACCOUNTS WHERE ACCOUNTS.PIN        = LI_PIN AND
                                ACCOUNTS.PIN_SEQ    = LI_PIN_SEQ 
                                NO-LOCK NO-ERROR.
            IF NOT AVAILABLE ACCOUNTS OR ACCOUNTS.Acc_Status THEN 
               RETURN "Invalid Fund Manager Account number: " + STRING(li_pin) + "-" + STRING(li_pin_seq,"99").
            ASSIGN LC_GLNO     = ACCOUNTS.GL_No.
            ASSIGN LD_ORGAMT   = LD_FCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN  LD_TFCAMT                 = 0
                    LD_TCCAMT                 = 0
                    LD_TLCAMT                 = 0
                    LD_FCAMT                  = 0
                    LD_CCAMT                  = 0
                    LD_LCAMT                  = 0.
        END.
   END.
   RETURN "".
END.                                                                                                    

PROCEDURE PREPARE_GF_ACC:     /* Process General Fund  */
    ASSIGN pORDDATE    = DATE(DQ-LOOKUP("ORDER_DATE",pPARAMLIST,"","=#"))
           LC_msg = " (" + STRING(pORDDATE) + ") ".
    
    IF pORDDATE = ? THEN RETURN "Invalid Parameters Values".
    
    FIND FIRST A-ORDTRN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE A-ORDTRN THEN RETURN "Could Not Find Records For accounting".

    ASSIGN LC_doctype    = pDOCSRC
           LC_doclink    = ""
           LC_Libel      = "Purchase/Sale General Fund as of: " + LC_msg
           LC_ctr_acc_1  = {&CA-G0-1}
           LC_ctr_acc_2  = {&CA-G0-2}
           LC_ctr_acc_3  = {&CA-G0-3}
           LC_ctr_acc_4  = {&CA-G0-4}
           LC_ctr_acc_5  = {&CA-G0-5}
           LC_Libel2     = "Various Trn. General Fund as of: ".
    
    RETURN "".
END.

PROCEDURE PROCESS_GF_ACC:     /* Allocation of General Funds */
    
    ASSIGN LD_FCAMT  = 0
           LD_INTAMT = 0
           ld_units  = 0.
    
    FOR EACH A-ORDTRN NO-LOCK,
        EACH ORDDET  WHERE ORDDET.FISCAL_YEAR       = A-ORDTRN.Fiscal_year AND
                           ORDDET.STATION_NO        = A-ORDTRN.Station_no AND
                           ORDDET.Order_No          = A-ORDTRN.Order_No AND
                           ORDDET.Order_seq         = A-ORDTRN.Order_seq AND
                           ORDDET.ACTG_DOC_NO       = 0  EXCLUSIVE-LOCK,
        EACH FUNDS   WHERE FUNDS.FUNDCODE           = ORDDET.fundcode  NO-LOCK
        BREAK BY ORDDET.ACC_CURCODE
              BY FUNDS.Fund_Ac_Type
              BY ORDDET.FUNDCODE
              BY ORDDET.ORDDET_TYPE:

        ASSIGN  LD_FCAMT    = LD_FCAMT + round(A-ORDTRN.ORDTRN_BR_VALUE,2)
                LD_INTAMT   = LD_INTAMT + (A-ORDTRN.ORDTRN_VALUE - round(A-ORDTRN.ORDTRN_BR_VALUE,2))
                ld_units    = ld_units + A-ORDTRN.ORDTRN_UNIT
                ORDDET.ACTG_FISCAL_YEAR = GLDOCHDR.Fiscal_Year
                ORDDET.ACTG_STATION_NO  = GLDOCHDR.STATION_NO
                ORDDET.ACTG_DOC_NO      = GLDOCHDR.DOC_NO.
        
        IF  (LAST-OF(ORDDET.ACC_CURCODE) OR LAST-OF(FUNDS.Fund_Ac_Type) OR 
             LAST-OF(ORDDET.FUNDCODE) OR LAST-OF(ORDDET.ORDDET_TYPE)) AND LD_FCAMT <> 0 THEN DO:
            ASSIGN  LC_cur      = ORDDET.ACC_CURCODE
                    LC_ORGCUR   = LC_CUR
                    LI_PIN      = 0
                    LI_PIN_SEQ  = 0
                    ld_vdat     = LD_TODAY 
                    LD_FCAMT    = -1 * LD_FCAMT.
            RUN GET_CUR_RATE.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LC_Libel = (IF ORDDET.ORDDET_TYPE = "P" THEN "Purchase of " ELSE "Sale of ") +
                              trim(FUNDS.FundDesc) + " (" + string(ABS(LD_FCAMT)) + " " + LC_SHRTcur + " )".
            ASSIGN LC_CTR_ACC = LC_ctr_acc_1 + STRING(FUNDS.FUND_AC_TYPE).
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_ORGAMT = LD_FCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            IF LD_INTAMT <> 0 THEN DO:
                ASSIGN  LD_FCAMT    = -1 * LD_INTAMT.
                RUN GET_CUR_RATE.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LC_Libel = "Interest Applied on " + 
                                  (IF ORDDET.ORDDET_TYPE = "P" THEN "Purchase of " ELSE "Sale of ") +
                                   trim(FUNDS.FundDesc) + " (" + string(ABS(LD_FCAMT)) + " " + LC_SHRTcur + " )".
                ASSIGN LC_CTR_ACC = LC_ctr_acc_3 + STRING(FUNDS.FUND_AC_TYPE).
                RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_ORGAMT = LD_FCAMT.
                RUN GEN_DOC_DET.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

                ASSIGN  LD_FCAMT    = LD_INTAMT.
                RUN GET_CUR_RATE.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LC_Libel = "Interest Applied on " + 
                                  (IF ORDDET.ORDDET_TYPE = "P" THEN "Purchase of " ELSE "Sale of ") +
                                   trim(FUNDS.FundDesc) + " (" + string(ABS(LD_FCAMT)) + " " + LC_SHRTcur + " )".
                IF LD_FCAMT < 0 THEN ASSIGN LC_CTR_ACC = LC_ctr_acc_4 + STRING(FUNDS.FUND_AC_TYPE).
                                ELSE ASSIGN LC_CTR_ACC = LC_ctr_acc_5 + STRING(FUNDS.FUND_AC_TYPE).
                RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_ORGAMT = LD_FCAMT.
                RUN GEN_DOC_DET.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                
                ASSIGN  LD_FCAMT    = -1 * LD_INTAMT.
                RUN GET_CUR_RATE.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LC_Libel = "Interest Applied on " + 
                                  (IF ORDDET.ORDDET_TYPE = "P" THEN "Purchase of " ELSE "Sale of ") +
                                   trim(FUNDS.FundDesc) + " (" + string(ABS(LD_FCAMT)) + " " + LC_SHRTcur + " )".
                IF LD_FCAMT < 0 THEN ASSIGN LC_CTR_ACC = LC_ctr_acc_4 + STRING(FUNDS.FUND_AC_TYPE).
                                ELSE ASSIGN LC_CTR_ACC = LC_ctr_acc_5 + STRING(FUNDS.FUND_AC_TYPE).
                RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_ORGAMT = LD_FCAMT.
                RUN GEN_DOC_DET.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

            END.
            ASSIGN LD_FCAMT  = 0
                   ld_units  = 0
                   LD_INTAMT = 0.
        END.
        IF  LAST-OF(ORDDET.ACC_CURCODE) AND LD_TFCAMT <> 0 THEN DO:
            ASSIGN  LD_FCAMT    = -1 * LD_TFCAMT
                    LD_CCAMT    = -1 * LD_TCCAMT
                    LD_LCAMT    = -1 * LD_TLCAMT
                    LC_Libel    = LC_Libel2 + LC_msg + " in " + CURRENCY.CUR_SHORT.
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc_2,LC_cur, OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_ORGAMT = LD_FCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN  LD_TFCAMT                 = 0
                    LD_TCCAMT                 = 0
                    LD_TLCAMT                 = 0
                    LD_FCAMT                  = 0
                    LD_CCAMT                  = 0
                    LD_LCAMT                  = 0.
        END.
   END.
   RETURN "".
END.

PROCEDURE form_libel:
    CASE pDOCSRC:
         WHEN {&PLACE_FMGR} THEN DO:
              FIND ORDPLACE WHERE ORDPLACE.ORDPLACE_NO = pORDPLACENO AND
                                  ORDPLACE.PIN         = pPIN AND
                                  ORDPLACE.FUNDCODE    = FUNDS.FUNDCODE 
                                  NO-LOCK NO-ERROR.
              IF NOT AVAILABLE ORDPLACE THEN DO:
                 RETURN "Could not find Order Placed with Fund Manager !".
              END.
              ASSIGN LC_Libel = (IF ordplace.placed_trns = "P" THEN "Purchase of " ELSE "Sale of ") +
                                 trim(FUNDS.FundDesc) + " (" + string(ORDPLACE.Received_Part) + " parts @ " +
                                (IF ordplace.placed_trns = "P" THEN STRING(ordplace.SASKPVALUE) 
                                                               ELSE STRING(ordplace.SBIDPVALUE)) + ") ".
         END.
         WHEN {&P_N_L}   THEN DO:
              ASSIGN LC_Libel = (IF LD_FCAMT > 0 THEN "Loss " ELSE "Profit ") + 
                                "( " + trim(FUNDS.FundDesc) + " ) (" +
                                (IF ld_units1 <> 0 THEN " -Sale: " + string(ld_units1) ELSE "") +
                                (IF ld_units2 <> 0 THEN " -Purchase: " + string(ld_units2) ELSE "") +
                                " units )".
         END.
         WHEN {&MATH_RSRV} THEN DO:
              IF t-FUNDMR.MR_STATUS = "A" THEN 
                 ASSIGN  LC_Libel = "Reverse of Mathematical Reserve as of: " + STRING(t-FUNDMR.MR_DATE) + 
                                    " - Fund: " + t-fundmr_det.fundcode.
              ELSE ASSIGN  LC_Libel = "Mathematical Reserve as of: " + STRING(t-FUNDMR.MR_DATE) +
                                    " - Fund: " + t-fundmr_det.fundcode.
         END.
         WHEN {&FAIR_VAL} THEN DO:
              IF t-FUNDMR.MR_STATUS = "A" THEN 
                 ASSIGN  LC_Libel = "Reverse of Fair Value Change as of: " + STRING(t-FUNDMR.MR_DATE) + 
                                    " - Fund: " + t-fundmr_det.fundcode.
              ELSE 
                 ASSIGN  LC_Libel = "Fair Value Change as of: " + STRING(t-FUNDMR.MR_DATE) +
                                    " - Fund: " + t-fundmr_det.fundcode.
         END.

    END.
    RETURN "".
END.

PROCEDURE PREPARE_MATH_RSRV:   /* Mathematical Reserves & Faire Value Change */

    ASSIGN pRSRVTYPE  = DQ-LOOKUP("TYPE",pPARAMLIST,"","=#")
           pRSRVDATE  = DATE(DQ-LOOKUP("PROCS_DATE",pPARAMLIST,"?","=#"))
           pACTGDATE  = DATE(DQ-LOOKUP("ACTG_DATE",pPARAMLIST,"?","=#")).

    IF pRSRVDATE = ? OR pACTGDATE  = ? OR pRSRVTYPE = "" THEN RETURN "Invalid Parameters Values".
    
    FIND FIRST T-FUNDMR WHERE T-FUNDMR.MR_TYPE  = pRSRVTYPE AND
                              T-FUNDMR.MR_DATE <> pRSRVDATE NO-LOCK NO-ERROR.
    IF AVAILABLE T-FUNDMR THEN RETURN "Could Not Generate accounting for more than one date !".    
    
    FIND FIRST T-FUNDMR WHERE T-FUNDMR.MR_TYPE  = pRSRVTYPE AND
                              T-FUNDMR.MR_DATE = pRSRVDATE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-FUNDMR THEN RETURN "Could Not Find Records For accounting !".
    IF t-fundmr.mr_status <> "C" THEN RETURN "Accounting already done for these records!".
    
    IF pDOCSRC = {&MATH_RSRV} THEN DO:
        FOR EACH FUNDMR WHERE FUNDMR.MR_TYPE    = pRSRVTYPE AND
                              FUNDMR.MR_STATUS = "A" NO-LOCK:
            CREATE T-FUNDMR.
            BUFFER-COPY FUNDMR TO T-FUNDMR.
            FOR EACH fundmr_det WHERE fundmr_det.mr_type = fundmr.mr_type AND
                                      fundmr_det.mr_date = fundmr.mr_date NO-LOCK:
                CREATE T-FUNDMR_det.
                BUFFER-COPY FUNDMR_det TO T-FUNDMR_det.
            END.
        END.
    END.

    ASSIGN LC_doctype    = pDOCSRC
           LC_Libel      = "Mathematical Reserve as of: " + STRING(pRSRVDATE,"99/99/9999")
           LC_doclink    = "".
    
    IF pDOCSRC = {&FAIR_VAL} THEN 
       ASSIGN LC_Libel = "Fair Value Change as of: " + STRING(pRSRVDATE,"99/99/9999").
    
    IF ld_eom = pACTGDATE THEN ASSIGN ld_today = pACTGDATE.
                          ELSE ASSIGN ld_today = today.

    RETURN "".
END.

PROCEDURE PROCESS_MATH_RSRV:      /* Mathematical Reserves */
    
    ASSIGN  LD_FCAMT  = 0
            LD_INTAMT = 0.
           
    FOR EACH T-FUNDMR,
        EACH t-fundmr_det WHERE t-fundmr_det.mr_type = T-FUNDMR.MR_TYPE AND
                                t-fundmr_det.mr_date = T-FUNDMR.MR_DATE,
        EACH FUNDS WHERE FUNDS.FUNDCODE = T-FUNDMR_det.FUNDCODE NO-LOCK
        BREAK BY t-fundmr_det.fundcode
              BY T-FUNDMR.MR_STATUS:
        
        IF FUNDS.FUNDTYPE = "1" AND pDOCSRC <> {&FAIR_VAL} THEN DO:
           IF t-FUNDMR.MR_STATUS = "A" THEN 
               ASSIGN  LD_FCAMT  = LD_FCAMT  + t-fundmr_det.FD_Value_Bal
                       LD_INTAMT = LD_INTAMT + (t-FUNDMR_det.MR_VALUE - t-fundmr_det.FD_Value_Bal).
           ELSE ASSIGN LD_FCAMT  = LD_FCAMT  + (-1 * t-fundmr_det.FD_Value_Bal)
                       LD_INTAMT = LD_INTAMT + (-1 * (t-FUNDMR_det.MR_VALUE - t-fundmr_det.FD_Value_Bal)).
        END.
        ELSE IF t-FUNDMR.MR_STATUS = "A" THEN ASSIGN  LD_FCAMT = LD_FCAMT + t-FUNDMR_det.MR_VALUE.
             ELSE ASSIGN LD_FCAMT    = LD_FCAMT + (-1 * t-FUNDMR_det.MR_VALUE).
        
        RUN form_libel.
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
        
        IF  (LAST-OF(t-fundmr_DET.fundcode) OR LAST-OF(T-FUNDMR.MR_STATUS)) AND LD_FCAMT <> 0 THEN DO:
            IF Li_ndoc > 992 THEN DO:
               RUN SET_new_header.
               IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            END.
            ASSIGN  LC_cur      = T-FUNDMR_DET.CUR_CODE
                    LC_ORGCUR   = LC_CUR 
                    LI_PIN      = 0
                    LI_PIN_SEQ  = 0
                    ld_vdat     = ld_today.
            RUN GET_CUR_RATE.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            IF pDOCSRC = {&FAIR_VAL} THEN DO:
                ASSIGN LC_CTR_ACC = {&CA-FV-1}
                       LC_CTR_ACC = LC_ctr_acc + STRING(T-FUNDMR_DET.FUND_AC_TYPE).
            END.
            ELSE DO:
                 ASSIGN LC_CTR_ACC = {&CA-MR-A1}
                        LC_CTR_ACC = (IF FUNDS.FUNDTYPE = "2" THEN {&CA-MR-U1} ELSE LC_CTR_ACC)
                        LC_CTR_ACC = (IF FUNDS.FUNDTYPE = "1" THEN {&CA-MR-G1} ELSE LC_CTR_ACC)
                        LC_CTR_ACC = LC_ctr_acc + STRING(T-FUNDMR_DET.FUND_AC_TYPE).
            END.
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_ORGAMT = LD_FCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            IF LD_INTAMT <> 0 THEN DO:
                ASSIGN LD_FCAMT  = LD_INTAMT.
                RUN GET_CUR_RATE.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LC_CTR_ACC = {&CA-MR-G3}
                       LC_CTR_ACC = LC_ctr_acc + STRING(T-FUNDMR_DET.FUND_AC_TYPE).
                RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_ORGAMT = LD_FCAMT.
                RUN GEN_DOC_DET.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

                ASSIGN LD_FCAMT  = -1 * LD_INTAMT.
                RUN GET_CUR_RATE.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LC_CTR_ACC = {&CA-MR-G4}
                       LC_CTR_ACC = LC_ctr_acc + STRING(T-FUNDMR_DET.FUND_AC_TYPE).
                RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                ASSIGN LD_ORGAMT = LD_FCAMT.
                RUN GEN_DOC_DET.
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            END.
            ASSIGN LD_FCAMT  = 0
                   LD_INTAMT = 0.

            IF pDOCSRC = {&FAIR_VAL} THEN DO:
/*                 ASSIGN  LD_FCAMT    = -1 * LD_TFCAMT                                 */
/*                         LD_CCAMT    = -1 * LD_TCCAMT                                 */
/*                         LD_LCAMT    = -1 * LD_TLCAMT                                 */
/*                         LD_ORGAMT   = LD_FCAMT                                       */
/*                         LC_CTR_ACC = {&CA-FV-2}                                      */
/*                         LC_CTR_ACC = LC_ctr_acc + STRING(T-FUNDMR_DET.FUND_AC_TYPE). */
               ASSIGN  LD_FCAMT    = -1 * LD_TLCAMT
                       LD_CCAMT    = -1 * LD_TCCAMT
                       LD_LCAMT    = -1 * LD_TLCAMT
                       LC_CUR      = "01"
                       LC_ORGCUR   = T-FUNDMR_DET.CUR_CODE
                       LD_ORGAMT   = LD_TFCAMT
                       LC_CTR_ACC = {&CA-FV-2}.
            END.
            ELSE DO:
                ASSIGN  LD_FCAMT    = -1 * LD_TFCAMT
                        LD_CCAMT    = -1 * LD_TCCAMT
                        LD_LCAMT    = -1 * LD_TLCAMT
                        LD_ORGAMT   = LD_FCAMT
                        LC_CTR_ACC = {&CA-MR-A2}
                        LC_CTR_ACC = (IF FUNDS.FUNDTYPE = "2" THEN {&CA-MR-U2} ELSE LC_CTR_ACC)
                        LC_CTR_ACC = (IF FUNDS.FUNDTYPE = "1" THEN {&CA-MR-G2} ELSE LC_CTR_ACC)
                        LC_CTR_ACC = LC_ctr_acc + STRING(T-FUNDMR_DET.FUND_AC_TYPE).
            END.
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN  LD_TFCAMT                 = 0
                    LD_TCCAMT                 = 0
                    LD_TLCAMT                 = 0
                    LD_FCAMT                  = 0
                    LD_CCAMT                  = 0
                    LD_LCAMT                  = 0.
        END.
   END.
   LI = 0.
   FOR EACH T-FUNDMR:
       LI = LI + 1.
       ASSIGN T-FUNDMR.MR_STAT_DATE = TODAY.
       IF T-FUNDMR.MR_STATUS = "C" THEN ASSIGN T-FUNDMR.MR_STATUS            = "A"
                                               T-FUNDMR.MR_RUNDATE           = TODAY
                                               T-FUNDMR.MR_RUNTIME           = STRING(TIME,"HH:MM:SS")
                                               t-FUNDMR.MR_ACTG_FISCAL_YEAR  = GLDOCHDR.Fiscal_Year
                                               t-FUNDMR.MR_ACTG_STATION_NO   = GLDOCHDR.STATION_NO
                                               t-FUNDMR.MR_ACTG_DOC_NO       = GLDOCHDR.DOC_NO
                                               t-FUNDMR.MR_ACTG_DATE         = GLDOCHDR.DOC_DATE.
       ELSE IF T-FUNDMR.MR_STATUS = "A" THEN ASSIGN T-FUNDMR.MR_STATUS            = "R"
                                                    t-FUNDMR.MR_RVRSD_FISCAL_YEAR = GLDOCHDR.Fiscal_Year
                                                    t-FUNDMR.MR_RVRSD_STATION_NO  = GLDOCHDR.STATION_NO
                                                    t-FUNDMR.MR_RVRSD_DOC_NO      = GLDOCHDR.DOC_NO.
       
       FIND FUNDMR WHERE FUNDMR.MR_TYPE = T-FUNDMR.MR_TYPE AND 
                         FUNDMR.MR_DATE = T-FUNDMR.MR_DATE EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE FUNDMR THEN DO:
          IF LOCKED FUNDMR THEN UNDO, RETRY.
          ELSE CREATE FUNDMR.
       END.
       BUFFER-COPY T-FUNDMR TO FUNDMR.
       
       FOR EACH T-FUNDMR_DET WHERE T-FUNDMR_DET.MR_TYPE = T-FUNDMR.MR_TYPE AND
                                   T-FUNDMR_DET.MR_DATE = T-FUNDMR.MR_DATE NO-LOCK:
           LI = LI + 1.
           FIND FUNDMR_DET WHERE FUNDMR_DET.MR_TYPE  = T-FUNDMR_DET.MR_TYPE  AND
                                 FUNDMR_DET.MR_DATE  = T-FUNDMR_DET.MR_DATE  AND
                                 FUNDMR_DET.FUNDCODE = T-FUNDMR_DET.FUNDCODE AND
                                 FUNDMR_DET.PRODUCT  = T-FUNDMR_DET.PRODUCT
                                 EXCLUSIVE NO-WAIT NO-ERROR.
           IF NOT AVAILABLE FUNDMR_DET THEN DO:
              IF LOCKED FUNDMR_DET THEN UNDO, RETRY.
              ELSE CREATE FUNDMR_DET.
           END.
           BUFFER-COPY T-FUNDMR_DET TO FUNDMR_DET.
       END.
   END.

   RETURN "".
END.                                                                                                    

PROCEDURE PREPARE_PNL_ACC:     /* Profit and Loss of Inv. Funds */

    ASSIGN pORDPLACENO = INTEGER(DQ-LOOKUP("ORDPLACENO",pPARAMLIST,"-1","=#"))
           pPIN        = INTEGER(DQ-LOOKUP("PIN",pPARAMLIST,"-1","=#"))
           LC_msg = " (" + STRING(pPIN) + "/" + STRING(pORDPLACENO) + ") ".
    
    IF pORDPLACENO < 0 OR pPIN < 0 THEN RETURN "Invalid Parameters Values".

    FIND FIRST A-ORDTRN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE A-ORDTRN THEN RETURN "Could Not Find Records For accounting".

    ASSIGN LC_doctype    = pDOCSRC
           LC_doclink    = STRING(pPIN) + "/" + STRING(pORDPLACENO)
           LC_Libel      = "Profit and Loss due to operations On Investment funds (Ref: " + LC_msg + ")"
           LC_ctr_acc_1  = {&CA-PL-1}.

    RETURN "".
END.

PROCEDURE PROCESS_PNL_ACC:     /* Profit and Loss of Inv. Funds */
    
    ASSIGN LD_FCAMT  = 0
           ld_units1 = 0
           ld_units2 = 0.

    FOR EACH A-ORDTRN NO-LOCK,
        EACH ORDHDR  WHERE ORDHDR.FISCAL_YEAR       = A-ORDTRN.Fiscal_year AND
                           ORDHDR.STATION_NO        = A-ORDTRN.Station_no AND
                           ORDHDR.Order_No          = A-ORDTRN.Order_No NO-LOCK,
        EACH ORDDET  WHERE ORDDET.FISCAL_YEAR       = A-ORDTRN.Fiscal_year AND
                           ORDDET.STATION_NO        = A-ORDTRN.Station_no AND
                           ORDDET.Order_No          = A-ORDTRN.Order_No AND
                           ORDDET.Order_seq         = A-ORDTRN.Order_seq ,
        EACH FUNDS   WHERE FUNDS.FUNDCODE           = ORDDET.fundcode  NO-LOCK
        BREAK BY ORDDET.ACC_CURCODE
              BY FUNDS.Fund_Ac_Type
              BY ORDDET.FUNDCODE:

        ASSIGN  LD_FCAMT    = LD_FCAMT + (round(A-ORDTRN.ORDTRN_BR_VALUE,2) - A-ORDTRN.ORDTRN_VALUE)
                ld_units1   = ld_units1 + (IF A-ORDTRN.ORDTRN_UNIT < 0 THEN ABS(A-ORDTRN.ORDTRN_UNIT) ELSE 0)
                ld_units2   = ld_units2 + (IF A-ORDTRN.ORDTRN_UNIT > 0 THEN ABS(A-ORDTRN.ORDTRN_UNIT) ELSE 0).

        IF ORDHDR.ACC_KEY <> "" THEN ASSIGN ORDDET.ACTG_FISCAL_YEAR = GLDOCHDR.Fiscal_Year
                                            ORDDET.ACTG_STATION_NO  = GLDOCHDR.STATION_NO
                                            ORDDET.ACTG_DOC_NO      = GLDOCHDR.DOC_NO.

        IF  (LAST-OF(ORDDET.ACC_CURCODE) OR LAST-OF(FUNDS.Fund_Ac_Type) OR LAST-OF(ORDDET.FUNDCODE)) AND
            LD_FCAMT <> 0 THEN DO:
            ASSIGN  LC_cur      = ORDDET.ACC_CURCODE
                    LC_ORGCUR   = LC_CUR   
                    LI_PIN      = 0
                    LI_PIN_SEQ  = 0
                    ld_vdat     = LD_TODAY 
                    LD_FCAMT    = -1 * LD_FCAMT.
            RUN form_libel.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            RUN GET_CUR_RATE.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            LC_CTR_ACC = LC_ctr_acc_1 + STRING(FUNDS.FUND_AC_TYPE).
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc,LC_cur, OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_ORGAMT = LD_FCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_FCAMT  = 0.
            
            ASSIGN  LD_FCAMT    = -1 * LD_TLCAMT
                    LD_CCAMT    = -1 * LD_TCCAMT
                    LD_LCAMT    = -1 * LD_TLCAMT
                    LC_CUR      = "01"
                    LC_ORGCUR   = ORDDET.ACC_CURCODE.
            IF  LD_LCAMT < 0 THEN ASSIGN LC_ctr_acc_2 = {&CA-PL-3}.
                             ELSE ASSIGN LC_ctr_acc_2 = {&CA-PL-2}.
            RUN lib\GetGLAcc.p ({&GL-FUNDS}, LC_ctr_acc_2,"", OUTPUT LC_GLNO).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN LD_ORGAMT = LD_TFCAMT.
            RUN GEN_DOC_DET.
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            ASSIGN  LD_TFCAMT   = 0
                    LD_TCCAMT   = 0
                    LD_TLCAMT   = 0
                    LD_FCAMT    = 0
                    LD_CCAMT    = 0
                    LD_LCAMT    = 0
                    ld_units1   = 0
                    ld_units2   = 0.
        END.
   END.
   RETURN "".
END.
