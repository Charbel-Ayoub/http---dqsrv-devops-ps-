/*   File: insur\BordDead.p
  Purpose: Cancel Policy/Amendment/Certificate as Bord Dead 
*/

DEF PARAMETER BUFFER    POLCOM      FOR POLCOM.
DEF PARAMETER BUFFER    PRODUCT     FOR PRODUCT.
DEF PARAMETER BUFFER    PRODSTR     FOR PRODSTR.
DEF PARAMETER BUFFER    SUBFYL      FOR SUBFYL.
DEF PARAMETER BUFFER    UNPAID      FOR UNPAID.
DEF INPUT  PARAMETER    PD_KclDate   AS DATE   NO-UNDO.
DEF OUTPUT PARAMETER    PL_Cancelled AS LOG    NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_EndorsNo     AS INT      NO-UNDO.
DEF VAR LI_SubSerNo     AS INT      NO-UNDO.
DEF VAR LI_StpFrq       AS INT      NO-UNDO.
DEF VAR LI_TaxFrq       AS INT      NO-UNDO.
DEF VAR LC_SubType      AS CHAR     NO-UNDO.
DEF VAR LR_DocRecID     AS RECID    NO-UNDO.
DEF VAR LC_Program      AS CHAR     NO-UNDO.
DEF VAR LL_RefundStp    AS LOG      NO-UNDO.
DEF VAR LL_RefundTax    AS LOG      NO-UNDO.
DEF VAR LI_RefundStp    AS INT      NO-UNDO.
DEF VAR LI_RefundTax    AS INT      NO-UNDO.
DEF VAR LD_StpTaxLC     AS DEC      NO-UNDO. /* Stamps+Taxes to collect from Agent */
DEF VAR LD_StpTaxFC     AS DEC      NO-UNDO.
DEF VAR LD_DiscountLC   AS DEC      NO-UNDO.
DEF VAR LD_WHStampsFC   AS DEC   NO-UNDO.
DEF VAR LD_WHStampsLC   AS DEC   NO-UNDO.
DEF VAR LD_WHTaxFC      AS DEC   NO-UNDO.
DEF VAR LD_WHTaxLC      AS DEC   NO-UNDO.
DEF VAR LL_WHOnAgent    AS LOG   NO-UNDO.

DEF VAR LD_WHAmtFC      AS DEC     NO-UNDO.
DEF VAR LD_WHAmtLC      AS DEC     NO-UNDO.
DEF VAR LR_Recid        AS RECID   NO-UNDO.
DEF VAR LC_Refund       AS CHAR    NO-UNDO.
DEF VAR LC_NewDoc       AS CHAR    NO-UNDO.
DEF VAR LR_RevRecid     AS RECID   NO-UNDO.
DEF VAR ld_CyRate       AS DEC     NO-UNDO.

DEF BUFFER S-SUBFYL     FOR SUBFYL.
DEF BUFFER B-SUBFYL     FOR SUBFYL.
DEF BUFFER B-UNPAID     FOR UNPAID.
DEF BUFFER B-CESSION    FOR CESSION.
DEF BUFFER B-FACESS     FOR FACESS.
DEF BUFFER B-COMFILE    FOR COMFILE.
DEF BUFFER B-GRPMBSI    FOR GRPMBSI.

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
  ASSIGN LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
         LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
         LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
         LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
         PL_Cancelled = no.

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON ENDKEY UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON STOP   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON QUIT   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   WITH FRAME MAIN-FRAME:

   ASSIGN POLCOM.Status_Code = "C"         /* Cancelled  */
          POLCOM.Status_Date = PD_KclDate.
   ASSIGN LC_SubType = (IF SUBFYL.Sub_Type = "7" THEN "8" ELSE "6")
          LC_Program = GetProgram("lib\YRefund.p", GL_Develop).

   RUN VALUE(LC_Program) (SUBFYL.Issued, TODAY, LI_StpFrq, OUTPUT LL_RefundStp).
   RUN VALUE(LC_Program) (SUBFYL.Issued, TODAY, LI_TaxFrq, OUTPUT LL_RefundTax).
   ASSIGN LI_RefundStp = (IF LL_RefundStp THEN 1 ELSE 0)
          LI_RefundTax = (IF LL_RefundTax THEN 1 ELSE 0).

   ASSIGN LD_WHStampsFC = (SUBFYL.FC_Fixed + SUBFYL.FC_Stamps) * (1 - LI_RefundStp)
          LD_WHStampsLC = (SUBFYL.LC_Fixed + SUBFYL.LC_Stamps) * (1 - LI_RefundStp)
          LD_WHTaxFC    = SUBFYL.FC_Tax * (1 - LI_RefundTax)
          LD_WHTaxLC    = SUBFYL.LC_Tax * (1 - LI_RefundTax)
          LD_WHAmtFC    = LD_WHStampsFC + LD_WHTaxFC
          LD_WHAmtLC    = LD_WHStampsLC + LD_WHTaxLC
          LL_WHOnAgent  = no.
   /* Viviane 09/12/2005 Request # 2489 */
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = SUBFYL.Pol_SerNo
                  AND POLSPCL.RecType     = "RF"  /*Refund Tax/Stamps On Agent/Company accounts*/
                  AND POLSPCL.RecNo       = 1   
                  AND POLSPCL.UserDefined = YES NO-LOCK NO-ERROR.
   IF AVAIL POLSPCL THEN DO:
       IF ENTRY(1, POLSPCL.Details) = "1" THEN DO: /* Create/Reverse Discount On Agent's account */
           FIND LAST COMFILE WHERE COMFILE.ComSerNo = SUBFYL.Sub_SerNo
                               AND COMFILE.RecType  = "4" NO-LOCK NO-ERROR.
           IF AVAIL COMFILE THEN DO:
               IF COMFILE.ComStatus <> "C" THEN DO:
                   CREATE B-COMFILE.
                   BUFFER-COPY COMFILE TO B-COMFILE
                       ASSIGN B-COMFILE.LC_ComAmt   = COMFILE.LC_ComAmt   * -1
                              B-COMFILE.FC_ComAmt   = COMFILE.FC_ComAmt   * -1
                              B-COMFILE.LC_Discount = COMFILE.LC_Discount * -1
                              B-COMFILE.FC_Discount = COMFILE.FC_Discount * -1
                              B-COMFILE.ComSeq      = NEXT-VALUE(COMFILE-SEQ)
                              B-COMFILE.ComValue    = INT(STRING(YEAR(TODAY), "9999") + STRING(MONTH(TODAY), "99"))
                              B-COMFILE.ComStatus   = "U".
               END.
           END.
           ELSE DO:
              UNDO ISSUE-BLOCK, RETURN "ERROR-COMFILE".
           END.
       END.
       FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = TRIM(ENTRY(2, POLSPCL.Details))
                       AND GLDOCHDR.Station_No  = INT(TRIM(ENTRY(3, POLSPCL.Details)))
                       AND GLDOCHDR.Doc_No      = INT(TRIM(ENTRY(4, POLSPCL.Details))) NO-LOCK NO-ERROR.
       IF NOT AVAIL GLDOCHDR THEN DO:
           UNDO ISSUE-BLOCK, RETURN "GLDOCHDR Not Found".
       END.
       IF NOT GLDOCHDR.Reversed THEN DO:
           RUN acc\gl\Doc-Revr.p (RECID(GLDOCHDR), OUTPUT LC_NewDoc, OUTPUT LR_RevRecid).
           IF RETURN-VALUE = "ERROR" THEN DO:
              UNDO ISSUE-BLOCK, RETURN "DOC-REVERSE-ERROR".
           END. 
       END.
   END.
   /* Viviane 09/12/2005 Request # 2489 (End) */
   /***
   IF LD_WHAmtFC <> 0 THEN DO:
      ASSIGN LL_WHOnAgent = (SUBFYL.FC_Net <> 0 AND SUBFYL.Com_Rate > 0).
      IF LL_WHOnAgent THEN DO:
         LL_Work = ?.
         MESSAGE "This Born Dead Cancellation will Generate the followings:" SKIP(1)
                 "- Withheld Stamps:" TRIM(STRING(LD_WHStampsFC,"->>>,>>>,>>9.99<")) SKIP
                 "- Withheld  Taxes:" TRIM(STRING(LD_WHTaxFC,"->>>,>>>,>>9.99<")) SKIP
                 "That will be Paid by the Agent:" SUBFYL.Agt_Code SKIP(1)
                 "- Press YES to PROCEED," SKIP
                 "- Press NO  if " CAPS(GC_CoDir) "will Support the above Charges, or" SKIP
                 "- Press CANCEL to Cancel the Whole Operation." SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF LL_Work = ?  THEN UNDO ISSUE-BLOCK, RETURN "CANCELLED".
         IF LL_Work = no THEN LL_WHOnAgent = no.
      END.
      ELSE DO:
         LL_Work = ?.
         MESSAGE "This Born Dead Cancellation will Generate the followings:" SKIP(1)
                 "- Withheld Stamps:" TRIM(STRING(LD_WHStampsFC,"->>>,>>>,>>9.99<")) SKIP
                 "- Withheld  Taxes:" TRIM(STRING(LD_WHTaxFC,"->>>,>>>,>>9.99<")) SKIP
                 "That will be Paid by:" CAPS(GC_CoDir) SKIP(1)
                 "          Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF NOT LL_Work  THEN UNDO ISSUE-BLOCK, RETURN "CANCELLED".
      END.
   END.
   ***/
   IF LD_WHAmtFC <> 0 THEN DO:
      RUN lib\GetAName.p (SUBFYL.Agt_Code, no, OUTPUT LC_Work).
      ASSIGN LC_Program = GetProgram("insur\RfStpTax.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, LC_Work, 
                             ABSOLUTE(SUBFYL.FC_Net), LD_WHStampsFC, LD_WHTaxFC, SUBFYL.Com_Rate,
                             OUTPUT LC_Refund).
   
      IF LC_Refund = "4" THEN DO:
         UNDO ISSUE-BLOCK, RETURN "DO-NOT-CANCEL".
      END.
      IF LC_Refund = "3" THEN DO:
         ASSIGN LD_WHAmtFC = 0
                LD_WHAmtLC = 0.
      END.
      ASSIGN LL_WHOnAgent = (LC_Refund = "1").
   END.
   

   FIND CURRENT UNPAID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN UNDO ISSUE-BLOCK, RETURN "ERROR".

   FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BRANCH THEN UNDO ISSUE-BLOCK, RETURN "NO-BRANCH".

   /******* UPDATE INSUREDS (if applicable) **********************/
   IF POLCOM.InsPIN > 0 THEN DO:
      /* Is it a Medical Individual Plan?
         - If so, then Create Insureds from MSMADEP,
         - Else Create 1 Record from POLCOM.InsPIN */
      IF CAN-FIND (FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo) THEN DO:
         FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                            AND MSMADEP.Policy_No = POLCOM.Pol_SerNo:
             ASSIGN MSMADEP.Cancelled = yes 
                    MSMADEP.Last_Modified = TODAY
                    MSMADEP.StatusDate = PD_KclDate.
             FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                            AND INSURED.Policy_No = POLCOM.Policy_No
                            AND INSURED.PIN       = MSMADEP.PIN NO-ERROR.
             IF AVAILABLE INSURED THEN
                INSURED.InsStatus = "2".             /* Not Covered */
         END.
      END.
      ELSE DO:
         FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                        AND INSURED.Policy_No = POLCOM.Policy_No
                        AND INSURED.PIN       = POLCOM.InsPIN NO-ERROR.
         IF AVAILABLE INSURED THEN
            INSURED.InsStatus = "2".                 /* Not Covered */
      END.
   END.
   /*** OLD CODE 
   REPEAT:
      FIND LAST B-SUBFYL USE-INDEX SUBSER EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-SUBFYL THEN DO:
         IF LOCKED B-SUBFYL THEN DO:
            LL_Work = yes.
            MESSAGE "Another User is Currently Issuing a Subscription," SKIP
                    "and is Locking Resources Required to Issue Policy." SKIP(1)
                    "             Would you like to Retry?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Resources Locked by another User..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN 
               UNDO ISSUE-BLOCK, RETURN "SUBFYL-LOCKED".
            NEXT.
         END.
         LI_SubSerNo = 1.
         LEAVE.
      END.
      ELSE DO:
         LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
         LEAVE.
      END.
   END.
   *** END OF OLD CODE ***/
   FIND CURRENT SUBFYL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN UNDO ISSUE-BLOCK, RETURN "SUBFYL-IS-LOCKED".
          
   FOR EACH GRPMBSI WHERE GRPMBSI.Grp_SerNo  = POLCOM.Pol_SerNo NO-LOCK:
       CREATE B-GRPMBSI.
       BUFFER-COPY GRPMBSI TO B-GRPMBSI
           ASSIGN B-GRPMBSI.RecSeq = GRPMBSI.RecSeq + 1
           B-GRPMBSI.BNFPrem       = - GRPMBSI.BNFPrem  
           B-GRPMBSI.BNFCharges    = - GRPMBSI.BNFCharges  
           B-GRPMBSI.BNFCost       = - GRPMBSI.BNFCost     
           B-GRPMBSI.BNFTax        = - GRPMBSI.BNFTax      
           B-GRPMBSI.BNFStamps     = - GRPMBSI.BNFStamps    
           B-GRPMBSI.BNFGrossPrem  = - GRPMBSI.BNFGrossPrem
           B-GRPMBSI.Issued        = TODAY.
       
   END.


   CREATE B-SUBFYL.
   BUFFER-COPY   SUBFYL
            TO B-SUBFYL
        ASSIGN B-SUBFYL.Sub_Type  = LC_SubType
               B-SUBFYL.Sub_SerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).
   GET-SUBSERNO:
   REPEAT:
      FIND LAST S-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      ASSIGN LI_SubSerNo = S-SUBFYL.Sub_SerNo + 1.
      ASSIGN B-SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND
         LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.
   ASSIGN B-SUBFYL.Issued      = TODAY
          B-SUBFYL.Is_Issued   = yes
          B-SUBFYL.Sub_Status  = (IF SUBFYL.Pay_Mode   = "A" OR
                                     UNPAID.Prm_Status = "P" THEN "P" ELSE "D")
            SUBFYL.Sub_Status  = (IF UNPAID.Prm_Status = "P" THEN "Q" ELSE "D")
          B-SUBFYL.FC_StpCost  = - SUBFYL.FC_StpCost * LI_RefundStp
          B-SUBFYL.FC_TaxCost  = - SUBFYL.FC_TaxCost * LI_RefundTax
          B-SUBFYL.LC_StpCost  = - SUBFYL.LC_StpCost * LI_RefundStp
          B-SUBFYL.LC_TaxCost  = - SUBFYL.LC_TaxCost * LI_RefundTax
          B-SUBFYL.FC_Net      = - SUBFYL.FC_Net
          B-SUBFYL.FC_Charges  = - SUBFYL.FC_Charges
          B-SUBFYL.FC_Cost     = - SUBFYL.FC_Cost
          B-SUBFYL.FC_Fixed    = - SUBFYL.FC_Fixed  * LI_RefundStp
          B-SUBFYL.FC_Stamps   = - SUBFYL.FC_Stamps * LI_RefundStp
          B-SUBFYL.FC_Tax      = - SUBFYL.FC_Tax    * LI_RefundTax
          B-SUBFYL.FC_Total    = B-SUBFYL.FC_Net    + B-SUBFYL.FC_Charges +
                                 B-SUBFYL.FC_Cost   + B-SUBFYL.FC_Fixed   +
                                 B-SUBFYL.FC_Stamps + B-SUBFYL.FC_Tax
          B-SUBFYL.LC_Net      = - SUBFYL.LC_Net
          B-SUBFYL.LC_Charges  = - SUBFYL.LC_Charges
          B-SUBFYL.LC_Cost     = - SUBFYL.LC_Cost
          B-SUBFYL.LC_Fixed    = - SUBFYL.LC_Fixed  * LI_RefundStp
          B-SUBFYL.LC_Stamps   = - SUBFYL.LC_Stamps * LI_RefundStp
          B-SUBFYL.LC_Tax      = - SUBFYL.LC_Tax    * LI_RefundTax
          B-SUBFYL.LC_Total    = B-SUBFYL.LC_Net    + B-SUBFYL.LC_Charges +
                                 B-SUBFYL.LC_Cost   + B-SUBFYL.LC_Fixed   +
                                 B-SUBFYL.LC_Stamps + B-SUBFYL.LC_Tax
          B-SUBFYL.Discount    = - SUBFYL.Discount
          B-SUBFYL.AddDiscount = - SUBFYL.AddDiscount
          B-SUBFYL.PrmRefDate  = SUBFYL.Issued
          LD_StpTaxLC = 0
          LD_StpTaxFC = 0.

   RUN SetIssueTime.

   IF UNPAID.Prm_Status = "U" AND
      (UNPAID.TotalFC = B-SUBFYL.FC_Total OR LC_Refund <> "3") THEN DO:
      ASSIGN UNPAID.Prm_Status = "C"
             UNPAID.PaidDate   = TODAY
             LD_StpTaxLC = B-SUBFYL.LC_Fixed  +
                           B-SUBFYL.LC_Stamps + B-SUBFYL.LC_Tax
             LD_StpTaxFC = B-SUBFYL.FC_Fixed  +
                           B-SUBFYL.FC_Stamps + B-SUBFYL.FC_Tax.
   END.
   ELSE DO:
      CREATE B-UNPAID.
      ASSIGN B-UNPAID.ReferCode     = (IF LC_SubType = "6" THEN "REF#" ELSE "POL#")
             B-UNPAID.SerialNo      = LI_SubSerNo
             B-UNPAID.Product       = POLCOM.Product
             B-UNPAID.Policy_No     = POLCOM.Policy_No
             B-UNPAID.ReferNo       = POLCOM.Pol_SerNo
             B-UNPAID.PIN           = UNPAID.PIN
             B-UNPAID.PINSeq        = UNPAID.PINSeq
             B-UNPAID.Agt_Code      = UNPAID.Agt_Code
             B-UNPAID.DueDate       = UNPAID.DueDate
             B-UNPAID.Discount      = B-SUBFYL.Discount + B-SUBFYL.AddDiscount
             LD_DiscountLC          = ROUND((B-UNPAID.Discount * (SUBFYL.LC_Net / SUBFYL.FC_Net)), (IF GC_CoDir = "Nisr" THEN 3 ELSE 0))
             B-UNPAID.CollectorCode = ("%" + UNPAID.Agt_Code) /* UNPAID.CollectorCode */
             B-UNPAID.Col_Code      = UNPAID.Col_Code
             B-UNPAID.Cur_Code      = SUBFYL.Cur_Code
             B-UNPAID.TotalFC       = B-SUBFYL.FC_Total
             B-UNPAID.TotalLC       = B-SUBFYL.LC_Total
             B-UNPAID.Prm_Status    = "U"
             B-UNPAID.DiffXchng     = 0.
      IF SUBFYL.FC_Net <> 0 THEN
            LD_DiscountLC          = ROUND((B-UNPAID.Discount * (SUBFYL.LC_Net / SUBFYL.FC_Net)), (IF GC_CoDir = "Nisr" THEN 3 ELSE 0)).
      ELSE DO :
            RUN Lib\GetCyRat.p(Subfyl.issued,B-Unpaid.Cur_code,OUTPUT ld_CyRate).
            ASSIGN LD_DiscountLC          = ROUND((B-UNPAID.Discount * ld_CyRate), (IF GC_CoDir = "Nisr" THEN 3 ELSE 0)).
      END.
      IF B-SUBFYL.Pay_Mode = "A" THEN
         ASSIGN B-UNPAID.Prm_Status  = "P"
                B-UNPAID.PaidDate    = TODAY
                B-UNPAID.PaidFC      = B-UNPAID.TotalFC - B-UNPAID.Discount
                B-UNPAID.PaidLC      = B-UNPAID.TotalLC - LD_DiscountLC
                B-UNPAID.UnclearedFC = 0 
                B-UNPAID.UnclearedLC = 0.
      FIND UNPAID WHERE RECID(UNPAID) = RECID(B-UNPAID) NO-LOCK NO-ERROR.
      IF NOT AVAILABLE UNPAID THEN UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK.
   END.

   FIND SUBFYL WHERE RECID(SUBFYL) = RECID(B-SUBFYL) NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SUBFYL THEN
        UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK.

   /****** IF PAID CREATE COMFYL Record ***********************/
   IF UNPAID.Prm_Status = "P" AND 
      SUBFYL.Is_Issued        AND
      SUBFYL.Com_Rate <> 0    AND
      SUBFYL.FC_Net   <> 0    THEN DO:
      RUN insur\CrSubCom.p (BUFFER POLCOM, BUFFER SUBFYL,BUFFER PRODUCT,BUFFER PRODSTR).
      IF RETURN-VALUE <> "" THEN DO:
         LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.
   END.

   /************ REINA *************************************/
   IF UNPAID.Prm_Status = "C" AND product.alproduct AND PRODUCT.ULProduct THEN DO:
      RUN INSUR\FUNDS\BORNDEADORDR.P(BUFFER UNPAID).
      IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
   END.
  /*********************************************************/

   /* RUN insur\RICancel.p (BUFFER POLCOM, BUFFER PRODUCT, SUBFYL.FC_Net, SUBFYL.Endors_No). */
   RUN insur\RIBornDead.p (BUFFER POLCOM, BUFFER PRODUCT, SUBFYL.FC_Net, SUBFYL.Endors_No).   
   IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.

   /****** Create Accounting Document *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      RUN insur\GSubAcc.p (BUFFER POLCOM, 
                           BUFFER SUBFYL,
                           BUFFER PRODUCT,
                           0,
                           0,
                           OUTPUT LR_DocRecID).
      IF RETURN-VALUE <> "" THEN DO:
         ASSIGN LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.

      IF LD_WHAmtFC <> 0 THEN DO:   /* Generate Stamps & Taxes Document */
         LC_Program = GetProgram("insur\GStpTax.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER SUBFYL, 
                                BUFFER PRODUCT,
                                BUFFER SYSENV,
                                LD_WHAmtFC, 
                                LD_WHAmtLC,
                                LL_WHOnAgent,
                                "B",            /* Born Dead */
                                OUTPUT LR_RecID).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LC_WORK = RETURN-VALUE.
            UNDO ISSUE-BLOCK, RETURN LC_WORK.
         END.
      END.

      IF LL_WHOnAgent THEN DO:
         RUN insur\CrStpTax.p (BUFFER SUBFYL, 
                               (LD_WHStampsFC + LD_WHTaxFC),
                               (LD_WHStampsLC + LD_WHTaxLC)).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LC_WORK = RETURN-VALUE.
            UNDO ISSUE-BLOCK, RETURN LC_WORK.
         END.
      END.
   END.
   
   IF GL_Develop THEN DO:
      ASSIGN LL_Work = no.
      MESSAGE "DEVELOPEMENT OPTION" SKIP(1)
              "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_DocRECID, OUTPUT LC_WORK).
         RUN DumpRIRecords.
         RUN util\ViewFilD.w (LC_WORK).
         UNDO ISSUE-BLOCK, RETURN "ERROR".
      END.
   END.
   
   /****** Create DOCPRINT Record *************************/        
   /***********
   IF SUBFYL.Is_Issued THEN DO:
      RUN insur\CrPrnDoc.p (BUFFER POLCOM,
                            "11",         /* Policy Cancellation */
                            SUBFYL.Sub_SerNo,
                            "").
   END.
   **************/
   PL_Cancelled = yes.
END.
RETURN "".

/* eof insur\BordDead.p */

PROCEDURE SetIssueTime:
    FIND CODES WHERE CODES.Tbl_Name = "_TPAProducts"
                 AND CODES.CODE     = POLCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAIL CODES THEN RETURN "".

    CREATE POLSPCL.
    ASSIGN
        POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
        POLSPCL.RecType     = "EDI"
        POLSPCL.RecNo       = 1
        POLSPCL.UserDefined = FALSE
        POLSPCL.Details     = STRING(TODAY,"99/99/9999") + "|" + STRING(TIME).

    RETURN "".

END.

PROCEDURE DumpRIRecords:

OUTPUT TO VALUE(LC_Work) PAGED PAGE-SIZE 60 APPEND.
DISPLAY "" SKIP "REINSURANCE CESSIONS:" SKIP(1)
   WITH FRAME RIC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                     AND B-CESSION.Policy_No = POLCOM.Policy_No
                     AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND B-CESSION.Rec_Sign  <= "3" NO-LOCK:
    DISPLAY B-CESSION.Product + "/" + trim(String(B-CESSION.Policy_No,">>>>>>>9"))
                                 COLUMN-LABEL "Policy No" FORMAT "X(13)"
            B-CESSION.Pol_SerNo  COLUMN-LABEL "Policy s/n"
            B-CESSION.CSerNo     COLUMN-LABEL "Cession#"
            B-CESSION.Class_Code + "-" + STRING(B-CESSION.Path_Seq,"999")
                                 COLUMN-LABEL "R/I Path" FORMAT "X(8)"
            B-CESSION.Created_on COLUMN-LABEL "Created on"
            B-CESSION.Rec_Type   COLUMN-LABEL "T"
            B-CESSION.Rec_Sign   COLUMN-LABEL "+"
            B-CESSION.CessStatus COLUMN-LABEL "S"
            B-CESSION.NetPremium COLUMN-LABEL "Net Premium"
            B-CESSION.Cur_Code   COLUMN-LABEL "CY"
            B-CESSION.Sum_at_Risk
            B-CESSION.Sum_Insured
            B-CESSION.FacPct     COLUMN-LABEL "Fac%"
            B-CESSION.FacSAR
            B-CESSION.QsPct      COLUMN-LABEL "Q/S%"
            B-CESSION.QsSAR 
            B-CESSION.Risk_ID    COLUMN-LABEL "Risk"
            B-CESSION.Risk_No    COLUMN-LABEL "Risk#"
            B-CESSION.C_Inception 
            B-CESSION.C_Expiry 
       WITH FRAME RIC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.
DISPLAY "" SKIP "FACULTATIVE CESSIONS:" AT 15 SKIP(1)
   WITH FRAME FAC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                    AND B-FACESS.CSign     <= 3 NO-LOCK:
    DISPLAY B-FACESS.Pol_SerNo AT 15 COLUMN-LABEL "Policy s/n"
            B-FACESS.CSerNo          COLUMN-LABEL "Cession#"
            B-FACESS.CSign           COLUMN-LABEL "+"
            B-FACESS.PIN             COLUMN-LABEL "Carrier"
            B-FACESS.FCStatus        COLUMN-LABEL "S"
            B-FACESS.StatusDate      COLUMN-LABEL "Created on"
            B-FACESS.CededPct        COLUMN-LABEL "Ceded%"
            B-FACESS.CededPrem       COLUMN-LABEL "Ceded Net"
            B-FACESS.ComRate         COLUMN-LABEL "Com%"
       WITH FRAME FAC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.

PAGE.
DISPLAY POLCOM 
   WITH FRAME POL-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "SUBSCRIPTION RECORD:" SKIP(1)
   WITH FRAME SUB-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY SUBFYL 
   WITH FRAME SUB-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "UNPAID RECORD:" SKIP(1)
   WITH FRAME UNP-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY UNPAID
   WITH FRAME UNP-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

IF LL_WHOnAGent THEN DO:
   FIND COMFILE WHERE COMFILE.Agt_Code = SUBFYL.Agt_Code
                  AND COMFILE.ComValue = (YEAR(TODAY) * 100) + MONTH(TODAY)
                  AND COMFILE.Cur_Code = SUBFYL.Cur_Code
                  AND COMFILE.RecType  = "4"
                  AND COMFILE.ComSerNo = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
   PAGE.
   DISPLAY "COMFILE RECORD:" SKIP(1)
      WITH FRAME COM-01 DOWN NO-BOX STREAM-IO WIDTH 240.
   IF AVAILABLE COMFILE THEN
      DISPLAY COMFILE
         WITH FRAME COM-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
   ELSE
      DISPLAY "RECORD NOT FOUND!"
         WITH FRAME COM-03 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
END.
OUTPUT CLOSE.
END PROCEDURE.

