
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF INPUT PARAM LI_Station   AS INT NO-UNDO.


DEF BUFFER B-FACESS FOR FACESS.

{incl\sysvar.i}

DEF VAR LL_NewPolicy  AS LOG     NO-UNDO.
DEF VAR LL_Amendment  AS LOG     NO-UNDO.
DEF VAR LL_Renewal    AS LOG     NO-UNDO.
DEF VAR LL_Proposal   AS LOG     NO-UNDO.
DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LI_EndorsNo   AS INT     NO-UNDO.
DEF VAR LC_EndorsNo   AS CHAR    NO-UNDO.
DEF VAR LR_RECID      AS RECID   NO-UNDO.
DEF VAR LC_SubType    AS CHAR    NO-UNDO.
DEF VAR LD_CCTotal    AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LD_FCurRate   AS DEC     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LD_CCDPaym    AS DEC     NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.
DEF VAR CRLF          AS CHAR    NO-UNDO.

DEF VAR LI_Sign          AS INT  NO-UNDO.
DEF VAR LD_Commis        AS DEC  NO-UNDO.
DEF VAR LD_CommisLC      AS DEC  NO-UNDO.
DEF VAR LD_CommisCC      AS DEC  NO-UNDO.
DEF VAR LD_CededAmt      AS DEC  NO-UNDO.
DEF VAR LD_CededAmtLC    AS DEC  NO-UNDO.
DEF VAR LD_CededAmtCC    AS DEC  NO-UNDO.
DEF VAR LD_TotCededLC    AS DEC  NO-UNDO.     /* Local R/I */
DEF VAR LD_TotCededFC    AS DEC  NO-UNDO.
DEF VAR LD_TotCededCC    AS DEC  NO-UNDO.
DEF VAR LD_OurComLC      AS DEC  NO-UNDO.
DEF VAR LD_OurComFC      AS DEC  NO-UNDO.
DEF VAR LD_OurComCC      AS DEC  NO-UNDO.
DEF VAR LD_TotCededLCInt AS DEC  NO-UNDO.     /* Int'l R/I */
DEF VAR LD_TotCededFCInt AS DEC  NO-UNDO.
DEF VAR LD_TotCededCCInt AS DEC  NO-UNDO.
DEF VAR LD_OurComLCInt   AS DEC  NO-UNDO.
DEF VAR LD_OurComFCInt   AS DEC  NO-UNDO.
DEF VAR LD_OurComCCInt   AS DEC  NO-UNDO.
DEF VAR LD_TotCededShare AS DEC  NO-UNDO.
DEF VAR LD_TotCededShInt AS DEC  NO-UNDO.

DEF VAR LD_Discount      AS DEC  NO-UNDO.
DEF VAR LD_DiscountLC    AS DEC  NO-UNDO.
DEF VAR LD_DiscountCC    AS DEC  NO-UNDO.
DEF VAR LD_TotalCom      AS DEC  NO-UNDO.
DEF VAR LD_AgtDiscount   AS DEC  NO-UNDO.
DEF VAR LD_AgtDiscountLC AS DEC  NO-UNDO.
DEF VAR LD_AgtDiscountCC AS DEC  NO-UNDO.
DEF VAR LD_OurDiscount   AS DEC  NO-UNDO.
DEF VAR LD_OurDiscountLC AS DEC  NO-UNDO.
DEF VAR LD_OurDiscountCC AS DEC  NO-UNDO.

DEF VAR LC_FacAccLoc     AS CHAR NO-UNDO.
DEF VAR LC_FacAccIntl    AS CHAR NO-UNDO.
DEF VAR LC_RIPremLoc     AS CHAR NO-UNDO.
DEF VAR LC_RIPremIntl    AS CHAR NO-UNDO.
DEF VAR LC_RIComLoc      AS CHAR NO-UNDO.
DEF VAR LC_RIComIntl     AS CHAR NO-UNDO.
DEF VAR LC_FacStpLoc     AS CHAR NO-UNDO.
DEF VAR LC_AgtDiscount   AS CHAR NO-UNDO.
DEF VAR LC_OurDiscount   AS CHAR NO-UNDO.

DEF VAR LD_CededPrm      AS DEC  NO-UNDO.
DEF VAR LD_YrShare       AS DEC  NO-UNDO.
DEF VAR LD_OrComis       AS DEC  NO-UNDO.
DEF VAR LI_FacNCopies    AS INT  NO-UNDO.
DEF VAR LD_LCFacStp      AS DEC  NO-UNDO.
DEF VAR LD_FCFacStp      AS DEC  NO-UNDO.
DEF VAR LD_CCFacStp      AS DEC  NO-UNDO.
DEF VAR LD_FacStamps     AS DEC  NO-UNDO.
DEF VAR LD_FacStpLoc     AS DEC  NO-UNDO.
DEF VAR LD_TotFacStpLC   AS DEC  NO-UNDO.
DEF VAR LD_TotFacStpFC   AS DEC  NO-UNDO.
DEF VAR LD_TotFacStpCC   AS DEC  NO-UNDO.
DEF VAR LC_AccDocNo      AS CHAR NO-UNDO.
DEF VAR LI_CCDec         AS INT  NO-UNDO.
DEF VAR LI_FCDec         AS INT  NO-UNDO.
DEF VAR LI_LCDec         AS INT  NO-UNDO.

&SCOPED-DEFINE  FAC-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE  FAC-COM-LOC       "RECV-FAC-LOCAL"
&SCOPED-DEFINE  FAC-COM-INTL      "RECV-FAC-INTL"
&SCOPED-DEFINE  FAC-STP-LOC       "FAC-STP-LOC"
&SCOPED-DEFINE  RI-PREM-SHARE     "_GL-PREM-ISSUED"
&SCOPED-DEFINE  RI-PREM-LOC       "RI-PREM-LOCAL"
&SCOPED-DEFINE  RI-PREM-INTL      "RI-PREM-INTL"

&SCOPED-DEFINE GL-DISC-HDR        "_GL-PREM-ISSUED"
&SCOPED-DEFINE GL-DISCOUNT        "DISCOUNT"
&SCOPED-DEFINE GL-AGENTS          "_GL-AGENTS"
&SCOPED-DEFINE GL-AGTDISC         "DISCOUNTS"

&SCOPED-DEFINE  CUR-ACCOUNTS     "_GL-ACCOUNTS"
&SCOPED-DEFINE  FAC-CUR-ACC-LOC   LC_LocalFacAcc
&SCOPED-DEFINE  FAC-CUR-ACC-INTL  LC_IntlFacAcc

DEF VAR LC_LocalFacAcc      AS CHAR NO-UNDO.
DEF VAR LC_IntlFacAcc       AS CHAR NO-UNDO.
DEF VAR LC_FacAccGL         AS CHAR NO-UNDO.
DEF VAR LC_LocalNat         AS CHAR NO-UNDO.
DEF VAR LI_NewDoc           AS INT  NO-UNDO.


&SCOPED-DEFINE  APPLY-FAC-FXD-STP    ((GC_Codir = "SNA" AND FACESS.PIN <> 920367) OR GC_CoDir <> "SNA")

{insur\FacultAcc.i}


IF NOT CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo  = POLCOM.Pol_SerNo
                               AND FACESS.FCStatus   = "5" 
                             /*AND FACESS.StatusDate = TODAY*/ NO-LOCK) THEN DO:
   RETURN "".
END.

RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CUR".
ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "NO-FC-CUR".
ASSIGN LI_FCDec = INTEGER(ENTRY(3,LC_Work)).
FIND PERSONS WHERE PERSONS.PIN = GI_CoPIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "NO-COPIN".
ASSIGN LC_LocalNat = PERSONS.Nationality.


/************* Get Account Nos. ***************/
RUN lib\GetParam.p ("_SYSTEM.INI", "RI-FAC-NBR-COPIES", OUTPUT LC_Work).
LI_FacNCopies = (IF RETURN-VALUE = "" THEN INTEGER(LC_Work) ELSE 2).
ASSIGN LC_Libelle    = "Pol# " + POLCOM.Product + "/" +
                        TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
       LI_WORK       = (POLCOM.Policy_Seq MODULO 100)
       CRLF          = chr(13) + chr(10)
       LL_Amendment  = (LI_WORK = 99)
       LL_NewPolicy  = (POLCOM.Policy_Seq = 0)
       LL_Renewal    = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal   = (POLCOM.Rec_Type = "0")
       LI_EndorsNo   = SUBFYL.Endors_No
       LC_EndorsNo   = (IF LI_EndorsNo > 0 THEN TRIM(STRING(LI_EndorsNo,">>>>>>>9")) ELSE "")
       LC_SubType    = SUBFYL.Sub_Type
       LD_CYDate     = SUBFYL.Issued.

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".

RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CC-CUR".
ASSIGN LC_CCurCode = ENTRY(2,LC_Work)
       LI_CCDec    = INTEGER(ENTRY(3,LC_Work)).

RUN lib\GetCYRat.p (LD_CYDate, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".

RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,   OUTPUT LD_FCurRate).
IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".

ASSIGN LD_LCFacStp = SYSENV.LC_Fxd_Stp * LI_FacNCopies
       LD_CCFacStp = ROUND(LD_LCFacStp / LD_CCurRate, LI_CCDec)
       LD_FCFacStp = (IF POLCOM.Cur_Code = "01" THEN LD_LCFacStp
                       ELSE (IF POLCOM.Cur_Code = SYSENV.Budget_Cur 
                                 THEN LD_CCFacStp
                                 ELSE (ROUND(LD_LCFacStp / LD_FCurRate, LI_FCDec)))).

IF INDEX("68",LC_SubType) > 0 THEN
ASSIGN LD_LCFacStp = - LD_LCFacStp
       LD_CCFacStp = - LD_CCFacStp
       LD_FCFacStp = - LD_FCFacStp.

GEN-SUB-ACC:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
   
   CASE LC_SubType:
        WHEN "0" THEN ASSIGN LC_Libelle = "New " + LC_Libelle.
        WHEN "1" THEN ASSIGN LC_Libelle = LC_Libelle + (IF LL_Renewal THEN " Renewal# " ELSE " End# ") + LC_EndorsNo.
        WHEN "3" THEN ASSIGN LC_Libelle = LC_Libelle + " Receipt# " + LC_EndorsNo.
        WHEN "6" THEN ASSIGN LC_Libelle = "Cancellation: " + LC_Libelle + (IF LC_EndorsNo = "" THEN "" ELSE " End# " + LC_EndorsNo).
        WHEN "7" THEN ASSIGN LC_Libelle = "Refund: " + LC_Libelle +
                                          (IF LC_EndorsNo <> "" THEN (" End# " + LC_EndorsNo) ELSE "").
        WHEN "8" THEN ASSIGN LC_Libelle = "Reinstatement: " + LC_Libelle +
                                          (IF LC_EndorsNo <> "" THEN (" End# " + LC_EndorsNo) ELSE "").
   END CASE.
   
   /* Generate FACULTATIVE CESSIONS A/c Details 
                                    DEBIT           CREDIT
      - R/I Company                                 Ceded Premium - Commis.
      - ...
      - Commission/Ceded Premium                    Tot.Commis/Ceded Prem.
      - Ceded Premium               Ceded Premium
   */
   
   /* Create Void Document with 0 Details */
   /*RUN acc\gl\MakeDoc.p (0, OUTPUT LR_RECID).*/

   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                        AND GLDOCHDR.Station_No  = LI_Station /*INTEGER(GC_Station) */
                         NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR
      THEN LI_NewDoc = GLDOCHDR.Doc_No + 1.
      ELSE LI_NewDoc = 1.
         
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = LI_Station /*INTEGER(GC_Station)*/
          GLDOCHDR.Doc_No       = LI_NewDoc
          GLDOCHDR.Nbr_Details  = 0 /*will be updated later*/
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Posted       = no
          GLDOCHDR.Reversed     = no
          GLDOCHDR.AgencyNo     = INTEGER(GC_Agency)
          LR_RECID              = RECID(GLDOCHDR).

   /* Update Header */
   /*FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCHDR THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCHDR-MISSING".*/
   
   ASSIGN GLDOCHDR.Doc_Desc    = "Facultative of Subscription of " + LC_Libelle 
          GLDOCHDR.Doc_Date    = SUBFYL.Issued
          GLDOCHDR.Doc_Source  = "S" + LC_SubType
          GLDOCHDR.LC_Credit   = 0
          GLDOCHDR.LC_Debit    = 0
          GLDOCHDR.Link_Refer  = TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>>>9"))
          GLDOCHDR.Link_Type   = "(" + "S" + LC_SubType + ")"
          GLDOCHDR.Balanced    = no
          LC_AccDocNo          = STRING(GLDOCHDR.Fiscal_Year,"9999") + "/" +
                                 STRING(GLDOCHDR.Station_No,"99") + "/" +
                                 TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>>9")).


   
   IF CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo  = POLCOM.Pol_SerNo
                              AND FACESS.FCStatus   = "5" 
                              /*AND FACESS.StatusDate = TODAY*/ NO-LOCK) THEN DO:

      /* Get G/L Accounts **********************/
        RUN lib\GetGLAcc.p ({&CUR-ACCOUNTS}, {&FAC-CUR-ACC-LOC}, 
                            POLCOM.Cur_Code, OUTPUT LC_FacAccLoc).
        IF RETURN-VALUE = "ERROR" THEN RETURN "FAC-CUR-LOCAL".
        RUN lib\GetGLAcc.p ({&CUR-ACCOUNTS}, {&FAC-CUR-ACC-INTL}, 
                            POLCOM.Cur_Code, OUTPUT LC_FacAccIntl).
        IF RETURN-VALUE = "ERROR" THEN RETURN "FAC-CUR-INTL".
        RUN lib\GetGLAcc.p ({&RI-PREM-SHARE} , {&RI-PREM-LOC}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIPremLoc).
        IF RETURN-VALUE = "ERROR" THEN RETURN "RI-PREM-LOC".
        RUN lib\GetGLAcc.p ({&RI-PREM-SHARE} , {&RI-PREM-INTL}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIPremIntl).
        IF RETURN-VALUE = "ERROR" THEN RETURN "RI-PREM-LOCAL".
        RUN lib\GetGLAcc.p ({&FAC-COMMISSION} , {&FAC-COM-LOC}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIComLoc).
        IF RETURN-VALUE = "ERROR" THEN RETURN "RI-COMFAC-LOC".
        RUN lib\GetGLAcc.p ({&FAC-COMMISSION} , {&FAC-COM-INTL}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIComIntl).
        IF RETURN-VALUE = "ERROR" THEN RETURN "RI-COMFAC-LOCAL".
        RUN lib\GetGLAcc.p ({&FAC-COMMISSION} , {&FAC-STP-LOC}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_FacStpLoc).
         IF RETURN-VALUE = "ERROR" THEN RETURN "RI-STP-LOCAL".
      /* ***************************************/

      

      ASSIGN LD_TotCededLC    = 0
             LD_TotCededFC    = 0
             LD_TotCededCC    = 0
             LD_OurComLC      = 0
             LD_OurComFC      = 0
             LD_OurComCC      = 0
             LD_TotCededLCInt = 0
             LD_TotCededFCInt = 0
             LD_TotCededCCInt = 0
             LD_OurComLCInt   = 0
             LD_OurComFCInt   = 0
             LD_OurComCCInt   = 0
             LD_TotCededShare = 0
             LD_TotCededShInt = 0
             LD_TotFacStpLC   = 0
             LD_TotFacStpCC   = 0.

      FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND FACESS.FCStatus  = "5" /* Issued Not Printed */
                        AND FACESS.CededPrem <> 0  /* Disregard Floating O/Cover */
                        AND FACESS.CSign     <= 3  /* Disregard Claim Cessions */
                        /*AND FACESS.StatusDate = TODAY */
                        AND FACESS.PIN <> GI_CoPIN NO-LOCK,
          EACH PERSONS WHERE PERSONS.PIN = FACESS.PIN NO-LOCK
          BREAK BY FACESS.PIN:
          IF FIRST-OF(FACESS.PIN) THEN DO:
             LC_FacAccGL = (IF LC_LocalNat = PERSONS.Nationality
                               THEN LC_FacAccLoc
                               ELSE LC_FacAccIntl).
             FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN      = FACESS.PIN 
                                   AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code 
                                   AND ACCOUNTS.GL_No    = LC_FacAccGL
                                   AND ACCOUNTS.Acc_Status = no NO-LOCK NO-ERROR.
             IF NOT AVAILABLE ACCOUNTS THEN DO:
                LC_Work = "FACRI-ACC-MISSING-" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
                UNDO GEN-SUB-ACC, RETURN LC_Work.
             END.
             IF ACCOUNTS.Acc_Status THEN DO:
                LC_Work = "FACRI-ACC-STOPPED-" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
                UNDO GEN-SUB-ACC, RETURN LC_Work.
             END.
             ASSIGN LD_Commis  = 0    LD_CededAmt = 0     LD_CededPrm  = 0
                    LD_YrShare = 0    LD_OrComis  = 0.
          END.

          ASSIGN LD_Commis   = LD_Commis   + Round(FACESS.CededPrem * FACESS.ComRate / 100, LI_FCDec)
                 LD_CededAmt = LD_CededAmt + (FACESS.CededPrem - Round(FACESS.CededPrem * FACESS.ComRate / 100, LI_FCDec))
                 LD_CededPrm = LD_CededPrm + FACESS.CededPrem
                 LI_Sign     = 1. /* Allways 1 since Premium is Signed */
          /*MESSAGE "Ceded:" FACESS.CededPrem SKIP
                  " Com%:" FACESS.ComRate   SKIP
                  " -Com:"   LD_Commis      SKIP
                  "= Net:" LD_CededAmt.*/
          FIND B-FACESS WHERE RECID(B-FACESS) = RECID(FACESS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-FACESS THEN DO:
             LC_Work = "FACRI-REC-LOCKED" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
             UNDO GEN-SUB-ACC, RETURN LC_Work.
          END.
          ASSIGN B-FACESS.FCStatus = "6"  /* Acc. Done */
                 B-FACESS.FxdStp   = (IF ACCOUNTS.GL_No = LC_FacAccLoc AND {&APPLY-FAC-FXD-STP}
                                         THEN LD_FCFacStp 
                                         ELSE 0)
                 B-FACESS.DocNo    = LC_AccDocNo.
          IF B-FACESS.CSerno = (POLCOM.Policy_Seq * 100) OR
             B-FACESS.CSerno = POLCOM.Endors_No THEN
             ASSIGN LD_YrShare = B-FACESS.CededPct 
                    LD_OrComis = B-FACESS.ComRate.
          FIND B-FACESS WHERE RECID(B-FACESS) = RECID(FACESS) NO-LOCK NO-ERROR.

        IF LAST-OF(FACESS.PIN) THEN DO:
          IF SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN DO:
             ASSIGN LD_CCTotal    = LD_CededAmt
                    LD_CededAmtCC = LD_CededPrm
                    LD_CommisCC   = LD_Commis.
          END.
          ELSE DO:
             IF SUBFYL.Cur_Code = "01" THEN
                ASSIGN LD_CCTotal    = ROUND( LD_CededAmt / LD_CCurRate, LI_CCDec)
                       LD_CededAmtCC = ROUND( LD_CededPrm / LD_CCurRate, LI_CCDec)
                       LD_CommisCC   = ROUND( LD_Commis   / LD_CCurRate, LI_CCDec).
             ELSE
                ASSIGN LD_CCTotal    = ROUND( LD_CededAmt * LD_FCurRate / LD_CCurRate, LI_CCDec)
                       LD_CededAmtCC = ROUND( LD_CededPrm * LD_FCurRate / LD_CCurRate, LI_CCDec)
                       LD_CommisCC   = ROUND( LD_Commis   * LD_FCurRate / LD_CCurRate, LI_CCDec).
          END.
          IF SUBFYL.Cur_Code = "01" THEN DO:
             ASSIGN LD_CededAmtLC = LD_CededPrm
                    LD_CommisLC   = LD_Commis.
          END.
          ELSE DO:
             ASSIGN LD_CededAmtLC = (Round(LD_CededPrm * LD_FCurRate, LI_LCDec))
                    LD_CommisLC   = (Round(LD_Commis   * LD_FCurRate, LI_LCDec)).
          END.
          IF LD_CededAmt <> 0 THEN DO:
            CREATE GLDOCDET.
            ASSIGN LI_Work = LI_Work + 1
                   GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                   GLDOCDET.Station_No  = GLDOCHDR.Station_No
                   GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                   GLDOCDET.Doc_Seq     = LI_Work 
                   GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                   GLDOCDET.Third_Party = yes
                   GLDOCDET.PIN         = FACESS.PIN
                   GLDOCDET.PIN_Seq     = ACCOUNTS.PIN_Seq
                   GLDOCDET.GL_No       = ACCOUNTS.GL_No 
                   GLDOCDET.Cur_Code    = POLCOM.Cur_Code
                   GLDOCDET.Doc_Libelle = (IF LD_CededPrm > 0 THEN "POL# " ELSE "KNCL/") + 
                               POLCOM.Product + "/" +
                               TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + 
                               (IF POLCOM.Endors_No = 0 THEN "" 
                                   ELSE ("/E#" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9")))) +
                               (IF LD_YrShare > 0 THEN 
                                   (" (" + TRIM(STRING(LD_YrShare, ">>9.99<%")) +
                                    (IF LD_OrComis > 0 
                                        THEN (" less " + TRIM(STRING(LD_OrComis, ">>9.99%")) + "Com)")
                                        ELSE "")
                                   )
                                   ELSE "") +
                               " Ref." + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>>9"))
                   GLDOCDET.FC_Amount   = LD_CededAmt
                   GLDOCDET.LC_Amount   = (IF SUBFYL.Cur_Code = "01" 
                                              THEN LD_CededAmt
                                              ELSE (Round(LD_CededAmt * LD_FCurRate, LI_LCDec)))
                   GLDOCDET.CC_Amount   = LD_CCTotal
                   GLDOCDET.OC_Amount   = ABSOLUTE(LD_CededAmt)
                   GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                   GLDOCDET.Anl_Status  = ""
                   GLDOCDET.Formula_ID  = "".
            IF ACCOUNTS.GL_No = LC_FacAccLoc THEN DO:
               IF {&APPLY-FAC-FXD-STP} THEN DO:
                  ASSIGN GLDOCDET.FC_Amount = GLDOCDET.FC_Amount + LD_FCFacStp
                         GLDOCDET.LC_Amount = GLDOCDET.LC_Amount + LD_LCFacStp
                         GLDOCDET.CC_Amount = GLDOCDET.CC_Amount + LD_CCFacStp
                         GLDOCDET.OC_Amount = ABSOLUTE(GLDOCDET.FC_Amount)
                         LD_TotFacStpLC     = LD_TotFacStpLC + LD_LCFacStp
                         LD_TotFacStpFC     = LD_TotFacStpFC + LD_FCFacStp
                         LD_TotFacStpCC     = LD_TotFacStpCC + LD_CCFacStp.
               END.
               ASSIGN LD_TotCededLC    = LD_TotCededLC    + LD_CededAmtLC
                      LD_TotCededFC    = LD_TotCededFC    + LD_CededPrm
                      LD_TotCededCC    = LD_TotCededCC    + LD_CededAmtCC
                      LD_OurComLC      = LD_OurComLC      + LD_CommisLC
                      LD_OurComFC      = LD_OurComFC      + LD_Commis
                      LD_OurComCC      = LD_OurComCC      + LD_CommisCC
                      LD_TotCededShare = LD_TotCededShare + LD_YrShare.
            END.
            ELSE DO:
               ASSIGN LD_TotCededLCInt = LD_TotCededLCInt + LD_CededAmtLC
                      LD_TotCededFCInt = LD_TotCededFCInt + LD_CededPrm
                      LD_TotCededCCInt = LD_TotCededCCInt + LD_CededAmtCC
                      LD_OurComLCInt   = LD_OurComLCInt   + LD_CommisLC
                      LD_OurComFCInt   = LD_OurComFCInt   + LD_Commis
                      LD_OurComCCInt   = LD_OurComCCInt   + LD_CommisCC
                      LD_TotCededShInt = LD_TotCededShInt + LD_YrShare.
            END. /* */
          END.
        END.
      END.
      
      IF LD_TotCededLC <> 0 THEN DO:        /* Facultative Local */
         CREATE GLDOCDET.           /* Ceded Premium Local R/I */
         ASSIGN LI_Work = LI_Work + 1
                GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                GLDOCDET.Station_No  = GLDOCHDR.Station_No
                GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                GLDOCDET.Doc_Seq     = LI_Work 
                GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                GLDOCDET.Third_Party = no
                GLDOCDET.PIN         = 0
                GLDOCDET.PIN_Seq     = 0
                GLDOCDET.GL_No       = LC_RIPremLoc
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = "Pol# " + POLCOM.Product + "/" +
                            TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + 
                             (IF POLCOM.Endors_No = 0 THEN "" 
                                 ELSE ("/E#" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9")))) +
                            (IF LD_TotCededShare > 0
                                THEN " Ceded: " + TRIM(STRING(LD_TotCededShare, ">>9.99%"))
                                ELSE "")
                GLDOCDET.FC_Amount   = - LD_TotCededLC
                GLDOCDET.LC_Amount   = - LD_TotCededLC
                GLDOCDET.CC_Amount   = - LD_TotCededCC
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotCededFC)
                GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                GLDOCDET.Anl_Status  = ""
                GLDOCDET.Formula_ID  = "".      
      END.
      IF LD_OurComLC <> 0 THEN DO:
            CREATE GLDOCDET.               /* Com on Local Fac. Cessions */
            ASSIGN LI_Work = LI_Work + 1
                GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                GLDOCDET.Station_No  = GLDOCHDR.Station_No
                GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                GLDOCDET.Doc_Seq     = LI_Work 
                GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                GLDOCDET.Third_Party = no
                GLDOCDET.PIN         = 0
                GLDOCDET.PIN_Seq     = 0
                GLDOCDET.GL_No       = LC_RIComLoc
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = "Com/Pol# " + POLCOM.Product + "/" +
                            TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + 
                             (IF POLCOM.Endors_No = 0 THEN "" 
                                 ELSE ("/E#" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9")))) +
                            (IF LD_TotCededShare > 0
                                THEN " Ceded: " + TRIM(STRING(LD_TotCededShare, ">>9.99%"))
                                ELSE "")
                GLDOCDET.FC_Amount   = LD_OurComLC
                GLDOCDET.LC_Amount   = LD_OurComLC
                GLDOCDET.CC_Amount   = LD_OurComCC
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_OurComFC)
                GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                GLDOCDET.Anl_Status  = ""
                GLDOCDET.Formula_ID  = "".      
      END.

      IF LD_TotCededLCInt <> 0 THEN DO:      /* Facultative Int'l */
         CREATE GLDOCDET.           /* Ceded Premium Int'l R/I */
         ASSIGN LI_Work = LI_Work + 1
                GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                GLDOCDET.Station_No  = GLDOCHDR.Station_No
                GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                GLDOCDET.Doc_Seq     = LI_Work 
                GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                GLDOCDET.Third_Party = no
                GLDOCDET.PIN         = 0
                GLDOCDET.PIN_Seq     = 0
                GLDOCDET.GL_No       = LC_RIPremIntl
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = "Pol# " + POLCOM.Product + "/" +
                            TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + 
                             (IF POLCOM.Endors_No = 0 THEN "" 
                                 ELSE ("/E#" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9")))) +
                            (IF LD_TotCededShInt > 0
                                THEN " Ceded: " + TRIM(STRING(LD_TotCededShInt, ">>9.99%"))
                                ELSE "")
                GLDOCDET.FC_Amount   = - LD_TotCededLCInt
                GLDOCDET.LC_Amount   = - LD_TotCededLCInt
                GLDOCDET.CC_Amount   = - LD_TotCededCCInt
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotCededFCInt)
                GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                GLDOCDET.Anl_Status  = ""
                GLDOCDET.Formula_ID  = "".      
      END.
      IF LD_OurComLCInt <> 0 THEN DO:
            CREATE GLDOCDET.               /* Com on Local Fac. Cessions */
            ASSIGN LI_Work = LI_Work + 1
                GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                GLDOCDET.Station_No  = GLDOCHDR.Station_No
                GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                GLDOCDET.Doc_Seq     = LI_Work 
                GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                GLDOCDET.Third_Party = no
                GLDOCDET.PIN         = 0
                GLDOCDET.PIN_Seq     = 0
                GLDOCDET.GL_No       = LC_RIComIntl
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = "Com/Pol# " + POLCOM.Product + "/" +
                            TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + 
                             (IF POLCOM.Endors_No = 0 THEN "" 
                                 ELSE ("/E#" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9")))) +
                            (IF LD_TotCededShInt > 0
                                THEN " Ceded: " + TRIM(STRING(LD_TotCededShInt, ">>9.99%"))
                                ELSE "")
                GLDOCDET.FC_Amount   = LD_OurComLCInt
                GLDOCDET.LC_Amount   = LD_OurComLCInt
                GLDOCDET.CC_Amount   = LD_OurComCCInt
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_OurComFCInt)
                GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                GLDOCDET.Anl_Status  = ""
                GLDOCDET.Formula_ID  = "".      
      END.

      IF LD_TotFacStpLC <> 0 THEN DO:        /* Stamps / Facultative Local */
         CREATE GLDOCDET.           
         ASSIGN LI_Work = LI_Work + 1
                GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                GLDOCDET.Station_No  = GLDOCHDR.Station_No
                GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                GLDOCDET.Doc_Seq     = LI_Work 
                GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                GLDOCDET.Third_Party = no
                GLDOCDET.PIN         = 0
                GLDOCDET.PIN_Seq     = 0
                GLDOCDET.GL_No       = LC_FacStpLoc
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = "Pol# " + POLCOM.Product + "/" +
                            TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) + 
                             (IF POLCOM.Endors_No = 0 THEN "" 
                                 ELSE ("/E#" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9"))))
                GLDOCDET.FC_Amount   = - LD_TotFacStpLC
                GLDOCDET.LC_Amount   = - LD_TotFacStpLC
                GLDOCDET.CC_Amount   = - LD_TotFacStpCC
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotFacStpFC)
                GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                GLDOCDET.Anl_Status  = ""
                GLDOCDET.Formula_ID  = "".      
      END.
      FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND FACESS.FCStatus  = "5" /* Issued Not Printed */
                        AND FACESS.CededPrem <> 0  /* Disregard Floating O/Cover */
                        AND FACESS.CSign     <= 3  /* Disregard Claim Cessions */
                        AND FACESS.StatusDate = TODAY 
                        AND FACESS.PIN = GI_CoPIN NO-LOCK:
          FIND B-FACESS WHERE RECID(B-FACESS) = RECID(FACESS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-FACESS THEN DO:
             LC_Work = "FACRI-REC-LOCKED" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
             UNDO GEN-SUB-ACC, RETURN LC_Work.
          END.
          ASSIGN B-FACESS.FCStatus  = "6"  /* Acc. Done */
                 B-FACESS.FxdStp    = 0
                 B-FACESS.DocNo     = LC_AccDocNo.
                 B-FACESS.CessNotes = "Extra Retention".
          FIND B-FACESS WHERE RECID(B-FACESS) = RECID(FACESS) NO-LOCK NO-WAIT NO-ERROR.
      END.
   END. /* End of FACULTATIVE Processing */

   
   RUN UpdateDocHdr.
   IF NOT GLDOCHDR.Balanced THEN DO:
      /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                  LC Amounts              Date: Sep. 27th, 1999 */
      RUN acc\gl\DocAdjLC.p (LR_RECID).   /* Try to Adjust */
      IF RETURN-VALUE = "" THEN DO:
         RUN UpdateDocHdr.
         IF NOT GLDOCHDR.Balanced THEN DO:
            MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                    "Please Inform Data Quest Immediately." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            LC_Work = GC_Dir + "GLDocErr.txt".
            RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
            /*RUN util\ViewFilD.w (LC_WORK).*/
            UNDO GEN-SUB-ACC, RETURN "NOT-BALANCED".
         END.
      END.
      ELSE DO:
         LC_Work = RETURN-VALUE.
         MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                 "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                 "Please Inform Data Quest Immediately." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
         /*RUN util\ViewFilD.w (LC_WORK).*/
         UNDO GEN-SUB-ACC, RETURN "NOT-BALANCED".
      END.
   END.
   
   /* Post Created Document */
   RUN acc\gl\Doc-Post.p (LR_RECID).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error [" + RETURN-VALUE + "] Occured While Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LC_Work = GC_Dir + "GLDocErr.txt".
      RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
      /*RUN DumpSubfyl.
      RUN util\ViewFilD.w (LC_WORK).*/
      UNDO GEN-SUB-ACC, RETURN "ERROR-POSTING".
   END.
END.
RETURN "".

PROCEDURE UpdateDocHdr:
   ASSIGN LI_Work    = 0
          LD_TotDBLC = 0
          LD_TotCRLC = 0.
   FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                       AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                       AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       IF GLDOCDET.LC_Amount < 0
          THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
          ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
   END.
   ASSIGN GLDOCHDR.Nbr_Details = LI_Work
          GLDOCHDR.LC_Debit    = LD_TotDBLC 
          GLDOCHDR.LC_Credit   = LD_TotCRLC
          GLDOCHDR.Balanced    = (GLDOCHDR.LC_Debit = GLDOCHDR.LC_Credit).
RETURN "".
END PROCEDURE.


