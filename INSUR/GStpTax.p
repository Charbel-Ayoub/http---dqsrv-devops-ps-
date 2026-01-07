/*   File: insur\GStpTax.p
  Purpose: Generate Stamps & Tax A/c Document

*/

DEF PARAMETER BUFFER    SUBFYL       FOR SUBFYL.
DEF PARAMETER BUFFER    PRODUCT      FOR PRODUCT.
DEF PARAMETER BUFFER    SYSENV       FOR SYSENV.
DEF INPUT  PARAMETER    LD_WHAmtFC   AS DEC   NO-UNDO.
DEF INPUT  PARAMETER    LD_WHAmtLC   AS DEC   NO-UNDO.
DEF INPUT  PARAMETER    LL_WHOnAgent AS LOG   NO-UNDO.
DEF INPUT  PARAMETER    LC_TrnType   AS CHAR  NO-UNDO.
DEF OUTPUT PARAMETER    PR_DocRecID  AS RECID NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE REFUND-PREMIUM   "REFUND-PREMIUM"

&SCOPED-DEFINE GL-PREM-ISSUED   "_GL-PREM-ISSUED"
&SCOPED-DEFINE CHARGES          "CHARGES"

&SCOPED-DEFINE GL-AGENTS        "_GL-AGENTS"
&SCOPED-DEFINE ON-AGENT         "CHARGES-STP-TAX"
&SCOPED-DEFINE ON-COMPANY       "TAXES-OUR-CHG"

DEF VAR LI_Work         AS INT     NO-UNDO.
DEF VAR LL_Work         AS LOG     NO-UNDO.
DEF VAR LC_Work         AS CHAR    NO-UNDO.
DEF VAR LC_Program      AS CHAR    NO-UNDO.
DEF VAR LC_OnAgtAcc     AS CHAR    NO-UNDO.
DEF VAR LC_OnCompany    AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc   AS CHAR    NO-UNDO.
DEF VAR LC_CCur         AS CHAR    NO-UNDO.
DEF VAR LD_CCYRate      AS DEC     NO-UNDO.
DEF VAR LI_Sign         AS INT     NO-UNDO.
DEF VAR LR_Recid        AS RECID   NO-UNDO.

DEF VAR LD_TotDBLC   AS DEC    NO-UNDO.
DEF VAR LD_TotCRLC   AS DEC    NO-UNDO.

IF LC_TrnType = "B" THEN DO:    /* Born Dead Cancellation */
   IF SUBFYL.FC_Total < 0 THEN DO:        /* Original Was a Positive Premium */
      ASSIGN LC_Work = {&UNPAID-PREMIUM}
             LI_Sign = 1.
   END.
   ELSE DO:                               /* Original Was a Negative Premium */
      ASSIGN LC_Work = {&REFUND-PREMIUM}
             LI_Sign = - 1.
   END.
   RUN lib\GetGLAcc.p ({&GL-END-MONTH} , LC_Work,
                       (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                       OUTPUT LC_UnpPremAcc).
    IF RETURN-VALUE = "ERROR" THEN RETURN LC_Work.
END.
ELSE DO:                       /* Cancellation Endorsement */
   ASSIGN LI_Sign = 1.
   RUN lib\GetGLAcc.p ({&GL-PREM-ISSUED} , {&CHARGES},
                       (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                       OUTPUT LC_UnpPremAcc).
    IF RETURN-VALUE = "ERROR" THEN RETURN "CHARGES-ACC".
END.


RUN lib\GetGLAcc.p ({&GL-AGENTS} , {&ON-AGENT}, "01",
                    OUTPUT LC_OnAgtAcc).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ON-AGT-ACC".
RUN lib\GetGLAcc.p ({&GL-AGENTS} , {&ON-COMPANY}, 
                    PRODUCT.Br_Code + PRODUCT.Acc_Dest,
                    OUTPUT LC_OnCompany).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ON-COMPANY-ACC".
LC_CCur    = SYSENV.Budget_Cur.
RUN lib\GetCYRat.p (TODAY, LC_CCur, OUTPUT LD_CCYRate).

GEN-SUB-ACC:
DO TRANSACTION
   ON ERROR  UNDO GEN-SUB-ACC, RETURN "ERROR"
   ON ENDKEY UNDO GEN-SUB-ACC, RETURN "ERROR"
   ON STOP   UNDO GEN-SUB-ACC, RETURN "ERROR"
   ON QUIT   UNDO GEN-SUB-ACC, RETURN "ERROR":

   LC_Work = TRIM(SUBFYL.Product) + "/" + TRIM(STRING(SUBFYL.Policy_No)) + 
             (IF SUBFYL.Endors_No > 0 THEN ("-" + TRIM(STRING(SUBFYL.Endors_No)))
                                      ELSE "").
   /* Create Void Document with 2 Details */
   RUN acc\gl\MakeDoc.p (2, OUTPUT LR_RECID).
   /* Update Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCHDR THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCHDR-MISSING".

   ASSIGN GLDOCHDR.Doc_Desc    = "Stamps & Taxes on " + STRING(LL_WHOnAgent,"Agent/Our") + 
                                 " a/c, on Policy no. " + LC_Work
          GLDOCHDR.Doc_Date    = TODAY
          GLDOCHDR.Doc_Source  = "ST"
          GLDOCHDR.LC_Credit   = 0
          GLDOCHDR.LC_Debit    = 0
          GLDOCHDR.Link_Refer  = TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>>>9"))
          GLDOCHDR.Link_Type   = "(ST)"
          GLDOCHDR.Balanced    = no.
   FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                   AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                   AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                   AND GLDOCDET.Doc_Seq     = 1 
                   EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCDET THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCDET1-MISSING".   
   ASSIGN GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_NO       = LC_UnpPremAcc
          GLDOCDET.Doc_Libelle = "Stp/Tax. /" + LC_Work
          GLDOCDET.Cur_Code    = "01"
          GLDOCDET.FC_Amount   = (LI_Sign * LD_WHAmtLC)
          GLDOCDET.LC_Amount   = GLDOCDET.FC_Amount
          GLDOCDET.CC_Amount   = (LI_Sign * 
                                  (IF SUBFYL.Cur_Code = LC_CCur 
                                      THEN LD_WHAmtFC
                                      ELSE ROUND(LD_WHAmtLC / LD_CCYRate, 2)))
          GLDOCDET.Org_Cur     = SUBFYL.Cur_Code
          GLDOCDET.OC_Amount   = ABSOLUTE(LD_WHAmtFC).
   FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                   AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                   AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                   AND GLDOCDET.Doc_Seq     = 2
                   EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE GLDOCDET THEN 
      UNDO GEN-SUB-ACC, RETURN "DOCDET2-MISSING".   
   ASSIGN GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_NO       = (IF LL_WHOnAgent THEN LC_OnAgtAcc ELSE LC_OnCompany)
          GLDOCDET.Doc_Libelle = "Stp/Tax. /" + LC_Work
          GLDOCDET.Cur_Code    = "01"
          GLDOCDET.FC_Amount   = - (LI_Sign * LD_WHAmtLC)
          GLDOCDET.LC_Amount   = GLDOCDET.FC_Amount
          GLDOCDET.CC_Amount   = - (LI_Sign * 
                                     (IF SUBFYL.Cur_Code = LC_CCur 
                                         THEN LD_WHAmtFC
                                         ELSE ROUND(LD_WHAmtLC / LD_CCYRate, 2)))
          GLDOCDET.Org_Cur     = SUBFYL.Cur_Code
          GLDOCDET.OC_Amount   = ABSOLUTE(LD_WHAmtFC).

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

   /* Post Created Document */
   RUN acc\gl\Doc-Post.p (LR_RECID).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Error [" + RETURN-VALUE + "]Occured While Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LC_Work = GC_Dir + "GLDocErr.txt".
      RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
      RUN util\ViewFild.w (LC_WORK).
      UNDO GEN-SUB-ACC, RETURN "ERROR-POSTING".
   END.
   PR_DocRecID = LR_RecID.
END.
RETURN "".
