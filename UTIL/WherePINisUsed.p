DEF INPUT PARAMETER iPIN AS INT NO-UNDO.
DEF INPUT PARAMETER lPrintMsg AS LOG NO-UNDO.

DEF VAR cPIN AS CHAR NO-UNDO.
DEF VAR cYear AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR iFundBalYear AS INT NO-UNDO.
DEF VAR cToken AS CHAR NO-UNDO.
DEF VAR LL_Used AS LOG NO-UNDO.
DEF VAR cMsg AS CHAR NO-UNDO.
DEF VAR cPolicy AS CHAR NO-UNDO.
DEF VAR lProposal AS LOG NO-UNDO.
DEF SHARED STREAM OUT-STREAM.

FIND FIRST FUNDBAL NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDBAL THEN iFundBalYear = YEAR(TODAY).
                         ELSE iFundBalYear = INTEGER(FUNDBAL.Fiscal_Year).

ASSIGN cPIN = TRIM(STRING(iPIN,">>>>>>>>>9"))
       LL_Used = NO.
DO:
    {util\HaveRecords.i ACCOUNTS PIN "in Current Accounts"}
    {util\HaveRecords.i CRCARDS  PIN "in Credit Cards}
    {util\HaveRecords.i INSURED PIN  "in Insureds Table}
    {util\HaveRecords.i CLAIMS PIN "in Claims"}
    /* POLICIES */
    IF CAN-FIND(FIRST POLCOM WHERE POLCOM.PIN = iPIN NO-LOCK) THEN DO:
       ASSIGN LL_Used = YES
              cMsg = "Have the Following Policies as Policyholder:".
       DISPLAY cMsg FORMAT "X(150)" AT 10 SKIP(1)
          WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
       DOWN 1 WITH FRAME HR-FRAME.
       FOR EACH POLCOM WHERE POLCOM.PIN = iPIN 
                         AND POLCOM.Rec_Type < "2" NO-LOCK:
           FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
           IF AVAILABLE AGENTS THEN DO:
              FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
           END.
           ASSIGN cPolicy = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + 
                            "/" + STRING(STRING(POLCOM.Policy_Seq, "9999"), "XX-XX")
                  lProposal = (POLCOM.Rec_Type = "0").
           DISPLAY STREAM OUT-STREAM
               cPolicy AT 14 FORMAT "X(16)" COLUMN-LABEL "Policy no"
               lProposal FORMAT "yes/" COLUMN-LABEL "Prop"
               POLCOM.PolicyName FORMAT "X(45)" COLUMN-LABEL "Policy Holder on Policy"
               POLCOM.Inception  FORMAT "99/99/9999" COLUMN-LABEL "Inception"
               POLCOM.Expiry     FORMAT "99/99/9999" COLUMN-LABEL "Expiry"
               POLCOM.Status_Code + "-" + (IF POLCOM.Status_Date = ? THEN " " ELSE STRING(POLCOM.Status_Date, "99/99/9999"))
                  FORMAT "X(12)" COLUMN-LABEL "Status"
               POLCOM.OldSystem FORMAT "Yes/" COLUMN-LABEL "Old"
               POLCOM.Agt_Code FORMAT "X(5)" COLUMN-LABEL "Agent" 
               PERSONS.FirstName + " " + PERSONS.Family FORMAT "X(30)" COLUMN-LABEL "Name" WHEN AVAILABLE AGENTS AND AVAILABLE PERSONS 
               WITH FRAME POLCOM-FRAME DOWN NO-BOX STREAM-IO WIDTH 240.
       END.
       DOWN 1 WITH FRAME HR-FRAME.
    END.
    {util\HaveRecords.i GRPMBR PIN "as Group Member"}
    {util\HaveRecords.i MSMADEP PIN "as Group Dependent"}

    IF CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = iPIN NO-LOCK) THEN DO:
        ASSIGN LL_Used = YES
               cMsg = "Have the Following Agent/Broker Records:".
        DISPLAY cMsg FORMAT "X(150)" AT 10 SKIP(1)
           WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
        DOWN 1 WITH FRAME HR-FRAME.
        FOR EACH AGENTS WHERE AGENTS.PIN = iPIN NO-LOCK:
            DISPLAY STREAM OUT-STREAM
                AGENTS.Agt_Code AT 14 FORMAT "X(5)" COLUMN-LABEL "Agent"
                AGENTS.In_Date  FORMAT "99/99/9999" COLUMN-LABEL "Since"
                AGENTS.Recruit_Agt FORMAT "X(5)" COLUMN-LABEL "Recruited by"
                WITH FRAME AGENT-FRAME DOWN NO-BOX STREAM-IO WIDTH 240.
        END.
        DOWN 1 WITH FRAME HR-FRAME.
    END.

    {util\HaveRecords.i ALPINSCVR PIN "in ALP Ins. Covers"}
    {util\HaveRecords.i COLLECTOR PIN "as Collector"}
    {util\HaveRecords.i DOCTORS PIN "as Doctor"}
    {util\HaveRecords.i UNPAID PIN "in UNPAID"}
    {util\HaveRecords.i HOSPITAL PIN "as HCP"}
    {util\HaveRecords.i EMPLOYEE PIN "as Employee"}
    {util\HaveRecords.i EXPERT PIN "as Expert"}
    {util\HaveRecords.i INSURCO PIN "as Insurance Co."}
    {util\HaveRecords.i FACESS PIN "in Facultative Cessions"}
    {util\HaveRecords.i FUNDS FundSrcPIN "as Fund Manager"}
    {util\HaveRecords.i BANKS PIN "as Bank"}
    {util\HaveRecords.i GROUPS PIN "as Group P/Holder"}
    /*
    {util\HaveRecords.i PERFORID PIN "in Persons Foreign ID"}
    */
    {util\HaveRecords.i PERFORID SourcePIN "as a Source of Foreign IDs"}
    {util\HaveRecords.i TPAREF PIN "in TPA References"}

    FOR EACH RELATIONS WHERE RELATIONS.PIN = iPIN
                         AND RELATIONS.Relation = "J" NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = RELATIONS.TO_PIN NO-LOCK:
        RUN util\IsPINUsed.p (RELATIONS.TO_PIN, PERSONS.Gender).
        IF RETURN-VALUE = "Yes" THEN DO:
           ASSIGN LL_Used = YES
                  cMsg = "IS RELATED TO JOINT PIN: " + TRIM(STRING(RELATIONS.TO_PIN)) + " - " +
                         PERSONS.FirstName + ", WHO HAVE TRANSACTIONS in the DATABASE.".
           DISPLAY STREAM OUT-STREAM
               cMsg AT 10
               WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
        END.
    END.
    RUN OtherTables.
    IF LL_Used = NO THEN DO:
       IF lPrintMsg THEN DO:
           DISPLAY STREAM OUT-STREAM
               "IS NOT USED ANYWHERE WHERE IT IS DIRECTLY ACCESSED." AT 10 SKIP(1)
                   "C A U T I O N" AT 10
                   "-------------" AT 10
                   "THE ABOVE DOES NOT MEAN IT IS NOT BEING USED AS A POLICY PAYER," AT 10
                   "HOWEVER, SINCE NO UNPAID RECORD HAS BEEN CURRENTLY FOUND, IT" AT 10 SKIP
                   "MEANS THAT SUCH POLICY HAVE HAD NO TRANSACTION SINCE." AT 10 SKIP(1)
                   "STILL THE ABOVE PIN MIGHT HAVE ADDRESS(ES) ON FILE, BUT" AT 10 SKIP
                   "THESE ARE NOT CONSIDERED AS ACTIVITIES." AT 10 
               WITH FRAME NOTUSED-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
       END.
    END.
END.
RETURN "".

PROCEDURE OtherTables:
DO:
   IF CAN-FIND(FIRST INVOICES WHERE INVOICES.InvType = "P"
                                AND INVOICES.PIN = iPIN NO-LOCK) THEN DO:
       ASSIGN LL_Used = YES
              cMsg = "Have Record(s) in PAYABLE INVOICES".
       DISPLAY STREAM OUT-STREAM
           cMsg AT 10
           WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
   END.
   
   IF CAN-FIND(FIRST INVOICES WHERE INVOICES.InvType = "R"
                                AND INVOICES.PIN = iPIN NO-LOCK) THEN DO:
       ASSIGN LL_Used = YES
              cMsg = "Have Record(s) in RECEIVABLE INVOICES".
       DISPLAY STREAM OUT-STREAM
           cMsg AT 10
           WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
   END.

   DO i = iFundBalYear TO YEAR(TODAY):
      cYear = STRING(i, "9999").
      IF CAN-FIND (FIRST FUNDBAL WHERE FUNDBAL.Fiscal_Year = cYear
                                   AND FUNDBAL.PIN = iPIN NO-LOCK) THEN DO:
          ASSIGN LL_Used = YES
                 cMsg = "Have Record(s) in Funds Balances".
          DISPLAY STREAM OUT-STREAM
              cMsg AT 10
              WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
      END.
   END.
   
   cToken = "HC$" + cPIN.
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       ASSIGN LL_Used = YES
              cMsg = "Have Record(s) in CLAIMS as HCP".
       DISPLAY STREAM OUT-STREAM
           cMsg AT 10
           WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
       LEAVE.
   END.

   cToken = "DR$" + cPIN.
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       ASSIGN LL_Used = YES
              cMsg = "Have Record(s) in CLAIMS as Treating Pysician".
       DISPLAY STREAM OUT-STREAM
           cMsg AT 10
           WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
       LEAVE.
   END.
   cToken = "CP$" + cPIN.
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       ASSIGN LL_Used = YES
              cMsg = "Have Record(s) in CLAIMS as Controlling Physician".
       DISPLAY STREAM OUT-STREAM
           cMsg AT 10
           WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
       LEAVE.
   END.
END.
RETURN "".
END PROCEDURE.
