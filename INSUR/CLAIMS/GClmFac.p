/*   File: insur\Claims\GClmFac.p
  Purpose: Generate Claim Facultative Document
*/

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER CLAIMS  FOR CLAIMS.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF INPUT  PARAMETER PI_CessionNo AS INT   NO-UNDO.
DEF OUTPUT PARAMETER PC_DocNo     AS CHAR  NO-UNDO.

DEF BUFFER B-FACESS FOR FACESS.

{\dqprog\incl\sysvar.i}

DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LC_DetType    AS CHAR    NO-UNDO.
DEF VAR LC_PolCur     AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LR_RECID      AS RECID   NO-UNDO.
DEF VAR LD_CCTotal    AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LD_FCurRate   AS DEC     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.

DEF VAR LI_Sign          AS INT  NO-UNDO.
DEF VAR LD_CededAmt      AS DEC  NO-UNDO.
DEF VAR LD_CededAmtLC    AS DEC  NO-UNDO.
DEF VAR LD_CededAmtCC    AS DEC  NO-UNDO.
DEF VAR LD_TotCededLC    AS DEC  NO-UNDO.     /* Local R/I */
DEF VAR LD_TotCededFC    AS DEC  NO-UNDO.
DEF VAR LD_TotCededCC    AS DEC  NO-UNDO.
DEF VAR LD_TotCededLCInt AS DEC  NO-UNDO.     /* Int'l R/I */
DEF VAR LD_TotCededFCInt AS DEC  NO-UNDO.
DEF VAR LD_TotCededCCInt AS DEC  NO-UNDO.
DEF VAR LD_TotCededShare AS DEC  NO-UNDO.
DEF VAR LD_TotCededShInt AS DEC  NO-UNDO.

DEF VAR LC_FacAccLoc     AS CHAR NO-UNDO.
DEF VAR LC_FacAccIntl    AS CHAR NO-UNDO.
DEF VAR LC_RIClaimLoc    AS CHAR NO-UNDO.
DEF VAR LC_RIClaimIntl   AS CHAR NO-UNDO.
DEF VAR LC_RIRecovLoc    AS CHAR NO-UNDO.
DEF VAR LC_RIRecovIntl   AS CHAR NO-UNDO.

DEF VAR LC_LibType       AS CHAR NO-UNDO.
DEF VAR LC_LibRef        AS CHAR NO-UNDO.
DEF VAR LI_CurDec        AS INT  NO-UNDO.
DEF VAR LI_LCDec         AS INT  NO-UNDO.
DEF VAR LI_CCDec         AS INT  NO-UNDO.

&SCOPED-DEFINE  RI-CLAIMS          "_GL-CLAIMS"
&SCOPED-DEFINE  RI-CLAIM-LOC       "RI-CLAIM-LOCAL"
&SCOPED-DEFINE  RI-CLAIM-INTL      "RI-CLAIM-INTL"
&SCOPED-DEFINE  RI-RECOV-LOC       "RI-RECOVERY-LOCAL"
&SCOPED-DEFINE  RI-RECOV-INTL      "RI-RECOVERY-INTL"

&SCOPED-DEFINE  CUR-ACCOUNTS     "_GL-ACCOUNTS"
&SCOPED-DEFINE  FAC-CUR-ACC-LOC   LC_LocalFacAcc
&SCOPED-DEFINE  FAC-CUR-ACC-INTL  LC_IntlFacAcc
DEF VAR LC_LocalFacAcc      AS CHAR NO-UNDO.
DEF VAR LC_IntlFacAcc       AS CHAR NO-UNDO.
DEF VAR LC_FacAccGL         AS CHAR NO-UNDO.
DEF VAR LC_LocalNat         AS CHAR NO-UNDO.
{insur\FacultAcc.i}

/************* Get Account Nos. ***************/
FIND PERSONS WHERE PERSONS.PIN = GI_CoPIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "NO-COPIN".
ASSIGN LC_LocalNat = PERSONS.Nationality.

ASSIGN LC_Libelle = CLAIMS.Sub_Journal + "/" + 
                            STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                            TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                    " Pol# " + POLCOM.Product + "/" +
                    TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
       LD_CYDate  = TODAY.
RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CYCODE".
ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
  RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CC-CYCODE".
  ASSIGN LC_CCurCode = ENTRY(2,LC_Work)
         LI_CCDec    = INTEGER(ENTRY(3,LC_Work)).
  RUN lib\GetCYRat.p (LD_CYDate, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
   IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CC-CYRATES".
  RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,   OUTPUT LD_FCurRate).
   IF RETURN-VALUE = "ERROR" THEN RETURN "NO-POL-CYRATES".

FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = PI_CessionNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CLAIMDET THEN RETURN "NO-CLAIMDET-REC".
ASSIGN LC_DetType = ENTRY(INTEGER(CLAIMDET.RecType),",Expert Fees,Legal Fees,Claim Settlement,Recovery/Claim").
RUN lib\GetCYDes.p (CLAIMDET.Cur_Code, no, OUTPUT LC_Work).
ASSIGN LC_PolCur = ENTRY(2, LC_Work)
       LI_CurDec = INTEGER(ENTRY(3,LC_Work)).

GEN-SUB-ACC:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
   
   /* Create Void Document with 2 Details */
   RUN acc\gl\MakeDoc.p (0, OUTPUT LR_RECID).

   /* Update Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCHDR THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCHDR-MISSING".

   ASSIGN GLDOCHDR.Doc_Desc    = "Facultative Settlement " + LC_Libelle + 
                                 " - Transaction Ref: " + TRIM(STRING(PI_CessionNo,">>>>>>>>>9")) +
                                 " Amount: " + LC_PolCur + " " + TRIM(STRING(CLAIMDET.FC_Amount,"->>>>>>>>>>>9.99<")) + 
                                 " as " + LC_DetType
          GLDOCHDR.Doc_Date    = TODAY
          GLDOCHDR.Doc_Source  = "F1"
          GLDOCHDR.LC_Credit   = 0
          GLDOCHDR.LC_Debit    = 0
          GLDOCHDR.Link_Refer  = TRIM(STRING(PI_CessionNo,">>>>>>>>>9"))
          GLDOCHDR.Link_Type   = "(F1)"
          GLDOCHDR.Balanced    = no
          PC_DocNo = GLDOCHDR.Fiscal_Year + "/" + 
                     STRING(GLDOCHDR.Station_No ,  "999") + "/" +
                     TRIM(STRING(GLDOCHDR.Doc_No,  ">>>>>>>>9")).


   /* Generate FACULTATIVE CESSIONS A/c Details in same Document 
                                    DEBIT           CREDIT
      - R/I Company                 ClaimAmount
      - ...
      - R/I Share on Claims                         ClaimAmount
   */
   
   /* Get G/L Accounts **********************/
        RUN lib\GetGLAcc.p ({&CUR-ACCOUNTS}, {&FAC-CUR-ACC-LOC}, 
                            POLCOM.Cur_Code, OUTPUT LC_FacAccLoc).
         IF RETURN-VALUE = "ERROR" THEN RETURN "FAC-CUR-LOCAL".
        RUN lib\GetGLAcc.p ({&CUR-ACCOUNTS}, {&FAC-CUR-ACC-INTL}, 
                            POLCOM.Cur_Code, OUTPUT LC_FacAccIntl).
         IF RETURN-VALUE = "ERROR" THEN RETURN "FAC-CUR-INTL".

        RUN lib\GetGLAcc.p ({&RI-CLAIMS} , {&RI-CLAIM-LOC}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIClaimLoc).
         IF RETURN-VALUE = "ERROR" THEN RETURN "RI-CLAIM-LOC".
        RUN lib\GetGLAcc.p ({&RI-CLAIMS} , {&RI-CLAIM-INTL}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIClaimIntl).
         IF RETURN-VALUE = "ERROR" THEN RETURN "RI-CLAIM-LOCAL".

        RUN lib\GetGLAcc.p ({&RI-CLAIMS} , {&RI-RECOV-LOC}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIRecovLoc).
         IF RETURN-VALUE = "ERROR" THEN RETURN "RI-RECOV-LOC".
        RUN lib\GetGLAcc.p ({&RI-CLAIMS} , {&RI-RECOV-INTL}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                            OUTPUT LC_RIRecovIntl).
         IF RETURN-VALUE = "ERROR" THEN RETURN "RI-RECOV-LOCAL".
   /* ***************************************/

      ASSIGN LD_TotCededLC    = 0
             LD_TotCededFC    = 0
             LD_TotCededCC    = 0
             LD_TotCededLCInt = 0
             LD_TotCededFCInt = 0
             LD_TotCededCCInt = 0
             LD_TotCededShare = 0
             LD_TotCededShInt = 0
             LC_LibType       = "Claim".

      FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND FACESS.CSerNo    = PI_CessionNo
                        AND FACESS.CSign     > 6  /* Claim/Recovery */
                        AND FACESS.FCStatus  = "5" /* Issued Not Printed */
                        AND FACESS.PIn      <> GI_CoPIN /* Exclude Self */
                         NO-LOCK,
          EACH PERSONS WHERE PERSONS.PIN = FACESS.PIN NO-LOCK:
          IF FACESS.CededPrem = 0 THEN NEXT.     /* Disregard 0 Amounts */
          ASSIGN LC_LibType  = (IF FACESS.CededPrem > 0 THEN "Recovery" ELSE "Claim")
                 LC_LibRef   = FACESS.ConfirmRef
                 LC_FacAccGL = (IF LC_LocalNat = PERSONS.Nationality
                                   THEN LC_FacAccLoc
                                   ELSE LC_FacAccIntl).
          FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN      = FACESS.PIN 
                                AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code 
                                AND ACCOUNTS.GL_No    = LC_FacAccGL
                                 NO-LOCK NO-ERROR.
          IF NOT AVAILABLE ACCOUNTS THEN DO:
             LC_Work = "FACRI-ACC-MISSING-" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
             UNDO GEN-SUB-ACC, RETURN LC_Work.
          END.
          IF ACCOUNTS.Acc_Status THEN DO:
             LC_Work = "FACRI-ACC-STOPPED-" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
             UNDO GEN-SUB-ACC, RETURN LC_Work.
          END.
          ASSIGN LD_CededAmt = FACESS.CededPrem
                 LI_Sign     = 1. /* Allways 1 since Premium is Signed */
          /* MESSAGE "Ceded:" FACESS.CededPrem. */

          IF POLCOM.Cur_Code = "01" THEN 
             ASSIGN LD_CededAmtLC = FACESS.CededPrem * LI_Sign.
          ELSE
             ASSIGN LD_CededAmtLC = (Round(FACESS.CededPrem * LD_FCurRate, LI_LCDec)) * LI_Sign.

          IF POLCOM.Cur_Code = SYSENV.Budget_Cur THEN
             ASSIGN LD_CCTotal    = LD_CededAmt
                    LD_CededAmtCC = FACESS.CededPrem * LI_Sign.
          ELSE
             ASSIGN LD_CCTotal    = ROUND( LD_CededAmtLC / LD_CCurRate, LI_CCDec)
                    LD_CededAmtCC = LD_CCTotal.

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
                 GLDOCDET.Doc_Libelle = "Y/Shr " + TRIM(STRING(FACESS.CededPct, ">>9.99%")) +
                    (IF FACESS.CededPrem > 0 THEN " R/" ELSE " C/") + 
                    CLAIMS.Sub_Journal + "/" + 
                    STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                    TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + " Pol# " +
                    POLCOM.Product + "/" +
                    TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                    " Ref." + FACESS.ConfirmRef
                 GLDOCDET.FC_Amount   = LD_CededAmt
                 GLDOCDET.LC_Amount   = (IF POLCOM.Cur_Code = "01" 
                                            THEN LD_CededAmt
                                            ELSE (Round(LD_CededAmt * LD_FCurRate, LI_LCDec)))
                 GLDOCDET.CC_Amount   = LD_CCTotal
                 GLDOCDET.OC_Amount   = ABSOLUTE(LD_CededAmt)
                 GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                 GLDOCDET.Anl_Status  = ""
                 GLDOCDET.Formula_ID  = "".
          IF ACCOUNTS.GL_No = LC_FacAccLoc THEN
             ASSIGN LD_TotCededLC    = LD_TotCededLC    + LD_CededAmtLC
                    LD_TotCededFC    = LD_TotCededFC    + (FACESS.CededPrem * LI_Sign)
                    LD_TotCededCC    = LD_TotCededCC    + LD_CededAmtCC
                    LD_TotCededShare = LD_TotCededShare + FACESS.CededPct.
          ELSE
             ASSIGN LD_TotCededLCInt = LD_TotCededLCInt + LD_CededAmtLC
                    LD_TotCededFCInt = LD_TotCededFCInt + (FACESS.CededPrem * LI_Sign)
                    LD_TotCededCCInt = LD_TotCededCCInt + LD_CededAmtCC
                    LD_TotCededShInt = LD_TotCededShInt + FACESS.CededPct.

          FIND B-FACESS WHERE RECID(B-FACESS) = RECID(FACESS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-FACESS THEN DO:
             LC_Work = "FACRI-REC-LOCKED" + TRIM(STRING(FACESS.PIN,">>>>>>>9")).
             UNDO GEN-SUB-ACC, RETURN LC_Work.
          END.
          ASSIGN B-FACESS.FCStatus = "6".  /* Acc. Done */
          FIND B-FACESS WHERE RECID(B-FACESS) = RECID(FACESS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      
      END.

      IF LD_TotCededLC <> 0 THEN DO:        /* Facultative Local */
         CREATE GLDOCDET.           /* Local R/I Share */
         ASSIGN LI_Work = LI_Work + 1
                GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                GLDOCDET.Station_No  = GLDOCHDR.Station_No
                GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                GLDOCDET.Doc_Seq     = LI_Work 
                GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                GLDOCDET.Third_Party = no
                GLDOCDET.PIN         = 0
                GLDOCDET.PIN_Seq     = 0
                GLDOCDET.GL_No       = (IF LD_TotCededLC > 0 THEN LC_RIRecovLoc ELSE LC_RIClaimLoc)
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = (IF LD_TotCededLC > 0 THEN "Rcvry/" ELSE "Claim/") + 
                    CLAIMS.Sub_Journal + "/" + 
                    STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                    TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + "-" +
                    POLCOM.Product + "/" +
                    TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                    " Ceded:" + TRIM(STRING(LD_TotCededShare, ">>9.99%"))
                GLDOCDET.FC_Amount   = - LD_TotCededLC
                GLDOCDET.LC_Amount   = - LD_TotCededLC
                GLDOCDET.CC_Amount   = - LD_TotCededCC
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotCededFC)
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
                GLDOCDET.GL_No       = (IF LD_TotCededLCInt > 0 THEN LC_RIRecovIntl ELSE LC_RIClaimIntl)
                GLDOCDET.Cur_Code    = "01"
                GLDOCDET.Doc_Libelle = (IF LD_TotCededLCInt > 0 THEN "Rcvry/" ELSE "Claim/") + 
                    CLAIMS.Sub_Journal + "/" + 
                    STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                    TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) + "-" +
                    POLCOM.Product + "/" +
                    TRIM(STRING(POLCOM.Policy_No,">>>>>>>9")) +
                    " Ceded:" + TRIM(STRING(LD_TotCededShInt, ">>9.99%"))
                GLDOCDET.FC_Amount   = - LD_TotCededLCInt
                GLDOCDET.LC_Amount   = - LD_TotCededLCInt
                GLDOCDET.CC_Amount   = - LD_TotCededCCInt
                GLDOCDET.OC_Amount   = ABSOLUTE(LD_TotCededFCInt)
                GLDOCDET.Org_Cur     = POLCOM.Cur_Code
                GLDOCDET.Anl_Status  = ""
                GLDOCDET.Formula_ID  = "".      
      END.
   ASSIGN GLDOCHDR.Doc_Desc    = "Facultative Settlement of " + LC_LibType + " " + LC_Libelle +
                                 " Reference: " + LC_LibRef + 
                                 " - Amount: " + LC_PolCur + " " + TRIM(STRING(CLAIMDET.FC_Amount,"->>>>>>>>>>>9.99<")) + 
                                 " as " + LC_DetType.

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
            RUN util\ViewFilD.w (LC_WORK).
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
         RUN util\ViewFilD.w (LC_WORK).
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
      RUN util\ViewFile.w (LC_WORK).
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

/* eof insur\Claims\GClmFac.p */
