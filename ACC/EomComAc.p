/*   File: insur\Eom-ComAcc.p
  Purpose: Generate Commission Acc. Document based on Subscription that have 
           Commission Rates Break By Accounting Destination.
*/
{incl\sysvar.i}
&SCOPED-DEFINE  DIR-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE  PAID-DIR          "PAID-DIR"
&SCOPED-DEFINE COM-TOPAY          "COM-TOPAY"

DEF VAR LC_WORK       AS CHAR  NO-UNDO.
DEF VAR LC_Libelle    AS CHAR  NO-UNDO.
DEF VAR LC_Station    AS CHAR  NO-UNDO.
DEF VAR LC_AccDocNo   AS CHAR  NO-UNDO.
DEF VAR LC_ComToPay   AS CHAR  NO-UNDO.
DEF VAR LC_ComPaid    AS CHAR  NO-UNDO.
DEF VAR LI_NewDoc     AS INT   NO-UNDO.
DEF VAR LI_LCDec      AS INT   NO-UNDO.
DEF VAR LI_CCDec      AS INT   NO-UNDO.
DEF VAR LI_WORK       AS INT   NO-UNDO.
DEF VAR dComAmt       AS DEC   NO-UNDO.
DEF VAR dComAmtLC     AS DEC   NO-UNDO.
DEF VAR dComAmtFC     AS DEC   NO-UNDO.
DEF VAR dComAmtCC     AS DEC   NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR  NO-UNDO.
DEF VAR LD_CCurRate   AS DEC   NO-UNDO.
DEF VAR LD_FCurRate   AS DEC   NO-UNDO.
DEF VAR LD_CYDate     AS DATE  NO-UNDO.
DEF VAR LR_RECID      AS RECID NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC   NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC   NO-UNDO.
DEF VAR LD_BegMonth   AS Date  NO-UNDO.
DEF VAR LD_EndMonth   AS Date  NO-UNDO.
DEF VAR LI_LastDay    AS INT   NO-UNDO.
DEF VAR LI_Month      AS INT   NO-UNDO.
DEF VAR LC_JrnlDate   AS CHAR  NO-UNDO.
DEF VAR LI_Year       AS INT   NO-UNDO.
DEF VAR LD_TCOMFC     AS DEC   NO-UNDO.
DEF VAR LD_TCOMLC     AS DEC   NO-UNDO.
DEF VAR LD_PREMFC     AS DEC   NO-UNDO.
DEF VAR LD_PREMLC     AS DEC   NO-UNDO.
DEFINE TEMP-TABLE ACCDEST NO-UNDO
  FIELD Acc_Dest LIKE SUBFYL.ACC_DEST
  FIELD Br_Code  LIKE PRODUCT.Br_Code
  FIELD LC_TOTAL LIKE SUBFYL.LC_TOTAL
  INDEX ByAccDest ACC_DEST.
MESSAGE "Now The System Will Generate Accounting For Commissions To Pay." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
SESSION:SET-WAIT-STATE("GENERAL").
FIND LAST CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" NO-LOCK NO-ERROR. 
IF NOT AVAILABLE CODES THEN DO:
  MESSAGE "Something Wrong!, No Subscriptions" SKIP(1)
          "were Generated Before!" SKIP(1)
     VIEW-AS ALERT-BOX ERROR.
  RETURN "ERROR".
END.
ASSIGN LC_JrnlDate = TRIM(CODES.CODE)
     LI_MONTH    = INT(ENTRY(2,CODES.CODE,"/")) 
     LI_Year     = INT(ENTRY(1,CODES.CODE,"/")).
IF CODES.Eng_Short <> "yes" THEN DO:
 MESSAGE "Subscription Journals for:" LC_JrnlDate SKIP(1)
         "Contain Error(s) - Clear Error(s) and Retry!" SKIP(1)
    VIEW-AS ALERT-BOX ERROR.
 RETURN "ERROR".
END.
IF CODES.Arb_Short <> "yes" THEN DO:
 MESSAGE "Subscription Journals for:" LC_JrnlDate SKIP
         "Were Created BUT NOT Printed." SKIP(1)
         "  Print Journals and Retry!" SKIP(1)
    VIEW-AS ALERT-BOX ERROR.
 RETURN "ERROR".
END.
IF CODES.Frn_Short = "yes" THEN DO:
 MESSAGE "EOM Payable Commissions Accounting for:" LC_JrnlDate SKIP(1)
         "were Generated Before!" SKIP(1)
    VIEW-AS ALERT-BOX ERROR.
 RETURN "ERROR".
END.
LD_BegMonth = DATE(LI_Month,1,LI_Year).
RUN lib\LastDay.p(LD_BegMonth, OUTPUT LI_LastDay).
LD_EndMonth = DATE(LI_Month, LI_LastDay, LI_Year).
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF RETURN-VALUE = "ERROR" THEN DO:
    MESSAGE "NO-SYSENV"
    VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.
RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN DO:
    MESSAGE "NO-CC-CUR"
    VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.
ASSIGN LC_CCurCode = ENTRY(2,LC_Work)
     LI_CCDec    = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYRat.p (LD_EndMonth, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
IF RETURN-VALUE = "ERROR" THEN DO:
    MESSAGE "OLD-CY-RATES"
    VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.

RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN DO:
    MESSAGE "NO-LC-CUR"
    VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.

ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).

RUN lib\SysParam.p ("_SYSTEM.INI", "_EOM-STATION", OUTPUT LC_Station).
IF RETURN-VALUE = "ERROR" THEN DO:
    MESSAGE "Could not find EOM Station"
    VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.

FOR EACH JOURNAL /*WHERE JOURNAL.SUB_JOURNAL = "05"*/  NO-LOCK, 
  EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                AND SUBFYL.ISSUED     >= LD_BegMonth
                AND SUBFYL.ISSUED     <= LD_EndMonth 
              /*  AND SUBFYL.SRC_OF_BUS  = "0"*/ /*DIRECT BUSINESS ONLY*/ 
               /* AND SUBFYL.FC_NET     <> 0 */  NO-LOCK,
  EACH POLCOM  WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK,
  EACH PRODUCT WHERE PRODUCT.Product = SUBFYL.PRODUCT NO-LOCK
  BREAK BY SUBFYL.Acc_Dest:
  IF FIRST-OF(SUBFYL.Acc_Dest) THEN DO:
      ASSIGN  LD_TCOMFC = 0
              LD_TCOMLC = 0.
     CREATE ACCDEST.
  END.
  CASE POLCOM.COM_TYPE:
      WHEN "" THEN DO:
          ASSIGN LD_PremLC = SUBFYL.LC_Net.
      END.
      WHEN "1" THEN DO:
          ASSIGN LD_PremLC = SUBFYL.LC_Net + SUBFYL.LC_Charge.
      END.
      WHEN "2" THEN DO:
          ASSIGN LD_PremLC = SUBFYL.LC_Net + SUBFYL.LC_Charge + SUBFYL.LC_Cost.
      END.
      WHEN "3" THEN DO:
          ASSIGN LD_PremFC = SUBFYL.FC_TOTAL
                 LD_PremLC = SUBFYL.LC_TOTAL.
      END.
  END CASE.
  IF SUBFYL.SRC_OF_BUS  = "1" THEN DO:
     FIND FIRST COMFILE WHERE COMFILE.COMSERNO = SUBFYL.SUB_SERNO
                          AND COMFILE.RECTYPE = "0" NO-LOCK NO-ERROR.
     IF AVAILABLE COMFILE THEN DO:
        LD_PremLC = 0.
     END.
  END.
  ASSIGN LD_TCOMLC = LD_TCOMLC + ROUND((LD_PremLC * SUBFYL.COM_RATE) / 100, LI_LCDec). 

  IF LAST-OF(SUBFYL.Acc_Dest) THEN DO:
      ASSIGN ACCDEST.ACC_DEST = SUBFYL.ACC_DEST
             ACCDEST.BR_Code  = PRODUCT.BR_Code
             ACCDEST.LC_TOTAL = LD_TCOMLC.
  END.
END.
OUTPUT TO C:\IMS\ACCDEST.TXT.
FOR EACH ACCDEST NO-LOCK:
  EXPORT ACCDEST.
END.
OUTPUT CLOSE.
/*********PREPARE FOR CREATING A/C DOCUMENTS**********/
GEN-COM-ACC:
DO TRANSACTION
 ON ERROR  UNDO, RETURN "ERROR"
 ON ENDKEY UNDO, RETURN "ERROR"
 ON STOP   UNDO, RETURN "ERROR"
 ON QUIT   UNDO, RETURN "ERROR":
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                         AND GLDOCHDR.Station_No  = INTEGER(LC_Station) 
                       NO-LOCK NO-ERROR.
    IF AVAILABLE GLDOCHDR
       THEN LI_NewDoc = GLDOCHDR.Doc_No + 1.
       ELSE LI_NewDoc = 1.
    
    CREATE GLDOCHDR.
    ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
           GLDOCHDR.Station_No   = INTEGER(LC_Station)
           GLDOCHDR.Doc_No       = LI_NewDoc
           GLDOCHDR.Doc_Date     = LD_EndMonth
           GLDOCHDR.Doc_Source   = "CP"
           GLDOCHDR.Doc_Desc     = "Empty Document"
           GLDOCHDR.User_No      = GI_UserNo
           GLDOCHDR.Balanced     = no
           GLDOCHDR.Posted       = no
           GLDOCHDR.Reversed     = no
           GLDOCHDR.LC_Credit    = 0
           GLDOCHDR.LC_Debit     = 0
           GLDOCHDR.Link_Refer   = ""
           GLDOCHDR.Link_Type    = ""
           GLDOCHDR.AgencyNo     = INTEGER(GC_Agency)
           GLDOCHDR.Doc_Desc     = "End Of Month Commissions To Pay For." + STRING(LI_MONTH,"99") + "/" + string(LI_Year,"9999")
           LR_RECID              = RECID(GLDOCHDR).
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
    IF NOT AVAILABLE GLDOCHDR THEN DO: 
       MESSAGE "ERROR DOCHDR-MISSING" 
           VIEW-AS ALERT-BOX.
       UNDO GEN-COM-ACC.
    END.
   FOR EACH ACCDEST WHERE ACCDEST.LC_TOTAL <> 0 NO-LOCK:
      RUN lib\GetGLAcc.p ({&DIR-COMMISSION} , {&COM-TOPAY}, 
                          (ACCDEST.Br_Code + ACCDEST.Acc_Dest),
                          OUTPUT LC_ComToPay).
       IF RETURN-VALUE = "ERROR" THEN DO:
           MESSAGE "ERROR COM-TOPAY" 
               VIEW-AS ALERT-BOX.
           UNDO GEN-COM-ACC.
       END.
       RUN lib\GetGLAcc.p ({&DIR-COMMISSION} , {&PAID-DIR}, 
                           (ACCDEST.Br_Code + ACCDEST.Acc_Dest),
                           OUTPUT LC_ComPaid).
       IF RETURN-VALUE = "ERROR" THEN DO:
           MESSAGE "ERROR PAID-DIR" 
               VIEW-AS ALERT-BOX.
           UNDO GEN-COM-ACC.
       END.
       ASSIGN dComAmt    = ACCDEST.LC_TOTAL
              dComAmtCC  = ROUND( dComAmt / LD_CCurRate, LI_CCDec)
              dComAmtFC  = dComAmt
              dComAmtLC  = dComAmt
              LC_Libelle = "Commissions To Pay For." + STRING(LI_MONTH,"99") + "/" + string(LI_Year,"9999").
       /* Debit Commission to Pay*/
        CREATE GLDOCDET.
        ASSIGN LI_Work = LI_Work + 1
               GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
               GLDOCDET.Station_No  = GLDOCHDR.Station_No
               GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
               GLDOCDET.Doc_Seq     = LI_Work 
               GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
               GLDOCDET.Third_Party = NO
               GLDOCDET.PIN         = 0
               GLDOCDET.PIN_Seq     = 0
               GLDOCDET.Cur_Code    = "01"
               GLDOCDET.FC_Amount   = - dComAmtLC
               GLDOCDET.Doc_Libelle = LC_Libelle
               GLDOCDET.GL_No       = LC_ComPaid
               GLDOCDET.CC_Amount   = - dComAmtCC
               GLDOCDET.LC_Amount   = - dComAmtLC
               GLDOCDET.Org_Cur     = "01"
               GLDOCDET.OC_Amount   = ABSOLUTE(dComAmt)
               GLDOCDET.Anl_Status  = ""
               GLDOCDET.Formula_ID  = "".      
       /* Credit Commission Paid*/
        CREATE GLDOCDET.
        ASSIGN LI_Work = LI_Work + 1
               GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
               GLDOCDET.Station_No  = GLDOCHDR.Station_No
               GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
               GLDOCDET.Doc_Seq     = LI_Work 
               GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
               GLDOCDET.Third_Party = NO
               GLDOCDET.PIN         = 0
               GLDOCDET.PIN_Seq     = 0
               GLDOCDET.Cur_Code    = "01"
               GLDOCDET.FC_Amount   = dComAmtFC
               GLDOCDET.Doc_Libelle = LC_Libelle
               GLDOCDET.GL_No       = LC_ComToPay
               GLDOCDET.CC_Amount   = dComAmtCC
               GLDOCDET.LC_Amount   = dComAmtLC
               GLDOCDET.Org_Cur     = "01"
               GLDOCDET.OC_Amount   = ABSOLUTE(dComAmt)
               GLDOCDET.Anl_Status  = ""
               GLDOCDET.Formula_ID  = "".      
  END.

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
           UNDO GEN-COM-ACC.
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
        UNDO GEN-COM-ACC.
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
     RUN util\ViewFilD.w (LC_WORK).
     UNDO GEN-COM-ACC.
  END.
  RUN  UpdateSysCod.
  IF RETURN-VALUE = "ERROR" THEN UNDO GEN-COM-ACC.
  SESSION:SET-WAIT-STATE("").
  MESSAGE "Accounting For Commissions To Pay Normally Terminated." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
  RETURN.
END.
/************************************/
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

PROCEDURE UpdateSysCod:
FIND LAST CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                 AND  CODES.CODE     = LC_JrnlDate NO-ERROR. 
  IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Something Wrong!" SKIP(1)
              "Code For: " LC_JrnlDate " Was LOST!" 
              "Call DataQuest. "
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
  END.
  CODES.Frn_Short = "yes". /*COMMISSION TO PAY WERE GENERATED*/
RETURN "".
END PROCEDURE.
