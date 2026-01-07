/*   File: insur\GRecFac.p
  Purpose: Generate Receipt Facultative A/c Document based on Subscription
*/

DEF INPUT  PARAMETER PI_PolSerNo   AS INT   NO-UNDO.
DEF INPUT  PARAMETER PI_EndorsNo   AS INT   NO-UNDO.

DEF SHARED TEMP-TABLE  T-FACESS    NO-UNDO LIKE FACESS.
DEF SHARED TEMP-TABLE  T-GLDOCHDR  NO-UNDO LIKE GLDOCHDR.
DEF SHARED TEMP-TABLE  T-GLDOCDET  NO-UNDO LIKE GLDOCDET.

{\dqprog\incl\sysvar.i}

DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LC_AccLibelle AS CHAR    NO-UNDO.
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

DEF VAR LC_FacAccLoc     AS CHAR NO-UNDO.
DEF VAR LC_FacAccIntl    AS CHAR NO-UNDO.
DEF VAR LC_RIPremLoc     AS CHAR NO-UNDO.
DEF VAR LC_RIPremIntl    AS CHAR NO-UNDO.
DEF VAR LC_RIComLoc      AS CHAR NO-UNDO.
DEF VAR LC_RIComIntl     AS CHAR NO-UNDO.
DEF VAR LC_FacStpLoc     AS CHAR NO-UNDO.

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

&SCOPED-DEFINE  CUR-ACCOUNTS     "_GL-ACCOUNTS"
&SCOPED-DEFINE  FAC-CUR-ACC-LOC   LC_LocalFacAcc
&SCOPED-DEFINE  FAC-CUR-ACC-INTL  LC_IntlFacAcc
DEF VAR LC_LocalFacAcc      AS CHAR NO-UNDO.
DEF VAR LC_IntlFacAcc       AS CHAR NO-UNDO.
DEF VAR LC_FacAccGL         AS CHAR NO-UNDO.
DEF VAR LC_LocalNat         AS CHAR NO-UNDO.

/************* Get Account Nos. ***************/

FIND PERSONS WHERE PERSONS.PIN = GI_CoPIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "NO-COPIN".
ASSIGN LC_LocalNat = PERSONS.Nationality.

RUN lib\GetParam.p ("_SYSTEM.INI", "RI-FAC-NBR-COPIES", OUTPUT LC_Work).
 LI_FacNCopies = (IF RETURN-VALUE = "" THEN INTEGER(LC_Work) ELSE 2).
FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".
  RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CUR".
  ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).
  RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN RETURN "NO-FC-CUR".
  ASSIGN LI_FCDec = INTEGER(ENTRY(3,LC_Work)).

FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
FIND SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
              AND SUBFYL.Policy_No = POLCOM.Policy_No
              AND SUBFYL.Endors_No = PI_EndorsNo
              AND SUBFYL.Sub_Type  = "3" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".
ASSIGN LC_Libelle = "Pol# " + POLCOM.Product + "/" +
                    TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
       LI_WORK       = (POLCOM.Policy_Seq MODULO 100)
       CRLF          = chr(13) + chr(10)
       LI_EndorsNo   = SUBFYL.Endors_No
       LC_EndorsNo   = (IF LI_EndorsNo > 0 THEN TRIM(STRING(LI_EndorsNo,">>>>>>>9")) ELSE "")
       LC_SubType    = SUBFYL.Sub_Type
       LD_CYDate     = SUBFYL.Issued.

{insur\FacultAcc.i}

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
  RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-SYSENV".
  ASSIGN LC_CCurCode = ENTRY(2,LC_Work)
         LI_CCDec    = INTEGER(ENTRY(3,LC_Work)).
  RUN lib\GetCYRat.p (LD_CYDate, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
   IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".
  RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,   OUTPUT LD_FCurRate).
   IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".
  ASSIGN LD_LCFacStp = SYSENV.LC_Fxd_Stp * 2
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
   
   LC_Libelle = LC_Libelle + " Rcpt# " + LC_EndorsNo.
   FIND LAST T-GLDOCHDR WHERE T-GLDOCHDR.Fiscal_Year = GC_Fiscal
                          AND T-GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                           NO-LOCK NO-ERROR.
   IF AVAILABLE T-GLDOCHDR
      THEN LI_DocNo = T-GLDOCHDR.Doc_No + 1.
      ELSE LI_DocNo = 1.

   CREATE T-GLDOCHDR.
   ASSIGN T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
          T-GLDOCHDR.Station_No   = INTEGER(GC_Station)
          T-GLDOCHDR.Doc_No       = LI_DocNo
          T-GLDOCHDR.Doc_Date     = TODAY
          T-GLDOCHDR.Doc_Source   = "S3"
          T-GLDOCHDR.Doc_Desc     = "Receipt Facultative: " + LC_Libelle
          T-GLDOCHDR.LC_Credit    = 0
          T-GLDOCHDR.LC_Debit     = 0
          T-GLDOCHDR.Link_Type    = "(S" + LC_SubType + "F)"
          T-GLDOCHDR.Link_Refer   = TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>>>9"))
          T-GLDOCHDR.Nbr_Details  = 0
          T-GLDOCHDR.User_No      = GI_UserNo
          T-GLDOCHDR.Balanced     = no
          T-GLDOCHDR.Posted       = no
          T-GLDOCHDR.Reversed     = no
          LC_AccDocNo             = STRING(T-GLDOCHDR.Fiscal_Year,"9999") + "/" +
                                    STRING(T-GLDOCHDR.Station_No,"99") + "/" +
                                    TRIM(STRING(T-GLDOCHDR.Doc_No,">>>>>>>>9")).
          LR_RECID = RECID(T-GLDOCHDR).
   
   /* Generate FACULTATIVE CESSIONS A/c Details in same Document 
                                    DEBIT           CREDIT
      - R/I Company                                 Ceded Premium - Commis.
      - ...
      - Commission/Ceded Premium                    Tot.Commis/Ceded Prem.
      - Ceded Premium               Ceded Premium
   */
   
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
             LD_TotFacStpCC   = 0
             LI_Work          = 0.

      /* Attention! If Carrier is Self then SKIP it. */
      FOR EACH T-FACESS WHERE T-FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND T-FACESS.PIN <> GI_CoPIN,
          EACH PERSONS WHERE PERSONS.PIN = T-FACESS.PIN NO-LOCK
          BREAK BY T-FACESS.PIN:
          IF FIRST-OF(T-FACESS.PIN) THEN DO:
             LC_FacAccGL = (IF LC_LocalNat = PERSONS.Nationality
                               THEN LC_FacAccLoc
                               ELSE LC_FacAccIntl).
             FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN      = T-FACESS.PIN 
                                   AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code 
                                   AND ACCOUNTS.GL_No    = LC_FacAccGL
                                   AND ACCOUNTS.Acc_Status = no NO-LOCK NO-ERROR.
             IF NOT AVAILABLE ACCOUNTS THEN DO:
                LC_Work = "FACRI-ACC-MISSING-" + TRIM(STRING(T-FACESS.PIN,">>>>>>>9")).
                UNDO GEN-SUB-ACC, RETURN LC_Work.
             END.
             IF ACCOUNTS.Acc_Status THEN DO:
                LC_Work = "FACRI-ACC-STOPPED-" + TRIM(STRING(T-FACESS.PIN,">>>>>>>9")).
                UNDO GEN-SUB-ACC, RETURN LC_Work.
             END.
             ASSIGN LD_Commis  = 0    LD_CededAmt = 0     LD_CededPrm  = 0
                    LD_YrShare = 0    LD_OrComis  = 0.
          END.

          ASSIGN LD_Commis   = LD_Commis   + Round(T-FACESS.CededPrem * T-FACESS.ComRate / 100, LI_FCDec)
                 LD_CededAmt = LD_CededAmt + (T-FACESS.CededPrem - Round(T-FACESS.CededPrem * T-FACESS.ComRate / 100, LI_FCDec))
                 LD_CededPrm = LD_CededPrm + T-FACESS.CededPrem
                 LI_Sign     = 1. /* Allways 1 since Premium is Signed */
          /*MESSAGE "Ceded:" T-FACESS.CededPrem SKIP
                  " Com%:" T-FACESS.ComRate   SKIP
                  " -Com:"   LD_Commis      SKIP
                  "= Net:" LD_CededAmt.*/
          ASSIGN T-FACESS.FCStatus = "6"  /* Acc. Done */
                 T-FACESS.FxdStp   = (IF ACCOUNTS.GL_No = LC_FacAccLoc THEN LD_FCFacStp ELSE 0)
                 T-FACESS.DocNo    = LC_AccDocNo.
          IF T-FACESS.CSerno = (POLCOM.Policy_Seq * 100) THEN
             ASSIGN LD_YrShare = T-FACESS.CededPct 
                    LD_OrComis = T-FACESS.ComRate.

        IF LAST-OF(T-FACESS.PIN) THEN DO:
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

          CREATE T-GLDOCDET.
          ASSIGN LI_Work = LI_Work + 1
                 T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                 T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                 T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                 T-GLDOCDET.Doc_Seq     = LI_Work 
                 T-GLDOCDET.Doc_Date    = T-GLDOCHDR.Doc_Date
                 T-GLDOCDET.Third_Party = yes
                 T-GLDOCDET.PIN         = T-FACESS.PIN
                 T-GLDOCDET.PIN_Seq     = ACCOUNTS.PIN_Seq
                 T-GLDOCDET.GL_No       = ACCOUNTS.GL_No 
                 T-GLDOCDET.Cur_Code    = POLCOM.Cur_Code
                 T-GLDOCDET.Doc_Libelle = LC_Libelle + 
                                        (" (" + TRIM(STRING(LD_YrShare, ">>9.99<%")) +
                                         " - " + TRIM(STRING(LD_OrComis, ">>9.99%")) + " Com)") +
                                        " Ref." + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>>9"))
                 T-GLDOCDET.FC_Amount   = LD_CededAmt
                 T-GLDOCDET.LC_Amount   = (IF SUBFYL.Cur_Code = "01" 
                                            THEN LD_CededAmt
                                            ELSE (Round(LD_CededAmt * LD_FCurRate, LI_LCDec)))
                 T-GLDOCDET.CC_Amount   = LD_CCTotal
                 T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_CededAmt)
                 T-GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                 T-GLDOCDET.Anl_Status  = ""
                 T-GLDOCDET.Formula_ID  = "".
          IF ACCOUNTS.GL_No = LC_FacAccLoc THEN
             ASSIGN T-GLDOCDET.FC_Amount = T-GLDOCDET.FC_Amount + LD_FCFacStp
                    T-GLDOCDET.LC_Amount = T-GLDOCDET.LC_Amount + LD_LCFacStp
                    T-GLDOCDET.CC_Amount = T-GLDOCDET.CC_Amount + LD_CCFacStp
                    T-GLDOCDET.OC_Amount = ABSOLUTE(T-GLDOCDET.FC_Amount)
                    LD_TotFacStpLC     = LD_TotFacStpLC + LD_LCFacStp
                    LD_TotFacStpFC     = LD_TotFacStpFC + LD_FCFacStp
                    LD_TotFacStpCC     = LD_TotFacStpCC + LD_CCFacStp
                    LD_TotCededLC    = LD_TotCededLC    + /* LD_CededAmtLC */
                                       Round(LD_CededAmt * LD_FCurRate,LI_LCDec) + LD_CommisLC
                    LD_TotCededFC    = LD_TotCededFC    + LD_CededPrm
                    LD_TotCededCC    = LD_TotCededCC    + LD_CededAmtCC
                    LD_OurComLC      = LD_OurComLC      + LD_CommisLC
                    LD_OurComFC      = LD_OurComFC      + LD_Commis
                    LD_OurComCC      = LD_OurComCC      + LD_CommisCC
                    LD_TotCededShare = LD_TotCededShare + LD_YrShare.
          ELSE
             ASSIGN LD_TotCededLCInt = LD_TotCededLCInt + /* LD_CededAmtLC */ 
                                       Round(LD_CededAmt * LD_FCurRate,LI_LCDec) + LD_CommisLC
                    LD_TotCededFCInt = LD_TotCededFCInt + LD_CededPrm
                    LD_TotCededCCInt = LD_TotCededCCInt + LD_CededAmtCC
                    LD_OurComLCInt   = LD_OurComLCInt   + LD_CommisLC
                    LD_OurComFCInt   = LD_OurComFCInt   + LD_Commis
                    LD_OurComCCInt   = LD_OurComCCInt   + LD_CommisCC
                    LD_TotCededShInt = LD_TotCededShInt + LD_YrShare.
        END.
      END.

      IF LD_TotCededLC <> 0 THEN DO:        /* Facultative Local */
         CREATE T-GLDOCDET.           /* Ceded Premium Local R/I */
         ASSIGN LI_Work = LI_Work + 1
                T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                T-GLDOCDET.Doc_Seq     = LI_Work 
                T-GLDOCDET.Doc_Date    = T-GLDOCHDR.Doc_Date
                T-GLDOCDET.Third_Party = no
                T-GLDOCDET.PIN         = 0
                T-GLDOCDET.PIN_Seq     = 0
                T-GLDOCDET.GL_No       = LC_RIPremLoc
                T-GLDOCDET.Cur_Code    = "01"
                T-GLDOCDET.Doc_Libelle = LC_Libelle +
                                       " Ceded: " + TRIM(STRING(LD_TotCededShare, ">>9.99<%"))
                T-GLDOCDET.FC_Amount   = - LD_TotCededLC
                T-GLDOCDET.LC_Amount   = - LD_TotCededLC
                T-GLDOCDET.CC_Amount   = - LD_TotCededCC
                T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotCededFC)
                T-GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                T-GLDOCDET.Anl_Status  = ""
                T-GLDOCDET.Formula_ID  = "".      
         IF LD_OurComLC <> 0 THEN DO:
            CREATE T-GLDOCDET.               /* Com on Local Fac. Cessions */
            ASSIGN LI_Work = LI_Work + 1
                T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                T-GLDOCDET.Doc_Seq     = LI_Work 
                T-GLDOCDET.Doc_Date    = T-GLDOCHDR.Doc_Date
                T-GLDOCDET.Third_Party = no
                T-GLDOCDET.PIN         = 0
                T-GLDOCDET.PIN_Seq     = 0
                T-GLDOCDET.GL_No       = LC_RIComLoc
                T-GLDOCDET.Cur_Code    = "01"
                T-GLDOCDET.Doc_Libelle = "Com/" + LC_Libelle + 
                                       " Ceded: " + TRIM(STRING(LD_TotCededShare, ">>9.99<%"))
                T-GLDOCDET.FC_Amount   = LD_OurComLC
                T-GLDOCDET.LC_Amount   = LD_OurComLC
                T-GLDOCDET.CC_Amount   = LD_OurComCC
                T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_OurComFC)
                T-GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                T-GLDOCDET.Anl_Status  = ""
                T-GLDOCDET.Formula_ID  = "".      
         END.
      END.

      IF LD_TotCededLCInt <> 0 THEN DO:      /* Facultative Int'l */
         CREATE T-GLDOCDET.           /* Ceded Premium Int'l R/I */
         ASSIGN LI_Work = LI_Work + 1
                T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                T-GLDOCDET.Doc_Seq     = LI_Work 
                T-GLDOCDET.Doc_Date    = T-GLDOCHDR.Doc_Date
                T-GLDOCDET.Third_Party = no
                T-GLDOCDET.PIN         = 0
                T-GLDOCDET.PIN_Seq     = 0
                T-GLDOCDET.GL_No       = LC_RIPremIntl
                T-GLDOCDET.Cur_Code    = "01"
                T-GLDOCDET.Doc_Libelle = LC_Libelle + 
                                       " Ceded: " + TRIM(STRING(LD_TotCededShInt, ">>9.99<%"))
                T-GLDOCDET.FC_Amount   = - LD_TotCededLCInt
                T-GLDOCDET.LC_Amount   = - LD_TotCededLCInt
                T-GLDOCDET.CC_Amount   = - LD_TotCededCCInt
                T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotCededFCInt)
                T-GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                T-GLDOCDET.Anl_Status  = ""
                T-GLDOCDET.Formula_ID  = "".      
         IF LD_OurComLCInt <> 0 THEN DO:
            CREATE T-GLDOCDET.               /* Com on Local Fac. Cessions */
            ASSIGN LI_Work = LI_Work + 1
                T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                T-GLDOCDET.Doc_Seq     = LI_Work 
                T-GLDOCDET.Doc_Date    = T-GLDOCHDR.Doc_Date
                T-GLDOCDET.Third_Party = no
                T-GLDOCDET.PIN         = 0
                T-GLDOCDET.PIN_Seq     = 0
                T-GLDOCDET.GL_No       = LC_RIComIntl
                T-GLDOCDET.Cur_Code    = "01"
                T-GLDOCDET.Doc_Libelle = "Com/" + LC_Libelle +
                                       " Ceded: " + TRIM(STRING(LD_TotCededShInt, ">>9.99<%"))
                T-GLDOCDET.FC_Amount   = LD_OurComLCInt
                T-GLDOCDET.LC_Amount   = LD_OurComLCInt
                T-GLDOCDET.CC_Amount   = LD_OurComCCInt
                T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_OurComFCInt)
                T-GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                T-GLDOCDET.Anl_Status  = ""
                T-GLDOCDET.Formula_ID  = "".      
         END.
      END.

      IF LD_TotFacStpLC <> 0 THEN DO:        /* Stamps / Facultative Local */
         CREATE T-GLDOCDET.           
         ASSIGN LI_Work = LI_Work + 1
                T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                T-GLDOCDET.Doc_Seq     = LI_Work 
                T-GLDOCDET.Doc_Date    = T-GLDOCHDR.Doc_Date
                T-GLDOCDET.Third_Party = no
                T-GLDOCDET.PIN         = 0
                T-GLDOCDET.PIN_Seq     = 0
                T-GLDOCDET.GL_No       = LC_FacStpLoc
                T-GLDOCDET.Cur_Code    = "01"
                T-GLDOCDET.Doc_Libelle = "Stamps/Fac. " + LC_Libelle
                T-GLDOCDET.FC_Amount   = - LD_TotFacStpLC
                T-GLDOCDET.LC_Amount   = - LD_TotFacStpLC
                T-GLDOCDET.CC_Amount   = - LD_TotFacStpCC
                T-GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotFacStpFC)
                T-GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                T-GLDOCDET.Anl_Status  = ""
                T-GLDOCDET.Formula_ID  = "".      
      END.
      FOR EACH T-FACESS WHERE T-FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND T-FACESS.PIN = GI_CoPIN NO-LOCK:
          ASSIGN T-FACESS.FCStatus  = "6"  /* Acc. Done */
                 T-FACESS.FxdStp    = 0
                 T-FACESS.DocNo     = LC_AccDocNo.
                 T-FACESS.CessNotes = "Extra Retention".
      END.
   
   ASSIGN LI_Work    = 0
          LD_TotDBLC = 0
          LD_TotCRLC = 0.
   FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                         AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                         AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       IF T-GLDOCDET.LC_Amount < 0
          THEN LD_TotDBLC = LD_TotDBLC - T-GLDOCDET.LC_Amount.
          ELSE LD_TotCRLC = LD_TotCRLC + T-GLDOCDET.LC_Amount.
   END.
   ASSIGN T-GLDOCHDR.Nbr_Details = LI_Work
          T-GLDOCHDR.LC_Debit    = LD_TotDBLC 
          T-GLDOCHDR.LC_Credit   = LD_TotCRLC
          T-GLDOCHDR.Balanced    = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).
   IF NOT T-GLDOCHDR.Balanced THEN DO:
      MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LC_Work = GC_Dir + "GLDocErr.txt".
      RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
      RUN util\ViewFilD.w (LC_WORK).
      UNDO GEN-SUB-ACC, RETURN "NOT-BALANCED".
   END.
END.

RETURN "".

/* eof insur\GRecFac.p */
