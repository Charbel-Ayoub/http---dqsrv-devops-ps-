/*   File: insur\GRcpInAc.p
  Purpose: Generate Receipt Acc. Document in A/c
*/

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.

{incl\sysvar.i}

DEF VAR LL_NewPolicy  AS LOG     NO-UNDO.
DEF VAR LL_Amendment  AS LOG     NO-UNDO.
DEF VAR LL_Renewal    AS LOG     NO-UNDO.
DEF VAR LL_Proposal   AS LOG     NO-UNDO.
DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.

DEF VAR LC_DebitAcc   AS CHAR    NO-UNDO.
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
DEF VAR LD_CCDPaym    AS DEC     NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.
DEF VAR LI_CCDec         AS INT  NO-UNDO.
DEF VAR LI_FCDec         AS INT  NO-UNDO.
DEF VAR LI_LCDec         AS INT  NO-UNDO.

&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  TRANSITORY-ACC   "_GL-TRANSITORY"
&SCOPED-DEFINE  PREMIUM-INCOME   "REG-ACC-PROD"

  RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CUR".
  ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).
  RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN RETURN "NO-FC-CUR".
  ASSIGN LI_FCDec = INTEGER(ENTRY(3,LC_Work)).

/************* Get Account Nos. ***************/
ASSIGN LC_Libelle = "Pol# " + POLCOM.Product + "/" +
                    TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
       LI_WORK       = (POLCOM.Policy_Seq MODULO 100)
       LL_Amendment  = (LI_WORK = 99)
       LL_NewPolicy  = (POLCOM.Policy_Seq = 0)
       LL_Renewal    = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal   = (POLCOM.Rec_Type = "0")
       LI_EndorsNo   = SUBFYL.Endors_No
       LC_EndorsNo   = (IF LI_EndorsNo > 0 THEN TRIM(STRING(LI_EndorsNo,">>>>>>>9")) ELSE "")
       LC_SubType    = SUBFYL.Sub_Type
       LD_CYDate     = SUBFYL.Issued.

RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&UNPAID-PREMIUM}, 
                    (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                    OUTPUT LC_UnpPremAcc).
 IF RETURN-VALUE = "ERROR" THEN RETURN "UNP-PREM-AC-MISSING".

RUN lib\GetGLAcc.p ({&TRANSITORY-ACC} , {&PREMIUM-INCOME}, 
                    (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                    OUTPUT LC_PremIncAcc).
 IF RETURN-VALUE = "ERROR" THEN RETURN "PREM-INC-AC-MISSING".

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

GEN-SUB-ACC:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
   
   ASSIGN LC_Libelle = LC_Libelle + " Receipt# " + LC_EndorsNo.
   
   FIND ACCOUNTS WHERE ACCOUNTS.PIN     = SUBFYL.Acc_PIN
                   AND ACCOUNTS.PIN_Seq = SUBFYL.Acc_PIN_Seq
                    NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN
      UNDO GEN-SUB-ACC, RETURN "PIN-ACC-MISSING".
   ASSIGN LC_DebitAcc   = ACCOUNTS.GL_No
          LC_AccLibelle = LC_Libelle
          LC_Work       = "".
   IF POLCOM.Who_Pays <> "C" THEN 
      RUN lib\GetPName.p (POLCOM.PIN, no, OUTPUT LC_Work).
   ELSE
      IF POLCOM.PIN <> POLCOM.InsPIN THEN
         RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Work).
   LC_AccLibelle = LC_Libelle + " " + LC_Work.
   
   /* Create Void Document with 2 Details */
   RUN acc\gl\MakeDoc.p (2, OUTPUT LR_RECID).

   /* Update Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCHDR THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCHDR-MISSING".

   ASSIGN GLDOCHDR.Doc_Desc    = "Subscription of " + LC_Libelle
          GLDOCHDR.Doc_Date    = SUBFYL.Issued
          GLDOCHDR.Doc_Source  = "S" + LC_SubType
          GLDOCHDR.LC_Credit   = 0
          GLDOCHDR.LC_Debit    = 0
          GLDOCHDR.Link_Refer  = TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>>>9"))
          GLDOCHDR.Link_Type   = "(" + "S" + LC_SubType + ")"
          GLDOCHDR.Balanced    = no.

   IF SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN
      ASSIGN LD_CCTotal = SUBFYL.FC_Total
             LD_CCDPaym = 0.
   ELSE
      ASSIGN LD_CCTotal = ROUND(SUBFYL.LC_Total / LD_CCurRate, LI_CCDec)
             LD_CCDPaym = 0.

   /* DEBIT Transaction */
   FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                   AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                   AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                   AND GLDOCDET.Doc_Seq     = 1 
                   EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCDET THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCDET1-MISSING".   
   
   ASSIGN GLDOCDET.Third_Party = yes
          GLDOCDET.PIN         = SUBFYL.Acc_PIN
          GLDOCDET.PIN_Seq     = SUBFYL.Acc_PIN_Seq
          GLDOCDET.Cur_Code    = SUBFYL.Cur_Code
          GLDOCDET.FC_Amount   = - SUBFYL.FC_Total
          GLDOCDET.Doc_Libelle = LC_AccLibelle.
      
   ASSIGN GLDOCDET.GL_No       = LC_DebitAcc
          GLDOCDET.CC_Amount   = - LD_CCTotal
          GLDOCDET.LC_Amount   = - SUBFYL.LC_Total
          GLDOCDET.Org_Cur     = SUBFYL.Cur_Code
          GLDOCDET.OC_Amount   = SUBFYL.FC_Total.

   /* CREDIT Transaction */
   FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                   AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                   AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                   AND GLDOCDET.Doc_Seq     = 2
                   EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCDET THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCDET2-MISSING".   
   
   ASSIGN GLDOCDET.GL_No       = LC_PremIncAcc
          GLDOCDET.Cur_Code    = "01"           /* Allways in Local C/Y */
          GLDOCDET.FC_Amount   = SUBFYL.LC_Total
          GLDOCDET.Doc_Libelle = LC_Libelle
          GLDOCDET.CC_Amount   = LD_CCTotal
          GLDOCDET.LC_Amount   = SUBFYL.LC_Total
          GLDOCDET.Org_Cur     = SUBFYL.Cur_Code
          GLDOCDET.OC_Amount   = SUBFYL.FC_Total.
   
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
      MESSAGE "Error [" + RETURN-VALUE + "]Occured While Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LC_Work = GC_Dir + "GLDocErr.txt".
      RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
      RUN util\ViewFilD.w (LC_WORK).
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

/* eof insur\GRcpInAc.p */
