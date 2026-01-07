/*   File: acc\gl\CtrAcBal.p
  Purpose: Control & Correct TPACCTF Balances for a Month
    Usage: ONLY BY DEVELOPER
*/

DEF INPUT PARAMETER PI_PIN       AS INT  NO-UNDO.
DEF INPUT PARAMETER PI_Seq       AS INT  NO-UNDO.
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

FIND TPACCTF WHERE TPACCTF.PIN = PI_PIN
               AND TPACCTF.PIN_Seq = PI_Seq
               AND TPACCTF.Fiscal_Year = STRING(PI_Year,"9999") NO-LOCK NO-ERROR.
  IF NOT AVAILABLE TPACCTF THEN RETURN "ERROR".

FOR EACH GLDOCDET WHERE GLDOCDET.PIN = PI_PIN
                    AND GLDOCDET.PIN_Seq = PI_Seq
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
IF TPACCTF.LC_Debit [PI_Month] <> LD_DebitLC  OR
   TPACCTF.LC_Credit[PI_Month] <> LD_CreditLC OR
   TPACCTF.FC_Debit [PI_Month] <> LD_DebitFC  OR
   TPACCTF.FC_Credit[PI_Month] <> LD_CreditFC OR
   TPACCTF.CC_Debit [PI_Month] <> LD_DebitCC  OR
   TPACCTF.CC_Credit[PI_Month] <> LD_CreditCC THEN DO:
   LL_Work = no.
   MESSAGE "ATTENTION!   ERRORS EXISTS" SKIP(1)
           "DB-LC:" TPACCTF.LC_Debit [PI_Month]  "Computed:" LD_DebitLC  SKIP
           "CR-LC:" TPACCTF.LC_Credit[PI_Month]  "Computed:" LD_CreditLC SKIP(1)
           "DB-FC:" TPACCTF.FC_Debit [PI_Month]  "Computed:" LD_DebitFC  SKIP
           "CB-FC:" TPACCTF.FC_Credit[PI_Month]  "Computed:" LD_CreditFC SKIP(1)
           "DB-CC:" TPACCTF.CC_Debit [PI_Month]  "Computed:" LD_DebitCC  SKIP
           "CR-CC:" TPACCTF.CC_Credit[PI_Month]  "Computed:" LD_CreditCC SKIP(1)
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
   MESSAGE "3rd-Party A/c Balances are OK." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "".
END.   

FIND TPACCTF WHERE TPACCTF.PIN = PI_PIN
               AND TPACCTF.PIN_Seq = PI_Seq
               AND TPACCTF.Fiscal_Year = STRING(PI_Year,"9999") EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE TPACCTF THEN RETURN "ERROR".
IF TPACCTF.LC_Debit [PI_Month] <> LD_DebitLC THEN
   ASSIGN TPACCTF.LC_Debit [PI_Month]  = LD_DebitLC
          LL_Error = yes.
IF TPACCTF.LC_Credit[PI_Month] <> LD_CreditLC THEN
   ASSIGN TPACCTF.LC_Credit[PI_Month]  = LD_CreditLC
          LL_Error = yes.

IF TPACCTF.FC_Debit [PI_Month] <> LD_DebitFC THEN
   ASSIGN TPACCTF.FC_Debit [PI_Month]  = LD_DebitFC
          LL_Error = yes.
IF TPACCTF.FC_Credit[PI_Month] <> LD_CreditFC THEN
   ASSIGN TPACCTF.FC_Credit[PI_Month]  = LD_CreditFC
          LL_Error = yes.

IF TPACCTF.CC_Debit [PI_Month] <> LD_DebitCC THEN
   ASSIGN TPACCTF.CC_Debit [PI_Month]  = LD_DebitCC
          LL_Error = yes.
IF TPACCTF.CC_Credit[PI_Month] <> LD_CreditCC THEN
   ASSIGN TPACCTF.CC_Credit[PI_Month]  = LD_CreditCC
          LL_Error = yes.
IF LL_Error THEN DO:
   ASSIGN TPACCTF.LC_Debit [14] = 0
          TPACCTF.LC_Credit[14] = 0
          TPACCTF.FC_Debit [14] = 0
          TPACCTF.FC_Credit[14] = 0
          TPACCTF.CC_Debit [14] = 0
          TPACCTF.CC_Credit[14] = 0.
   DO i = 1 TO 13:
      ASSIGN TPACCTF.LC_Debit [14] = TPACCTF.LC_Debit [14] + TPACCTF.LC_Debit [i]
             TPACCTF.LC_Credit[14] = TPACCTF.LC_Credit[14] + TPACCTF.LC_Credit[i] 
             TPACCTF.FC_Debit [14] = TPACCTF.FC_Debit [14] + TPACCTF.FC_Debit [i]
             TPACCTF.FC_Credit[14] = TPACCTF.FC_Credit[14] + TPACCTF.FC_Credit[i]
             TPACCTF.CC_Debit [14] = TPACCTF.CC_Debit [14] + TPACCTF.CC_Debit [i]
             TPACCTF.CC_Credit[14] = TPACCTF.CC_Credit[14] + TPACCTF.CC_Credit[i].
   END.
END.
FIND TPACCTF WHERE TPACCTF.PIN = PI_PIN
               AND TPACCTF.PIN_Seq = PI_Seq
               AND TPACCTF.Fiscal_Year = STRING(PI_Year,"9999") NO-LOCK NO-ERROR.
MESSAGE "Balances were CORRECTED." SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
