/*   File: acc\PayBPIN.i
  Used in: acc\PayBPIN.w
   Action: Save Settlement Button */
DEF VAR LC_ChkStatus    AS CHAR   NO-UNDO.
DEF VAR LD_TotalLC      AS DEC    NO-UNDO.
DEF VAR LD_AmtLC        AS DEC    NO-UNDO.
DEF VAR LD_AmtFC        AS DEC    NO-UNDO.
DEF VAR LD_TotRefer     AS DEC    NO-UNDO.
DEF VAR LD_TotReferLC   AS DEC    NO-UNDO.
DEF VAR LD_TotDisc      AS DEC    NO-UNDO.
DEF VAR LD_TotDiscLC    AS DEC    NO-UNDO.
DEF VAR LD_ATotDisc     AS DEC    NO-UNDO.
DEF VAR LD_ATotDiscLC   AS DEC    NO-UNDO.
DEF VAR LD_AgtTotDisc   AS DEC    NO-UNDO.
DEF VAR LD_AgtTotDiscLC AS DEC    NO-UNDO.
DEF VAR LC_Reference    AS CHAR   NO-UNDO.
DEF VAR LC_GLNo         AS CHAR   NO-UNDO.
DEF VAR LR_HdrRecID     AS RECID  NO-UNDO.
DEF VAR LI_Serial       AS INT    NO-UNDO.
DEF VAR LC_CtrlKtg      AS CHAR   NO-UNDO.
DEF VAR LC_CtrlAcc      AS CHAR   NO-UNDO.
DEF VAR LC_Libelle      AS CHAR   NO-UNDO.
DEF VAR LC_PIN          AS CHAR   NO-UNDO.
DEF VAR LD_CheckAmtLC   AS DEC    NO-UNDO.
DEF VAR LD_CashAmtLC    AS DEC    NO-UNDO.
DEF VAR LC_RefList      AS CHAR   NO-UNDO.
DEF VAR LC_Code         AS CHAR   NO-UNDO.
DEF VAR LC_DocDesc      AS CHAR   NO-UNDO.
DEF VAR LC_TPName       AS CHAR   NO-UNDO.
DEF VAR LC_PIName       AS CHAR   NO-UNDO.
DEF VAR LD_AmtOC        AS DEC    NO-UNDO.
DEF VAR LC_PayerLibelle AS CHAR   NO-UNDO.
DEF VAR LD_PolToOpRate  AS DEC    NO-UNDO.
DEF VAR iCur            AS INT    NO-UNDO.
DEF VAR LD_PolRate      AS DEC    NO-UNDO.

DEF VAR LC_GLLibelle    AS CHAR   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN "INVALID".
   ASSIGN LC_TPName = "(" + Trim(String(LI_PIN,">>>>>>>9")) + "-PIN)"
          LC_PIN = "(PIN: " + Trim(String(LI_PIN,">>>>>>>9")) + ")"
          LC_PayerLibelle = LC_PayerName + "(" + Trim(String(LI_PIN,">>>>>>>9")) + ")"
          LD_AgtTotDisc   = 0
          LD_AgtTotDiscLC = 0
          LC_DocDesc      = "".

   IF LL_NoPIN AND
      (LC_Mode <> "3") THEN             /* Cash or Check */
      ASSIGN LC_TPName = "(" + Trim(String(LI_PIN,">>>>>>>9")) + "-" + LC_Drawer + ")"
             LC_PayerLibelle = LC_Drawer
             LL_NoPIN  = yes.
   STL-COMMIT:
   DO TRANSACTION
      ON ERROR UNDO STL-COMMIT, RETURN "ERROR"
      ON STOP  UNDO STL-COMMIT, RETURN "ERROR"
      ON QUIT  UNDO STL-COMMIT, RETURN "ERROR":
      /*
      MESSAGE "Creating Transaction" SKIP
              LC_OPCode SKIP
              "Cash:" LC_CashGLNo SKIP
              "U/Checks:" LC_ChecksGLNo SKIP
              "CK.Trn:" LC_ChkTrnGLNo SKIP
              "Amt:" LD_Balance. */

      FOR EACH UNPSOA WHERE UNPSOA.OCPaid <> 0 OR
                            (UNPSOA.OCPaid = 0 AND
                             UNPSOA.Discount <> 0 AND
                             UNPSOA.OCAmount = 0 ): /*UNPSOA.Discount = UNPSOA.TotalFC):*/
          IF UNPSOA.ReferCode <> "#ACC" AND
             UNPSOA.ReferCode <> "STP#" THEN DO:
             FIND UNPAID WHERE UNPAID.ReferCode = UNPSOA.ReferCode
                           AND UNPAID.SerialNo  = UNPSOA.SerialNo 
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE UNPAID THEN UNDO STL-COMMIT, RETURN "UNPAID".
             IF UNPAID.Prm_Status <> "U" OR
                UNPSOA.TotalFC    <> UNPAID.TotalFC OR 
                UNPSOA.TotalLC     <> UNPAID.TotalLC OR 
                UNPSOA.UnclearedFC <> UNPAID.UnclearedFC OR
                UNPSOA.UnclearedLC <> UNPAID.UnclearedLC THEN DO:
                MESSAGE "Unpaid Record:" TRIM(UNPAID.ReferCode) + "/" + TRIM(STRING(UNPAID.SerialNo)) SKIP
                        "For Policy:" TRIM(UNPAID.Product) + "/" + TRIM(STRING(UNPAID.Policy_No)) SKIP
                        "Has Changed since you have Started," SKIP
                        "possibly another user Cancelled or Changed it!" SKIP(1)
                        "Sorry, but you'll have to Restart over." SKIP(1)
                   VIEW-AS ALERT-BOX INFORMATION.
                UNDO STL-COMMIT, RETURN "CHANGED-STATUS".
             END.
             ASSIGN LI_Serial = UNPSOA.SerialNo
                    LI_Cur    = INTEGER(UNPSOA.Cur_Code)
                    UNPAID.AddDiscountLC = ROUND(UNPSOA.AddDiscount * LD_OPCYRate, LI_OPRound)
                    UNPAID.AddDiscountFC = ROUND(UNPAID.AddDiscountLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur])
                    UNPSOA.AddDiscountLC = UNPAID.AddDiscountLC
                    LD_PolToOpRate  = LD_CYRates[LI_Cur] / LD_OPCYRate
                    LC_DocDesc = (IF LENGTH(LC_DocDesc) < 500 THEN LC_DocDesc + CRLF + UNPSOA.FullRefer ELSE LC_DocDesc).
                    IF LENGTH(LC_DocDesc) > 500 THEN  LC_DocDesc = SUBSTR(LC_DocDesc,1,500).
             IF UNPSOA.OCBalance = 0 THEN DO:
                IF LC_OPCurCode = "01" THEN
                   ASSIGN LD_AmtLC          = UNPSOA.OCPaid
                          LD_AmtFC          = UNPAID.TotalFC - UNPAID.PaidFC - UNPSOA.Discount - UNPAID.AddDiscountFC.
                ELSE
                   ASSIGN LD_AmtFC          = UNPAID.TotalFC - UNPAID.PaidFC - UNPSOA.Discount - UNPAID.AddDiscountFC
                          LD_AmtLC          = ROUND(LD_AmtFC * LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
             END.
             ELSE DO:
                ASSIGN LD_AmtLC = ROUND(UNPSOA.OCPaid * LD_OPCYRate, LI_OPRound)
                       LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
             END.
             ASSIGN UNPAID.PaidFC = UNPAID.PaidFC + LD_AmtFC
                    UNPAID.PaidLC = UNPAID.PaidLC + LD_AmtLC
                    UNPSOA.FCPaid = LD_AmtFC
                    UNPSOA.LCPaid = LD_AmtLC.
             IF LC_Mode = "2" THEN 
                ASSIGN UNPAID.UnclearedFC = UNPAID.UnclearedFC + LD_AmtFC
                       UNPAID.UnclearedLC = UNPAID.UnclearedLC + LD_AmtLC.
             IF UNPAID.TotalFC = (UNPAID.PaidFC + 
                                  UNPAID.AddDiscountFC +
                                  UNPAID.Discount) THEN DO:
                IF UNPAID.UnclearedFC = 0 THEN DO:
                   ASSIGN UNPAID.Prm_Status = "P"
                          UNPAID.PaidDate   = TODAY
                          UNPSOA.Prm_Status = "".    /* To Flag Disc./Agents */
                   CASE UNPAID.ReferCode:
                        WHEN "POL#" OR
                        WHEN "REF#" THEN DO:
                             RUN UpdateCOMFYL.
                             IF RETURN-VALUE <> "" THEN UNDO STL-COMMIT, RETURN RETURN-VALUE. /*RETURN "COMFYL".*/
                         END.
                        WHEN "COM#" THEN DO:
                             FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                             IF NOT AVAILABLE COMBRD THEN UNDO STL-COMMIT, RETURN "COMBRD".
                             ASSIGN COMBRD.BrdStatus = "P".
                             FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                         END.
                        WHEN "RSP#" THEN DO:
                             FIND B-UNPAID WHERE B-UNPAID.ReferCode = UNPAID.LinkReferCode
                                             AND B-UNPAID.SerialNo  = UNPAID.LinkSerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                             IF NOT AVAILABLE B-UNPAID THEN UNDO STL-COMMIT, RETURN "NO-UNPAID-LINK".
                             ASSIGN B-UNPAID.UnclearedFC = B-UNPAID.UnclearedFC - LD_AmtFC
                                    B-UNPAID.UnclearedLC = B-UNPAID.UnclearedLC - LD_AmtLC.
                             IF B-UNPAID.UnclearedFC = 0 THEN DO:
                                RUN lib\GetCYRat.p (B-UNPAID.DueDate, B-UNPAID.Cur_Code, OUTPUT LD_PolRate).
                                ASSIGN B-UNPAID.UnclearedLC = 0
                                       B-UNPAID.Prm_Status = "P"
                                       UNPSOA.Discount = B-UNPAID.Discount
                                       iCur = INTEGER(UNPSOA.Cur_Code)
                                       UNPSOA.DiscountLC = ROUND(UNPSOA.Discount * LD_PolRate, LI_RoundTo[iCur]).
                                RUN UpdateCOMFYL-RSP.
                                IF RETURN-VALUE <> "" THEN UNDO STL-COMMIT, RETURN "COMFYL-RSP".
                             END.
                             FIND B-UNPAID WHERE B-UNPAID.ReferCode = UNPAID.LinkReferCode
                                             AND B-UNPAID.SerialNo  = UNPAID.LinkSerialNo NO-LOCK NO-ERROR.
                         END.
                   END CASE.
                END.
                ELSE DO:
                   ASSIGN UNPAID.Prm_Status = "W"
                          UNPSOA.Prm_Status = "".    /* To Flag Disc./Agents */                   
                   /*FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.*/
                   IF LOOKUP(Unpaid.ReferCode,"POL#,RSP#,REF#") > 0  THEN DO: /*Marie - 11/12/2007 */
                       FIND SUBFYL WHERE SUBFYL.Sub_SerNo = (IF  UNPAID.ReferCode = "RSP#" THEN UNPAID.LinkSerialNo ELSE UNPAID.SerialNo) NO-LOCK NO-ERROR.
                       IF AVAILABLE SUBFYL THEN DO:
                          IF SUBFYL.Com_Rate <> 0 AND
                             SUBFYL.FC_Net   <> 0 THEN DO:
                             FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
                             IF NOT AVAILABLE POLCOM  THEN UNDO STL-COMMIT, RETURN "POLICY-NOT-FOUND".
                             IF POLCOM.DiscPayer = "" THEN
                                ASSIGN UNPSOA.Prm_Status = "A".  /* Means Agent will bare Discount, if any */
                          END.
                       END.
                   END.
                END.
             END.
          END.
          ELSE DO:
             IF UNPSOA.ReferCode = "#ACC" THEN DO:
                ASSIGN LI_Serial     = (INTEGER(SUBSTR(STRING(UNPSOA.PIN,"99999999"),1,7)) * 100) + 
                                       UNPSOA.PINSeq
                                       /* (UNPSOA.PIN * 100) + UNPSOA.PINSeq Old Code */
                       LI_Cur        = INTEGER(UNPSOA.Cur_Code)
                       LD_AmtLC      = ROUND(UNPSOA.OCPaid * LD_OPCYRate, LI_OPRound)
                       LD_AmtFC      = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur])
                       UNPSOA.FCPaid = LD_AmtFC
                       UNPSOA.LCPaid = LD_AmtLC
                       LC_DocDesc    = (IF LENGTH(LC_DocDesc) < 500 THEN LC_DocDesc + CRLF +
                                           "A/c: " + TRIM(STRING(UNPSOA.PIN,">>>>>>>9")) + "-" + STRING(UNPSOA.PINSeq,"99") ELSE LC_DOCDESC). 
                 IF LENGTH(LC_DocDesc) > 500 THEN  LC_DocDesc = SUBSTR(LC_DocDesc,1,500).
             END.
             ELSE DO: /* Stamps */
                ASSIGN LI_Serial     = 0
                       LI_Cur        = INTEGER(UNPSOA.Cur_Code)
                       LD_AmtLC      = UNPSOA.TotalLC
                       LD_AmtFC      = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur])
                       LD_AmtFC      = UNPSOA.TotalLC
                       UNPSOA.FCPaid = LD_AmtFC
                       UNPSOA.LCPaid = LD_AmtLC
                       LC_DocDesc    = (IF LENGTH(LC_DOCDESC) < 500 THEN LC_DocDesc + CRLF + TRIM(UNPSOA.FullRefer) ELSE LC_DOCDESC). 
                 IF LENGTH(LC_DocDesc) > 500 THEN  LC_DocDesc = SUBSTR(LC_DocDesc,1,500).
             END.
          END.

          CREATE CFLOWSTL.
          ASSIGN CFLOWSTL.CFYear    = INTEGER(GC_Fiscal)
                 CFLOWSTL.CFDocNo   = (INTEGER(GC_Station) * 10000000) + LI_Doc_No
                 CFLOWSTL.ReferCode = UNPSOA.ReferCode
                 CFLOWSTL.SerialNo  = LI_Serial
                 CFLOWSTL.Cur_Code  = LC_OPCurCode
                 CFLOWSTL.OCPaid    = UNPSOA.OCPaid
                 CFLOWSTL.FCPaid    = LD_AmtFC
                 CFLOWSTL.LCPaid    = LD_AmtLC
                 LD_TotalLC         = LD_TotalLC + LD_AmtLC.

      END. /* FOR EACH UNPSOA ... */

      IF LC_Mode <> "2" THEN
         ASSIGN LC_ChkNo        = ""
                LD_ChkDate      = ?
                LI_BankNo       = 0
             /* LC_Drawer       = (IF LC_Mode = "3" THEN "" ELSE LC_Drawer) */
                LI_ClearSession = 0
                LI_Drawee       = 0
                LI_OrderPIN     = 0
                LC_ChkStatus    = "".
      ELSE
         IF LL_WePay THEN
            ASSIGN LC_ChkNo        = ""
                   LD_ChkDate      = TODAY
                   LI_BankNo       = 0
                   LI_ClearSession = 0
                   LI_Drawee       = LI_AccPIN
                   LC_ChkStatus    = "P".
         ELSE
            ASSIGN LC_ChkStatus = "1".

      ASSIGN LI_Cur = INTEGER(LC_OPCurCode).
      
      CREATE CFLOWTRN.
      ASSIGN CFLOWTRN.CFYear      = INTEGER(GC_Fiscal)
             CFLOWTRN.CFDocNo     = (INTEGER(GC_Station) * 10000000) + LI_Doc_No
             CFLOWTRN.CFDate      = TODAY
             CFLOWTRN.CFType      = (IF LL_WePay THEN "O"
                                        ELSE (IF LD_Balance = 0 THEN "L" ELSE "I"))
             CFLOWTRN.CFMode      = (IF CFLOWTRN.CFType = "L" THEN "L"
                                        ELSE ENTRY(INTEGER(LC_Mode), "C,K,A"))
             CFLOWTRN.Cur_Code    = LC_OPCurCode
             CFLOWTRN.OCAmount    = (IF LL_WePay THEN - LD_Balance
                                        ELSE LD_Balance)
             CFLOWTRN.PIN         = (IF LC_Mode <> "3" THEN 0 ELSE LI_AccPIN)
             CFLOWTRN.PIN_Seq     = (IF LC_Mode <> "3" THEN 0 ELSE LI_AccSeq)
             CFLOWTRN.BankPIN     = (IF LL_WePay AND LC_Mode = "2" THEN LI_AccPIN ELSE 0)
             CFLOWTRN.BankPINSeq  = (IF LL_WePay AND LC_Mode = "2" THEN LI_AccSeq ELSE 0).

      CREATE CFLOWDET.
      ASSIGN CFLOWDET.CFYear       = CFLOWTRN.CFYear
             CFLOWDET.CFDocNo      = CFLOWTRN.CFDocNo
             CFLOWDET.CFSeq        = 1
             CFLOWDET.CFMode       = CFLOWTRN.CFMode
             CFLOWDET.Cur_Code     = LC_OPCurCode
             CFLOWDET.OC_Amt       = CFLOWTRN.OCAmount
             CFLOWDET.LC_Amt       = LD_TotalLC
             CFLOWDET.CC_Amt       = (IF LC_OPCurCode = LC_CCurCode
                                         THEN CFLOWTRN.OCAmount
                                         ELSE ROUND(CFLOWDET.LC_Amt / LD_CYRates[LI_CCur], LI_RoundTo[LI_CCur])
                                      )
             CFLOWDET.ChkNo        = LC_ChkNo
             CFLOWDET.ChkDate      = LD_ChkDate
             CFLOWDET.CheckAmt     = (IF LC_Mode = "2" 
                                         THEN (IF LL_WePay 
                                                  THEN CFLOWTRN.OCAmount
                                                  ELSE LD_CheckAmt)
                                         ELSE 0)
             CFLOWDET.Drawee       = LI_Drawee
             CFLOWDET.Drawer       = LC_Drawer
             CFLOWDET.BankNo       = LI_BankNo
             CFLOWDET.ClearSession = LI_ClearSession
             CFLOWDET.CFStatus     = LC_ChkStatus
             CFLOWDET.ValueDate    = ?
             CFLOWDET.SignedBy     = (IF LC_Mode = "1" THEN LC_Bills ELSE "").

      /* Create G/L Document */
      CREATE GLDOCHDR.
      ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
             GLDOCHDR.Station_No   = INTEGER(GC_Station)
             GLDOCHDR.Doc_No       = LI_Doc_No
             GLDOCHDR.Doc_Date     = TODAY
             GLDOCHDR.Doc_Source   = LC_OPCode
             GLDOCHDR.Doc_Desc     = LC_TPName + " " + (IF LL_NoPIN THEN "" ELSE SEL-Clients:LIST-ITEMS) + 
                                     LC_DocDesc
             GLDOCHDR.LC_Credit    = 0
             GLDOCHDR.LC_Debit     = 0
             GLDOCHDR.Link_Type    = ""
             GLDOCHDR.Link_Refer   = ""
             GLDOCHDR.Nbr_Details  = 0
             GLDOCHDR.User_No      = GI_UserNo
             GLDOCHDR.Balanced     = no
             GLDOCHDR.Posted       = no
             GLDOCHDR.Reversed     = no
             LI_DocDetail          = 0
             LD_TotDBLC            = 0
             LD_TotCRLC            = 0.
      
      CASE LC_Mode:
           WHEN "1" THEN DO:         /* CASH */
                IF CFLOWTRN.OCAmount <> 0 THEN DO:
                   RUN CreateDocDetail (no, 0, 0, 
                                        LC_CashGLNo,
                                        /* (IF LL_WePay THEN "Cash Payment" ELSE "Cash Collection"), */
                                        LC_PayerLibelle,
                                        LC_OPCurCode,
                                        - CFLOWTRN.OCAmount,
                                        - LD_TotalLC,
                                        ABSOLUTE(CFLOWTRN.OCAmount)).
                END.
                ELSE DO:
                   IF LD_TotalLC <> 0 THEN DO:
                      IF LC_OPCurCode = "01" THEN DO:
                         MESSAGE "This Should Not Happen for Local C/Y Operation!" SKIP(1)
                                 "           Please, Call Data Quest!"
                            VIEW-AS ALERT-BOX ERROR.
                         UNDO STL-COMMIT, RETURN "SYS-ERROR".
                      END.
                      LC_Work = (IF LD_TotalLC > 0 THEN {&GL-NEGDIF} ELSE {&GL-POSDIF}).

                      RUN lib\GetGLAcc.p ({&GL-DIFXCHG} , LC_Work, "", OUTPUT LC_DifXchGLNo).
                      IF RETURN-VALUE <> "" THEN
                         UNDO STL-COMMIT, RETURN "CTRL-ACC".
                      LC_Work = (IF LD_TotalLC > 0 THEN "(+)" ELSE "(-)") + " Diff. of Exchange".
                      RUN CreateDocDetail (no, 0, 0, 
                                           LC_DifXchGLNo,
                                           LC_Work,
                                           "01",
                                           - LD_TotalLC,
                                           - LD_TotalLC,
                                           0).
                   END.
                END.
             END.
           WHEN "2" THEN DO:        /* CHECK */
                IF LL_WePay OR
                   CFLOWDET.CheckAmt = CFLOWTRN.OCAmount THEN DO:
                   IF NOT LL_WePay THEN 
                      LC_PayerLibelle = "CK." + LC_ChkNo + "/" + TRIM(STRING(LI_Drawee,">>>>>>>>9")) + " " + LC_PayerLibelle.
                      IF LENGTH(LC_PayerLibelle) > 500 THEN  LC_PayerLibelle = SUBSTR(LC_PayerLibelle,1,500).
                   ELSE
                      LC_PayerLibelle = "Chk.Pay. " + LC_Drawer.
                   RUN CreateDocDetail (no, 0, 0, 
                                        LC_ChecksGLNo,
                                        /* (IF LL_WePay THEN "Check Payment" ELSE "Check Collection"), */
                                        LC_PayerLibelle,
                                        LC_OPCurCode,
                                        - CFLOWTRN.OCAmount,
                                        - LD_TotalLC,
                                        ABSOLUTE(CFLOWTRN.OCAmount)).
                END.
                ELSE DO:
                   ASSIGN LD_CheckAmtLC = ROUND(CFLOWDET.CheckAmt * LD_OPCYRate, LI_OPRound)
                          LD_CashAmtLC  = LD_TotalLC - LD_CheckAmtLC
                          LC_PayerLibelle = "CK." + LC_ChkNo + "/" + TRIM(STRING(LI_Drawee,">>>>>>>>9")) + " " + LC_PayerLibelle.
                   IF LENGTH(LC_PayerLibelle) > 500 THEN  LC_PayerLibelle = SUBSTR(LC_PayerLibelle,1,500).
                   RUN CreateDocDetail (no, 0, 0, 
                                        LC_ChecksGLNo,
                                        /* "Check Collection", */
                                        LC_PayerLibelle,
                                        LC_OPCurCode,
                                        - CFLOWDET.CheckAmt,
                                        - LD_CheckAmtLC,
                                        ABSOLUTE(CFLOWDET.CheckAmt)).

                   RUN CreateDocDetail (no, 0, 0, 
                                        LC_CashGLNo,
                                        ((IF LD_CashAmt < 0 THEN "Bal.Payment" ELSE "Bal.Collect.") + LC_PayerLibelle),
                                        LC_OPCurCode,
                                        - LD_CashAmt,
                                        - LD_CashAmtLC,
                                        ABSOLUTE(LD_CashAmt)).
                END.
            END.
           WHEN "3" THEN DO:        /* IN A/C */
                FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_AccPIN
                                AND ACCOUNTS.PIN_Seq = LI_AccSeq NO-LOCK NO-ERROR.
                IF NOT AVAILABLE ACCOUNTS THEN
                   UNDO STL-COMMIT, RETURN "PIN-ACC".
                FIND B-PERSONS WHERE B-PERSONS.PIN = LI_AccPIN  NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE B-PERSONS THEN
                     UNDO STL-COMMIT, RETURN "NO-PERSON".
                IF B-PERSONS.Gender <> "B" THEN DO:
                   FOR EACH UNPSOA WHERE UNPSOA.OCPaid <> 0 OR
                                         (UNPSOA.OCPaid = 0 AND
                                          UNPSOA.Discount <> 0 ) NO-LOCK:  
                       LI_Cur   = INTEGER(ACCOUNTS.Cur_Code).
                       IF LC_Drawer = "" THEN 
                          ASSIGN LC_Libelle = (IF UNPSOA.ReferCode <> "#ACC" 
                                                  THEN ("Settl/" + UNPSOA.FullRefer)
                                                  ELSE UNPSOA.TrnLibelle).
                       ELSE
                          ASSIGN LC_Libelle = LC_Drawer.
                       IF LENGTH(LC_Libelle) > 500 THEN  LC_Libelle = SUBSTR(LC_Libelle,1,500).
                       IF UNPSOA.Cur_Code = LC_OPCurCode THEN
                          ASSIGN LD_AmtFC = UNPSOA.OCPaid
                                 LD_AmtLC = UNPSOA.LCPaid.
                       ELSE
                          ASSIGN LD_AmtLC = UNPSOA.LCPaid
                                 LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
                       IF LD_AmtFC <> 0 THEN DO:   /* patricia 10/11/2005*/
                           RUN CreateDocDetail (yes, LI_AccPIN, LI_AccSeq, 
                                                ACCOUNTS.GL_No,
                                                LC_Libelle,
                                                ACCOUNTS.Cur_Code,
                                                - LD_AmtFC,
                                                - LD_AmtLC,
                                                ABSOLUTE(UNPSOA.OCPaid)).
                       END.
                   END.
                END.
                ELSE DO:   /* 1 a/c Entry for Bank Accounts */
                   ASSIGN LD_AmtFC = 0
                          LD_AmtLC = 0
                          LD_AmtOC = LD_Settlement
                          LI_Cur   = INTEGER(ACCOUNTS.Cur_Code).
                   FOR EACH UNPSOA WHERE UNPSOA.OCPaid <> 0 OR
                                         (UNPSOA.OCPaid = 0 AND
                                          UNPSOA.Discount <> 0) NO-LOCK:
                       IF UNPSOA.Cur_Code = ACCOUNTS.Cur_Code THEN
                          ASSIGN LD_AmtFC = LD_AmtFC + UNPSOA.FCPaid
                                 LD_AmtLC = LD_AmtLC + UNPSOA.LCPaid.
                       ELSE
                          ASSIGN LD_AmtLC = LD_AmtLC + UNPSOA.LCPaid
                                 LD_AmtFC = LD_AmtFC + ROUND(UNPSOA.LCPaid / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
                       /* MESSAGE "FC:" LD_AmtFC SKIP
                               "LC:" LD_AmtLC SKIP
                               "FCPaid:" UNPSOA.FCPaid 
                               " LCPaid:" UNPSOA.LCPaid
                               " OCPaid:" UNPSOA.OCPaid. */
                   END.
                   IF LD_CashAmt > 0 THEN DO:
                      ASSIGN LD_AmtFC = LD_AmtFC - LD_CashAmt
                             LD_AmtLC = LD_AmtLC - ROUND(LD_CashAmt * LD_CYRates[LI_Cur], LI_RoundTo[1]).
                   END.
                   LC_Libelle = "Settl/Ref: " + LC_Drawer.
                   RUN CreateDocDetail (yes, LI_AccPIN, LI_AccSeq, 
                                        ACCOUNTS.GL_No,
                                        LC_Libelle,
                                        ACCOUNTS.Cur_Code,
                                        - LD_AmtFC,
                                        - LD_AmtLC,
                                        ABSOLUTE(LD_AmtFC)).
                   IF LD_CashAmt > 0 THEN DO:
                      RUN lib\GetGLAcc.p ({&GL-BANKS}, {&BANK-CHARGES}, "", OUTPUT LC_ChargesAcc).
                          IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
                      ASSIGN LD_AmtFC = LD_CashAmt
                             LD_AmtLC = ROUND(LD_CashAmt * LD_CYRates[LI_Cur], LI_RoundTo[1])
                             LC_Libelle = "Chg./" + TRIM(STRING(LI_AccPIN)) + "-" + STRING(LI_AccSeq,"99") + " Ref: " + LC_Drawer.
                      RUN CreateDocDetail (no, 0, 0, 
                                           LC_ChargesAcc,
                                           LC_Libelle,
                                           "01",
                                           - LD_AmtLC,
                                           - LD_AmtLC,
                                           ABSOLUTE(LD_AmtFC)).
                   END.
                END.
            END.
      END CASE.
      IF RETURN-VALUE <> "" THEN
         UNDO STL-COMMIT, RETURN "DOC-DETAIL".
      FOR EACH UNPSOA WHERE UNPSOA.ReferCode = "#ACC"
                        AND UNPSOA.OCPaid <> 0 NO-LOCK:
          FIND ACCOUNTS WHERE ACCOUNTS.PIN     = UNPSOA.PIN
                          AND ACCOUNTS.PIN_Seq = UNPSOA.PINSeq NO-LOCK NO-ERROR.
          IF NOT AVAILABLE ACCOUNTS THEN UNDO STL-COMMIT, RETURN "PIN-ACC".
          ASSIGN LI_Cur   = INTEGER(UNPSOA.Cur_Code).
          IF UNPSOA.Cur_Code = LC_OPCurCode THEN
             ASSIGN LD_AmtFC = UNPSOA.OCPaid
                    LD_AmtLC = UNPSOA.LCPaid.
          ELSE
             ASSIGN LD_AmtLC = UNPSOA.LCPaid
                    LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
          RUN CreateDocDetail (yes, UNPSOA.PIN, UNPSOA.PINSeq, 
                               ACCOUNTS.GL_No,
                               UNPSOA.TrnLibelle,
                               UNPSOA.Cur_Code,
                               LD_AmtFC,
                               LD_AmtLC,
                               ABSOLUTE(UNPSOA.OCPaid)).
      END.
      
      IF SEL-Clients:NUM-ITEMS > 1 THEN DO:
         LC_PayerLibelle = "Multiple PIN(s).".
      END.
      ELSE DO:
         LC_PayerLibelle = LC_PayerName + "(" + Trim(String(LI_PIN,">>>>>>>9")) + ")".
      END.
      FOR EACH UNPSOA WHERE (UNPSOA.LinkReferCode = "" OR UNPSOA.LinkReferCode = "OPF#")
                        AND UNPSOA.OCPaid <> 0:
          ASSIGN UNPSOA.LinkReferCode = UNPSOA.ReferCode.
      END.
      FOR EACH UNPSOA WHERE UNPSOA.ReferCode <> "#ACC"
                        AND (UNPSOA.OCPaid <> 0 OR
                             (UNPSOA.OCPaid = 0 AND
                              UNPSOA.Discount <> 0 AND
                              UNPSOA.Discount = UNPSOA.TotalFC)) NO-LOCK
          BREAK BY (UNPSOA.LinkReferCode + UNPSOA.Acc_Dest):
          IF FIRST-OF((UNPSOA.LinkReferCode + UNPSOA.Acc_Dest)) THEN DO:
             ASSIGN LC_Reference   = UNPSOA.LinkReferCode
                    LC_AccDest     = UNPSOA.Acc_Dest
                    LC_RefList     = ""
                    LD_TotRefer    = 0
                    LD_TotReferLC  = 0
                    LD_TotDisc     = 0
                    LD_TotDiscLC   = 0
                    LD_ATotDisc    = 0
                    LD_ATotDiscLC  = 0.
          END.

          ASSIGN LD_TotRefer   = LD_TotRefer   + UNPSOA.OCPaid
                 LD_TotReferLC = LD_TotReferLC + UNPSOA.LCPaid
                 LC_RefList    = LC_RefList + " " + UNPSOA.FullRefer
                 LI_Cur         = INTEGER(UNPSOA.Cur_Code)
                 LD_PolToOpRate = LD_CYRates[LI_Cur] / LD_OPCYRate.
          IF LENGTH(LC_RefList) > 500 THEN  LC_RefList = SUBSTR(LC_RefList,1,500).
          IF UNPSOA.OCBalance  = 0 THEN DO:
             IF UNPSOA.Prm_Status = ""  THEN DO:     /* Company bares Discounts */
                ASSIGN LD_TotDisc    = LD_TotDisc    + 
                                       ROUND(UNPSOA.Discount * LD_PolToOpRate, LI_OPRound) + 
                                       UNPSOA.AddDiscount
                       LD_TotDiscLC  = LD_TotDiscLC  + UNPSOA.DiscountLC + UNPSOA.AddDiscountLC.
                IF LC_OPCurCode = "01" THEN
                   LD_TotDisc = LD_TotDiscLC.
             END.
             ELSE DO:                                /* Agent bares Discounts */
                ASSIGN LD_ATotDisc   = LD_ATotDisc   + 
                                       ROUND(UNPSOA.Discount * LD_PolToOpRate, LI_OPRound) + 
                                       UNPSOA.AddDiscount
                       LD_ATotDiscLC = LD_ATotDiscLC + UNPSOA.DiscountLC + UNPSOA.AddDiscountLC.
                IF LC_OPCurCode = "01" THEN
                   LD_ATotDisc = LD_ATotDiscLC.
             END.
          END.          

          IF LAST-OF((UNPSOA.LinkReferCode + UNPSOA.Acc_Dest)) THEN DO:
             /*** GENERATE G/L Detail for Reference / Acc.Dest. ***/
             IF LD_TotRefer <> 0 OR
                LD_Settlement = 0 OR
                LD_TotDisc <> 0 OR
                LD_ATotDisc <> 0 THEN DO:
                ASSIGN LI_Work    = LOOKUP(UNPSOA.LinkReferCode, LC_UrefCodes).
                IF LI_Work > 0 THEN
                   ASSIGN LC_RefType = ENTRY(LI_Work, LC_UrefDesc)
                          LC_Code    = ENTRY(LI_Work, LC_URefTables)
                          LC_RefList = (IF LC_Code = "CLAIMDET"
                                           THEN (" " + SUBSTR(LC_RefList,2)) 
                                           ELSE LC_PayerLibelle).
                ELSE 
                   ASSIGN LC_RefType = "Settlement: " + UNPSOA.LinkReferCode
                          LC_RefList = "".
                FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE" 
                             AND CODES.Code     = LC_Reference NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CODES THEN
                   UNDO STL-COMMIT, RETURN "REFERCODE".
                ASSIGN LC_CtrlKtg = "_GL-" + ENTRY(1, CODES.Frn_Full, "|")
                       LC_CtrlAcc = ENTRY(2, CODES.Frn_Full, "|")
                       LC_Work    = (IF LENGTH(LC_AccDest) < 3 
                                        THEN UNPSOA.Cur_Code /* LC_OPCurCode */
                                        /* ELSE LC_AccDest). */
                                        ELSE (IF SUBSTR(LC_AccDest,1,3) = "*I*"
                                                 THEN SUBSTR(LC_AccDest,4,2)
                                                 ELSE LC_AccDest)). 
                /* MESSAGE LC_Work. */
                IF GC_CoDir = "Nisr" AND
                   LC_Reference = "STP#" THEN DO:
                   LC_CtrlAcc = LC_CtrlAcc + "-" + LC_ClaimType.
                END.
                RUN lib\GetGLAcc.p (LC_CtrlKtg, LC_CtrlAcc, LC_Work,
                                    OUTPUT LC_GLNo).
                IF RETURN-VALUE <> "" THEN
                   UNDO STL-COMMIT, RETURN "CTRL-ACC".
                FIND CHART WHERE CHART.GL_NO = LC_GLNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CHART THEN 
                   UNDO STL-COMMIT, RETURN "GL-NO".
                IF NOT CHART.GL_Detail THEN
                   UNDO STL-COMMIT, RETURN "GL-NOT-DETAIL".
                ASSIGN LI_Cur   = INTEGER(CHART.Cur_Code)
                       LD_AgtTotDisc   = LD_AgtTotDisc   + LD_ATotDisc
                       LD_AgtTotDiscLC = LD_AgtTotDiscLC + LD_ATotDiscLC.
                IF CHART.Cur_Code = LC_OPCurCode THEN
                   ASSIGN LD_AmtFC = LD_TotRefer   + LD_TotDisc   + LD_ATotDisc
                          LD_AmtLC = LD_TotReferLC + LD_TotDiscLC + LD_ATotDiscLC.
                ELSE
                   ASSIGN LD_AmtLC = LD_TotReferLC + LD_TotDiscLC + LD_ATotDiscLC
                          LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
                LC_GLLibelle = (LC_RefType + " " + LC_RefList).
                RUN CreateDocDetail (no, 0, 0, 
                                     LC_GLNo,
                                     LC_GLLibelle,
                                     CHART.Cur_Code,
                                     LD_AmtFC,
                                     LD_AmtLC,
                                     ABSOLUTE(LD_TotRefer + LD_TotDisc + LD_ATotDisc)).
             END.
             
             /*** GENERATE G/L Detail for Discount / Acc.Dest. ***/
             IF LD_TotDisc <> 0 THEN DO:
                RUN lib\GetGLAcc.p ({&GL-DISC-HDR}, {&GL-DISCOUNT}, LC_AccDest,
                                    OUTPUT LC_GLNo).
                IF RETURN-VALUE <> "" THEN
                   UNDO STL-COMMIT, RETURN "CTRL-ACDISC".
                FIND CHART WHERE CHART.GL_NO = LC_GLNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CHART THEN 
                   UNDO STL-COMMIT, RETURN "DISC-GLNO".
                IF NOT CHART.GL_Detail THEN
                   UNDO STL-COMMIT, RETURN "DISC-GL-NOT-DETAIL".
                ASSIGN LI_Cur   = INTEGER(CHART.Cur_Code).
                IF CHART.Cur_Code  = LC_OPCurCode THEN
                   ASSIGN LD_AmtFC = LD_TotDisc
                          LD_AmtLC = LD_TotDiscLC.
                ELSE
                   ASSIGN LD_AmtLC = LD_TotDiscLC
                          LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).
                RUN CreateDocDetail (no, 0, 0, 
                                     LC_GLNo,
                                     "Prm.Disc. " + LC_PIN,
                                     CHART.Cur_Code,
                                     - LD_AmtFC,
                                     - LD_AmtLC,
                                     ABSOLUTE((IF CHART.Cur_Code = LC_OPCurCode
                                                  THEN LD_AmtFC
                                                  ELSE LD_TotDisc))).
             END.
          END.
      END. /* FOR EACH UNPSOA... */
      
      /*** GENERATE G/L Detail for Agents Discounts, if any ***/
      IF LD_AgtTotDisc <> 0 THEN DO:
         RUN lib\GetGLAcc.p ({&GL-AGENTS}, {&GL-AGTDISC}, "",
                             OUTPUT LC_GLNo).
         IF RETURN-VALUE <> "" THEN
            UNDO STL-COMMIT, RETURN "CTRL-AGTDISC".
         FIND CHART WHERE CHART.GL_NO = LC_GLNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CHART THEN 
            UNDO STL-COMMIT, RETURN "AGT-DISC-GLNO".
         IF NOT CHART.GL_Detail THEN
            UNDO STL-COMMIT, RETURN "AGT-DISC-GL-NOT-DETAIL".
         ASSIGN LI_Cur   = INTEGER(CHART.Cur_Code).
         IF CHART.Cur_Code  = LC_OPCurCode THEN
            ASSIGN LD_AmtFC = LD_AgtTotDisc
                   LD_AmtLC = LD_AgtTotDiscLC.
         ELSE
            ASSIGN LD_AmtLC = LD_AgtTotDiscLC
                   LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[LI_Cur], LI_RoundTo[LI_Cur]).

         RUN CreateDocDetail (no, 0, 0, 
                              LC_GLNo,
                              "Discount/Agents" + LC_PIN,
                              CHART.Cur_Code,
                              - LD_AmtFC,
                              - LD_AmtLC,
                              ABSOLUTE(LD_AgtTotDisc)).
      END.
      
      /* Update Document Header */
      ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
             GLDOCHDR.LC_Credit    = LD_TotCRLC
             GLDOCHDR.LC_Debit     = LD_TotDBLC
             GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
             LR_HdrRecID           = RECID(GLDOCHDR).
      IF NOT GLDOCHDR.Balanced THEN DO:
         /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                     LC Amounts              Date: Sep. 27th, 1999 */
         RUN acc\gl\DocAdjLC.p (LR_HdrRecID).     /* Try to Adjust */
         IF RETURN-VALUE = "" THEN DO:
            ASSIGN LD_TotDBLC = 0
                   LD_TotCRLC = 0.
            FOR EACH GLDOCDET OF GLDOCHDR NO-LOCK:
                IF GLDOCDET.LC_Amount < 0
                   THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
                   ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
            END.
            ASSIGN GLDOCHDR.LC_Credit    = LD_TotCRLC
                   GLDOCHDR.LC_Debit     = LD_TotDBLC
                   GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC).
            IF NOT GLDOCHDR.Balanced THEN DO:
               MESSAGE "W  A  R  N  I  N  G" SKIP(1)
                       "Generated Document Not Balanced!" SKIP
                       "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                       "OPERATION WAS ABORTED!." SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               UNDO STL-COMMIT, RETURN "UNBALANCED".
            END.
         END.
         ELSE DO:
            LC_Work = RETURN-VALUE.
            RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            MESSAGE "W  A  R  N  I  N  G" SKIP(1)
                    "Generated Document Not Balanced!" SKIP
                    "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                    "OPERATION WAS ABORTED!." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            UNDO STL-COMMIT, RETURN "UNBALANCED".
         END.
      END.
      RUN acc\gl\DOC-POST.p (LR_HdrRecID).
      IF RETURN-VALUE <> "" THEN 
         UNDO STL-COMMIT, RETURN "POSTING".
      
      IF LL_RollBack THEN DO:
         LL_WORK = no.
         MESSAGE " ROLL-BACK OPTION" SKIP(1)
                 "Commit Transaction?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Roll-Back Option..."
          UPDATE LL_WORK.
         IF NOT LL_WORK THEN DO:
            RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
            OUTPUT TO VALUE(LC_Work) APPEND.
            FOR EACH UNPSOA WHERE UNPSOA.ReferCode = "RSP#" 
                              AND UNPSOA.OCPaid <> 0 NO-LOCK,
                EACH UNPAID WHERE UNPAID.ReferCode = UNPSOA.LinkReferCode
                              AND UNPAID.SerialNo  = UNPSOA.LinkSerialNo NO-LOCK:
                PAGE.
                DISPLAY UNPAID WITH FRAME UNP-FRAME SIDE-LABELS 1 COL STREAM-IO WIDTH 240.
                FOR EACH COMFILE WHERE COMFILE.ComSerNo = UNPAID.SerialNo NO-LOCK:
                    DISPLAY COMFILE.Agt_Code COMFILE.RecType COMFILE.ComValue COMFILE.AppliedRate 
                            COMFILE.FC_ComAmt COMFILE.FC_Discount COMFILE.LC_ComAmt COMFILE.LC_Discount  
                       WITH FRAME COM-FRAME DOWN STREAM-IO WIDTH 240.
                    DOWN 1 WITH FRAME COM-FRAME.
                END.
            END.             OUTPUT CLOSE.
            RUN util\ViewFilD.w (LC_WORK).
            UNDO STL-COMMIT, RETURN "ROLL-BACK-OPTION".
         END.
      END.
   END.   /* TRANSACTION */
END.
RETURN "".
