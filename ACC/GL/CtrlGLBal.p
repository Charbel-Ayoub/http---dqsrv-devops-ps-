/*   File: acc\gl\CtrGLBal.p
  Purpose: Control & Correct LEDGER Balances for a Month
    Usage: ONLY BY DEVELOPER
*/
DEF INPUT PARAMETER PC_GLNO      AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_Month     AS INT  NO-UNDO.
DEF INPUT PARAMETER PI_Year      AS INT  NO-UNDO.

DEF VAR LD_From      AS DATE NO-UNDO.
DEF VAR LD_To        AS DATE NO-UNDO.
DEF VAR LI_Work      AS INT  NO-UNDO.
DEF VAR LD_DebitLC   AS DEC  NO-UNDO.
DEF VAR LD_CreditLC  AS DEC  NO-UNDO.
DEF VAR LD_DebitFC   AS DEC  NO-UNDO.
DEF VAR LD_CreditFC  AS DEC  NO-UNDO.
DEF VAR LD_DebitCC   AS DEC  NO-UNDO.
DEF VAR LD_CreditCC  AS DEC  NO-UNDO.
DEF VAR LL_Work      AS LOG  NO-UNDO.
DEF VAR LL_Error     AS LOG  NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.

ASSIGN LD_From = DATE(PI_Month,1,PI_Year).
RUN lib\LastDay.p (LD_From, OUTPUT LI_Work).
ASSIGN LD_To = DATE(PI_Month,LI_Work,PI_Year)
       LD_DebitLC  = 0   LD_CreditLC = 0
       LD_DebitFC  = 0   LD_CreditFC = 0
       LD_DebitCC  = 0   LD_CreditCC = 0.

FIND LEDGER WHERE LEDGER.GL_No = PC_GLNO
              AND LEDGER.Fiscal_Year = STRING(PI_Year,"9999") NO-LOCK NO-ERROR.
  IF NOT AVAILABLE LEDGER THEN RETURN "ERROR".

FOR EACH GLDOCDET WHERE GLDOCDET.GL_No = PC_GLNO
                    AND GLDOCDET.Doc_Date >= LD_From
                    AND GLDOCDET.Doc_Date <= LD_To NO-LOCK,
    EACH GLDOCHDR OF GLDOCDET 
                  WHERE GLDOCHDR.Posted = yes NO-LOCK:
    IF GLDOCDET.LC_Amount < 0 THEN
       ASSIGN LD_DebitLC  = LD_DebitLC  - GLDOCDET.LC_Amount.
    ELSE 
       ASSIGN LD_CreditLC = LD_CreditLC + GLDOCDET.LC_Amount.
    IF GLDOCDET.FC_Amount < 0 THEN 
       ASSIGN LD_DebitFC  = LD_DebitFC  - GLDOCDET.FC_Amount.
    ELSE 
       ASSIGN LD_CreditFC = LD_CreditFC + GLDOCDET.FC_Amount.
    IF GLDOCDET.CC_Amount < 0 THEN 
       ASSIGN LD_DebitCC  = LD_DebitCC  - GLDOCDET.CC_Amount.
    ELSE 
       ASSIGN LD_CreditCC = LD_CreditCC + GLDOCDET.CC_Amount.
END.
IF LEDGER.LC_Debit [PI_Month] <> LD_DebitLC  OR
   LEDGER.LC_Credit[PI_Month] <> LD_CreditLC OR
   LEDGER.FC_Debit [PI_Month] <> LD_DebitFC  OR
   LEDGER.FC_Credit[PI_Month] <> LD_CreditFC OR
   LEDGER.CC_Debit [PI_Month] <> LD_DebitCC  OR
   LEDGER.CC_Credit[PI_Month] <> LD_CreditCC THEN DO:
   LL_Work = no.
   MESSAGE "ATTENTION!   ERRORS EXISTS" SKIP(1)
           "DB-LC:" LEDGER.LC_Debit [PI_Month]  "Computed:" LD_DebitLC  SKIP
           "CR-LC:" LEDGER.LC_Credit[PI_Month]  "Computed:" LD_CreditLC SKIP(1)
           "DB-FC:" LEDGER.FC_Debit [PI_Month]  "Computed:" LD_DebitFC  SKIP
           "CB-FC:" LEDGER.FC_Credit[PI_Month]  "Computed:" LD_CreditFC SKIP(1)
           "DB-CC:" LEDGER.CC_Debit [PI_Month]  "Computed:" LD_DebitCC  SKIP
           "CR-CC:" LEDGER.CC_Credit[PI_Month]  "Computed:" LD_CreditCC SKIP(1)
           "Would you like to Correct Balances?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Developer Option - Please Confirm"
    UPDATE LL_Work.
    IF NOT LL_Work THEN DO:
       MESSAGE "Balances are WRONG and were NOT Corrected!" SKIP(1)
          VIEW-AS ALERT-BOX WARNING.
       RETURN "ERROR".
    END.
END.   
ELSE DO:
   MESSAGE "G/L Balances are OK." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "".
END.   

FIND LEDGER WHERE LEDGER.GL_No = PC_GLNO
              AND LEDGER.Fiscal_Year = STRING(PI_Year,"9999") EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE LEDGER THEN RETURN "ERROR".
IF LEDGER.LC_Debit [PI_Month] <> LD_DebitLC THEN
   ASSIGN LEDGER.LC_Debit [PI_Month]  = LD_DebitLC
          LL_Error = yes.
IF LEDGER.LC_Credit[PI_Month] <> LD_CreditLC THEN
   ASSIGN LEDGER.LC_Credit[PI_Month]  = LD_CreditLC
          LL_Error = yes.

IF LEDGER.FC_Debit [PI_Month] <> LD_DebitFC THEN
   ASSIGN LEDGER.FC_Debit [PI_Month]  = LD_DebitFC
          LL_Error = yes.
IF LEDGER.FC_Credit[PI_Month] <> LD_CreditFC THEN
   ASSIGN LEDGER.FC_Credit[PI_Month]  = LD_CreditFC
          LL_Error = yes.

IF LEDGER.CC_Debit [PI_Month] <> LD_DebitCC THEN
   ASSIGN LEDGER.CC_Debit [PI_Month]  = LD_DebitCC
          LL_Error = yes.
IF LEDGER.CC_Credit[PI_Month] <> LD_CreditCC THEN
   ASSIGN LEDGER.CC_Credit[PI_Month]  = LD_CreditCC
          LL_Error = yes.
IF LL_Error THEN DO:
   ASSIGN LEDGER.LC_Debit [14] = 0
          LEDGER.LC_Credit[14] = 0
          LEDGER.FC_Debit [14] = 0
          LEDGER.FC_Credit[14] = 0
          LEDGER.CC_Debit [14] = 0
          LEDGER.CC_Credit[14] = 0.
   DO i = 1 TO 13:
      ASSIGN LEDGER.LC_Debit [14] = LEDGER.LC_Debit [14] + LEDGER.LC_Debit [i]
             LEDGER.LC_Credit[14] = LEDGER.LC_Credit[14] + LEDGER.LC_Credit[i] 
             LEDGER.FC_Debit [14] = LEDGER.FC_Debit [14] + LEDGER.FC_Debit [i]
             LEDGER.FC_Credit[14] = LEDGER.FC_Credit[14] + LEDGER.FC_Credit[i]
             LEDGER.CC_Debit [14] = LEDGER.CC_Debit [14] + LEDGER.CC_Debit [i]
             LEDGER.CC_Credit[14] = LEDGER.CC_Credit[14] + LEDGER.CC_Credit[i].
   END.
END.
FIND LEDGER WHERE LEDGER.GL_No = PC_GLNO
              AND LEDGER.Fiscal_Year = STRING(PI_Year,"9999") NO-LOCK NO-ERROR.
MESSAGE "Balances were CORRECTED." SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
