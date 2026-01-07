/* File: insur\PrmCompute.i */
DEF VAR LI_NbrDays     AS INT  NO-UNDO.
DEF VAR LL_Fraction    AS LOG  NO-UNDO.
DEF VAR LL_LTFraction  AS LOG  NO-UNDO.
DEF VAR LC_PayFrq      AS CHAR NO-UNDO.
DEF VAR LD_Ratio       AS DEC  NO-UNDO.
DEF VAR LD_PeriodRatio AS DEC  NO-UNDO.
DEF VAR LD_Inception   AS DATE NO-UNDO.
DEF VAR LD_Expiry      AS DATE NO-UNDO.
DEF VAR LC_NegProg     AS CHAR NO-UNDO.
DEF VAR LD_EndPrem     AS DEC  NO-UNDO.
DEF VAR LD_StpCost     AS DEC  NO-UNDO.
DEF VAR LD_TaxCost     AS DEC  NO-UNDO.
DEF VAR LD_Issued      AS DATE NO-UNDO.
DEF VAR LD_Date        AS DATE NO-UNDO.
DEF VAR LD_Date1       AS DATE NO-UNDO.
DEF VAR LD_WDate       AS DATE NO-UNDO.
DEF VAR LI_Days        AS INT  NO-UNDO.
DEF VAR LD_LstNxtPrm   AS DATE NO-UNDO.
DEF VAR LI_Dec         AS INT  NO-UNDO.
DEF VAR LD_ALPNextPremium AS DATE NO-UNDO.
DEF VAR lNoFixedStamps AS LOG NO-UNDO.
DEF VAR LD_Diff        AS DEC  NO-UNDO.
DEF VAR LD_Sum         AS DEC  NO-UNDO.
DEF VAR LL_Subs        AS LOG  NO-UNDO.
DEF VAR LD_grossfirst  AS DEC  NO-UNDO.
DEF VAR LD_grossfrq    AS DEC  NO-UNDO.
DEF VAR LL_GTN         AS LOG  NO-UNDO.
DEF VAR LL_GAN         AS LOG  NO-UNDO. /* FOR PRODUCTS THAT HAVE 2 TARIFF TABLES: GROSS AND NET*/
DEF VAR LD_NewExpiry   AS DATE NO-UNDO.

DEF VAR LI_PrevpolSerno AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program = "lib\Premium.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).
   IF LOOKUP("NO-PP", PRODUCT.ProductScope) > 0 THEN 
          RUN Lib\GetExpiry.p (BUFFER POLCOM, OUTPUT LD_NewExpiry).
   IF P_Action <> "View" THEN DO:
      /* MESSAGE LL_ApplyStrategy SKIP "Str:" PRODSTR.Charges_Pct SKIP 
              "Pol:" POLCOM.ChargesPct SKIP(1)
              "Cost:" POLCOM.Policy_Cost. */
      IF LL_ApplyStrategy THEN
         POLCOM.ChargesPct = PRODSTR.Charges_Pct.
      ASSIGN LD_FixedLC = (IF LL_StpExempt AND
                              LL_FxdStpExempt THEN 0 ELSE (LD_1CopyLC * POLCOM.Nbr_Copies))
             POLCOM.Fixed_Stamps = ROUND((LD_FixedLC / LD_CYRate), LI_RoundFixed)
             LD_FixedFirst = POLCOM.Fixed_Stamps
             LD_FixedFrq   = POLCOM.Fixed_Stamps
             LD_StpRate = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
             LD_TaxRate = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
             POLCOM.Charges = ROUND(POLCOM.Net_Premium * POLCOM.ChargesPct / 100, LI_CurDec)
             LD_ChargesFrq  = POLCOM.Charges.
      
      IF PRODUCT.ALProduct OR
         (NOT LL_ApplyStrategy AND
          (LD_PolicyCost > 0 OR LL_NoPolCost)) THEN DO:
         POLCOM.Policy_Cost = LD_PolicyCost.
      END.
      ELSE DO:
         ASSIGN LD_Work = (IF LL_Amendment OR (LL_Renewal AND PRODUCT.Long_Term)
                              THEN PRODSTR.LC_Cost_End 
                              ELSE PRODSTR.LC_Cost_NB)
                POLCOM.Policy_Cost = (IF POLCOM.Src_of_Bus = "0" 
                                         THEN ROUND((LD_Work / LD_CYRate), LI_CurDec)
                                         ELSE 0).
      END.
      /* MESSAGE LL_ApplyStrategy SKIP "Str:" PRODSTR.Charges_Pct SKIP 
              "Pol:" POLCOM.ChargesPct SKIP(1)
              "Cost:" POLCOM.Policy_Cost. */
      RUN VALUE(LC_Program) (POLCOM.Src_of_Bus, POLCOM.Cur_Code, 
                             POLCOM.Net_Premium,
                             INPUT-OUTPUT LD_ChargesFrq,
                             POLCOM.Policy_Cost, 
                             POLCOM.Fixed_Stamps,
                             LD_StpRate, LD_TaxRate, LI_RoundUp,
                             OUTPUT  LD_StampsFrq,
                             OUTPUT  LD_TaxFrq,
                             OUTPUT  LD_TotalFrq).
      ASSIGN POLCOM.Charges = LD_ChargesFrq
             POLCOM.Stamps  = LD_StampsFrq
             POLCOM.Tax     = LD_TaxFrq
             POLCOM.Total_Premium = LD_TotalFrq.
   END.
   ASSIGN LC_PayFrq    = POLCOM.Pay_Frq
          LD_FPremFrom = (IF LL_Amendment OR (LL_Renewal AND PRODUCT.Long_Term)
                             THEN (IF PRODUCT.Category = "M" THEN POLCOM.Inception ELSE POLCOM.EndInception) 
                             ELSE POLCOM.Inception).
   IF LL_OldSystem THEN DO: 
      IF POLCOM.Pay_Frq <> "S" THEN DO:
         LD_Date1 = POLCOM.Next_Premium.
         RUN lib\SubMth.p (INPUT-OUTPUT LD_Date1, 12).
         IF POLCOM.Inception >= LD_Date1 THEN LD_FPremFrom = POLCOM.Inception.
         ELSE DO:
            IF (LD_Date1 - POLCOM.Inception) > 364 THEN LD_FPremFrom = LD_Date1.
            ELSE LD_FPremFrom = POLCOM.Inception.
         END.
      END.
      ELSE DO:
         LD_FPremFrom = POLCOM.Inception.
      END.
   END.

   IF PRODUCT.WholePeriod OR
      PRODUCT.Category = "M" THEN DO:
      ASSIGN LD_FPremTo  = POLCOM.Expiry
             LL_Fraction = no.
   END.
   ELSE DO:
      ASSIGN LD_Expiry = POLCOM.Expiry.
      IF PRODUCT.Long_Term THEN DO:
         IF LL_Amendment /*AND 
            NOT LL_Renewal */ THEN DO:
            IF POLCOM.Pay_Frq <> "S" THEN DO:
               /* RUN lib\NxtLifPr.p (LD_FPremFrom, LD_Expiry, LC_PayFrq,
                                   OUTPUT LD_FPremTo, OUTPUT LL_Fraction). */
               /*IF NOT LL_OldSystem AND NOT (PRODUCT.ALProduct AND LOOKUP(GC_Codir, "ADIR") > 0) THEN DO:*/
               IF NOT LL_OldSystem AND NOT PRODUCT.ALProduct AND P_Action <> "View"  THEN DO:
                  LD_FPremTo = POLCOM.Expiry.
                  REPEAT:
                     RUN lib\SubMth.p (INPUT-OUTPUT LD_FPremTo, 12).
                     IF LD_FPremTo <= POLCOM.EndInception THEN DO:
                        RUN lib\AddMth.p (INPUT-OUTPUT LD_FPremTo, 12).
                        LEAVE.
                     END.
                  END.
                  /* LD_FPremTo = MAXIMUM(LD_FPremTo, POLCOM.Next_Premium). */
                  LD_FPremTo = MAXIMUM(LD_FPremTo, LD_OldNxtPrm).
                  IF P_Action <> "View" THEN
                     ASSIGN POLCOM.Next_Premium = LD_FPremTo.
               END.
               ELSE DO:
                  ASSIGN LD_FPremTo = POLCOM.Next_Premium.
               END.
            END.
            ELSE DO:
               ASSIGN LD_FPremTo = POLCOM.Expiry.
            END.
         END.
         ELSE DO:
            IF LC_PayFrq = "S" THEN DO:
               RUN lib\NxtRenew.p (LD_FPremFrom, LD_Expiry, LC_PayFrq,
                                   OUTPUT LD_FPremTo, OUTPUT LL_Fraction).
            END.
            ELSE DO:
               IF /* NOT LL_OldSystem AND */
                  NOT LL_Renewal THEN DO:
                  ASSIGN LD_ALPNextPremium = ?.
                  IF PRODUCT.ALProduct /*AND LOOKUP(GC_Codir, "ADIR") > 0*/ THEN DO:
                     ASSIGN LD_ALPNextPremium = POLCOM.Next_Premium.
                  END.
                  ASSIGN LD_Expiry = POLCOM.Inception.
                  RUN lib\AddMth.p (INPUT-OUTPUT LD_Expiry, 12).
                  ASSIGN LL_LTFraction = no
                         LL_Work = (DAY(POLCOM.Inception) = DAY(POLCOM.Expiry)) AND
                                   (MONTH(POLCOM.Inception) = MONTH(POLCOM.Expiry)).
                  IF NOT LL_Work THEN DO:
                     IF MONTH(POLCOM.Inception) = MONTH(POLCOM.Expiry) AND MONTH(POLCOM.Inception) = 2 AND
                        DAY(POLCOM.Inception) = 29 AND DAY(POLCOM.Expiry) = 28 THEN DO:
                     END.
                     ELSE DO:
                        RUN GetNextPrem (INPUT-OUTPUT LD_Expiry).
                     END.
                     LL_LTFraction = yes.
                  END.
                  IF LD_ALPNextPremium = ? THEN DO:
                     RUN lib\NxtRenew.p (LD_FPremFrom, LD_Expiry, LC_PayFrq,
                                         OUTPUT LD_FPremTo,
                                         OUTPUT LL_Fraction).
                     IF LL_LTFraction AND LC_PayFrq = "Y" THEN LL_Fraction = yes.
                  END.
                  ELSE DO:
                     ASSIGN LD_FPremTo = LD_ALPNextPremium
                            LL_Fraction = NO.
                  END.
               END.
               ELSE DO:
                  ASSIGN LL_LTFraction = no
                         LL_Fraction   = no
                         LD_FPremTo = (IF POLCOM.Pay_Frq = "S" THEN POLCOM.Expiry ELSE POLCOM.Next_Premium).
               END.
               IF LL_OldSystem THEN
                  LD_FPremTo = (IF POLCOM.Pay_Frq = "S" THEN POLCOM.Expiry ELSE POLCOM.Next_Premium).
            END.
         END.
      END.
      ELSE DO:
         IF NOT LL_Amendment THEN DO:
            RUN lib\NxtRenew.p (LD_FPremFrom, LD_Expiry, LC_PayFrq,
                                OUTPUT LD_FPremTo,
                                OUTPUT LL_Fraction).
         END.
         ELSE DO:
            /* ASSIGN LD_FPremTo = POLCOM.Next_Premium.  
            LD_Expiry = (IF INDEX("YS", POLCOM.Pay_Frq) > 0 THEN POLCOM.Expiry ELSE POLCOM.Next_Premium).
            OLD CODE */
            LD_Expiry = POLCOM.Expiry.
            /* Find 1st Policy Frequency Date */
            RUN lib\NxtRenew.p (/* LD_FPremFrom*/ POLCOM.Inception, LD_Expiry, LC_PayFrq,
                                OUTPUT LD_FPremTo, OUTPUT LL_Fraction).
            IF INDEX("HQM", POLCOM.Pay_Frq) > 0 AND
               POLCOM.Next_Premium <= POLCOM.Expiry THEN DO:
               LD_LstNxtPrm = DATE(Month(Today), Day(LD_OldNxtPrm), Year(Today)) NO-ERROR.
               IF ERROR-STATUS:ERROR THEN DO:
                  LD_LstNxtPrm = DATE(Month(Today), Day(LD_OldNxtPrm) - 1, Year(Today)) NO-ERROR.
                  IF ERROR-STATUS:ERROR THEN 
                     LD_LstNxtPrm = DATE(Month(Today), Day(LD_OldNxtPrm) - 2, Year(Today)).
               END.
               RUN lib\AddMth.p(INPUT-OUTPUT LD_LstNxtPrm, 1).
               DO WHILE LD_LstNxtPrm <= LD_FPremFrom :
                  RUN lib\AddMth.p(INPUT-OUTPUT LD_LstNxtPrm, 1).
               END.
            END.
            ELSE DO:
               LD_LstNxtPrm = LD_OldNxtPrm.
            END.
            /* New CODE Feb. 16,2000 */
            IF INDEX("HQM", POLCOM.Pay_Frq) > 0 AND 
               LD_FPremTo < LD_LstNxtPrm THEN DO:
               LI_Work = INTEGER(ENTRY(INDEX("HQM", POLCOM.Pay_Frq), "6,3,1")).
               DO WHILE LD_FPremTo < LD_LstNxtPrm:
                  RUN lib\AddMth.p(INPUT-OUTPUT LD_FPremTo, LI_Work).
               END.
            END.
            LD_FPremTo = MAXIMUM(LD_FPremTo, LD_LstNxtPrm).            

            /* OLD CODE Feb. 16,2000
            IF INDEX("HQM", POLCOM.Pay_Frq) > 0 AND 
               LD_FPremTo < LD_OldNxtPrm THEN DO:
               LI_Work = INTEGER(ENTRY(INDEX("HQM", POLCOM.Pay_Frq), "6,3,1")).
               DO WHILE LD_FPremTo < LD_OldNxtPrm:
                  RUN lib\AddMth.p(INPUT-OUTPUT LD_FPremTo, LI_Work).
               END.
            END.
            LD_FPremTo = MAXIMUM(LD_FPremTo, LD_OldNxtPrm). */
            IF LL_Fraction AND
               (INDEX("YS", POLCOM.Pay_Frq) = 0) THEN DO:
               MESSAGE "Please Check Amendment Period and Next Premium Date!" SKIP(1)
                       "TIP: IF Displayed values are incorrect, then:" SKIP
                       "     - Select a Lower Frequency to Adjust, and" SKIP
                       "     - Re-Select the Required Frequency." SKIP(1)
                  VIEW-AS ALERT-BOX WARNING.
            END.
         END.
      END.
   END.
   IF P_Action <> "View" THEN DO:
      IF NOT LL_OldSystem THEN
         ASSIGN POLCOM.Next_Premium = LD_FPremTo.
   END.
   CASE LC_PayFrq:
        WHEN "H" THEN ASSIGN LD_Multiplier = FRQCHG.Half_Yearly  LI_NbrPaym = 2.
        WHEN "Q" THEN ASSIGN LD_Multiplier = FRQCHG.Quarterly    LI_NbrPaym = 4.
        WHEN "M" THEN ASSIGN LD_Multiplier = FRQCHG.Monthly      LI_NbrPaym = 12.
        WHEN "Y" THEN ASSIGN LD_Multiplier = 1 LI_NbrPaym = 1  LD_NetFrq = POLCOM.Net_Premium.
        OTHERWISE DO:
           ASSIGN LD_Multiplier = 1      LI_NbrPaym    = 1
                  LD_NetFrq     = POLCOM.Net_Premium
                  LD_ChargesFrq = POLCOM.Charges
                  LD_CostFrq    = POLCOM.Policy_Cost
                  LL_Fraction   = yes    LD_FixedFrq   = 0
                  LD_StampsFrq  = ?      LD_TaxFrq     = ?.
        END.
   END.
   IF LI_NbrPaym > 1 THEN DO:
      ASSIGN LI_Dec = (IF LOOKUP(GC_CoDir,"AROPE,ADIR,NISR") = 0
                          THEN (IF POLCOM.Cur_Code = "01" THEN LI_LCDec ELSE LI_CurDec) 
                          ELSE 0).
      IF LL_OnePayCheck AND (INDEX("BK",POLCOM.Pay_Mode) > 0) THEN DO:
         LD_NetFrq = ROUND(POLCOM.Net_Premium / LI_NbrPaym, LI_Dec).
      END.
      ELSE DO:
         ASSIGN LD_NetFrq = ROUND(POLCOM.Net_Premium * LD_Multiplier, LI_Dec)
                LD_Total  = LD_NetFrq * LI_NbrPaym
                LD_FrqChg = LD_Total - POLCOM.Net_Premium.
         IF FRQCHG.Max_Value > 0 AND
            LD_FrqChg > FRQCHG.Max_Value THEN DO:
            LD_NetFrq = ROUND((POLCOM.Net_Premium + FRQCHG.Max_Value) / LI_NbrPaym, 0).
         END.
      END.
   END.
   IF PRODUCT.ALProduct THEN
      LD_NetFrq = POLCOM.Net_Frq.
  &IF {&GUI-RUN} = "YES" &THEN
   IF P_Action = "View" THEN
      /* MESSAGE LD_NetFrq "::" POLCOM.Net_Frq. */
      LD_NetFrq = POLCOM.Net_Frq.
  &ENDIF
   ASSIGN LD_ChargesFrq = ROUND(LD_NetFrq * POLCOM.ChargesPct / 100, LI_CurDec)
          LD_CostFrq    = (IF INDEX("YS", POLCOM.Pay_Frq) > 0
                              THEN (IF POLCOM.Src_of_Bus = "0" AND NOT PRODUCT.Long_Term
                                       THEN POLCOM.Policy_Cost ELSE 0)
                              ELSE 0)
          LD_FixedFrq   = (IF (PRODUCT.ALProduct = NO AND PRODUCT.Category <> "L") AND 
                              INDEX("YS", POLCOM.Pay_Frq) > 0 
                              THEN POLCOM.Fixed_Stamps
                              ELSE 0).
   RUN VALUE(LC_Program) (POLCOM.Src_of_Bus, POLCOM.Cur_Code, 
                          LD_NetFrq, 
                          INPUT-OUTPUT LD_ChargesFrq, 
                          LD_CostFrq,  LD_FixedFrq, LD_StpRate, LD_TaxRate, LI_RoundUp,
                          OUTPUT  LD_StampsFrq, OUTPUT  LD_TaxFrq, OUTPUT  LD_TotalFrq).
   IF LL_Fraction OR LL_Amendment THEN DO:
      IF PRODUCT.WholePeriod OR
         PRODUCT.Category = "M" THEN DO:
         ASSIGN LI_NbrDays = 1 LD_Ratio = 1 LD_PeriodRatio = 1.
      END.
      ELSE DO:
         ASSIGN LI_NbrDays  = LD_FpremTo - LD_FPremFrom
                LD_WDate    = LD_FpremTo.
         RUN LIB\SUBMTH.P (INPUT-OUTPUT LD_WDATE, INPUT 12). 
         ASSIGN LI_Days     = LD_FpremTo - LD_WDate
                LD_Ratio    = LI_Days / LI_NbrPaym.
         RUN lib\DatRatio.p (LD_FPremFrom, LD_FPremTo, OUTPUT LD_PeriodRatio).
         LD_PeriodRatio = LD_PeriodRatio * LI_NbrPaym.
         /* IF GL_Develop THEN MESSAGE "From:" LD_FPremFrom "  To:" LD_FpremTo SKIP
                    "#Days:" LI_NbrDays SKIP "Ratio:" LD_Ratio SKIP "PeriodRatio:" LD_PeriodRatio. */
         IF LI_NbrPaym = 1 AND
            LI_NbrDays < 365 AND 
            NOT LL_Amendment AND
            POLCOM.Src_of_Bus = "0" THEN DO:
            RUN lib\ShortPer.p (PRODSTR.Product, PRODSTR.Str_No, no, INPUT-OUTPUT LI_NbrDays).
            IF LL_ShortPerDays 
               THEN LD_PeriodRatio = LI_NbrDays / 365.  /* LI_Days Nabil 27/4/2000 */
               ELSE LD_PeriodRatio = LI_NbrDays / 100.
            /* MESSAGE PRODSTR.Product PRODSTR.Str_No SKIP
                    LL_ShortPerDays "#Days:" LI_NbrDays LD_PeriodRatio. */
         END.
      END.
      IF PRODUCT.WholePeriod AND
         PRODUCT.Category <> "M" THEN DO:
         LD_PeriodRatio = (LD_FPremTo - LD_FPremFrom) / (POLCOM.Expiry - POLCOM.Inception).
         IF LD_FPremFrom = LD_OldExpiry THEN LD_PeriodRatio = 1.
      END.
      IF PRODUCT.ALProduct AND NOT LL_Amendment THEN DO:
         ASSIGN LD_PeriodRatio = 1
                LD_NetFirst = POLCOM.NetFirst.
      END.
      ELSE DO:
         IF LOOKUP("NO-PP", PRODUCT.ProductScope) > 0 THEN DO: 
            IF POLCOM.EXPIRY = LD_NewExpiry THEN ASSIGN LD_NetFirst   = LD_NetFrq
                                                        LD_grossfirst = LD_grossfrq.
            ELSE ASSIGN LD_NetFirst   = ROUND((LD_NetFrq * LD_PeriodRatio) , LI_CurDec)
                        .
         END.
         ELSE DO:
              ASSIGN LD_NetFirst   = ROUND((LD_NetFrq * LD_PeriodRatio) , LI_CurDec)
                   .
         END.
         IF LI_RoundUp > 0 THEN RUN lib\RoundUp.p (LI_RoundUp, INPUT-OUTPUT LD_grossfirst).
      END.

      /* MESSAGE "#Days:" LI_NbrDays SKIP
              "Ratio:" LD_Ratio SKIP "PeriodRatio:" LD_PeriodRatio. */
      /* Open Issue! Rounding if necessary must cater for LBP to be rounded to 1 LBP */
      ASSIGN LD_NetLC    = ROUND((LD_NetFirst * LD_CYRate) + LD_RoundUp , LI_LCDec).
      /* MESSAGE "#Days:" LI_NbrDays SKIP "PerRatio:" LD_PeriodRatio SKIP "Frq-NET:" LD_NetFrq SKIP "1st-Net:" LD_NetFirst. */
   END.
   ELSE DO:
      ASSIGN LD_NetFirst = (IF PRODUCT.ALProduct THEN POLCOM.NetFirst ELSE LD_NetFrq)
             LD_NetLC    = ROUND((LD_NetFirst * LD_CYRate) + LD_RoundUp , LI_LCDec).
             LD_grossfirst = LD_grossfrq.
   END.
   IF NOT LL_OldSystem AND (LL_Amendment OR LL_OCAmendment AND
      NOT (LL_Renewal AND PRODUCT.Long_Term)) THEN DO:
      IF P_Action <> "View" THEN DO:
         IF GC_CoDir = "MedGulf" AND
            PRODUCT.Category = "H" THEN DO:
            RUN insur\EndPrem.p (BUFFER POLCOM, BUFFER PRODUCT, OUTPUT LD_EndPrem, OUTPUT LD_Issued).
            ASSIGN LD_NetFirst = LD_NetFirst + LD_EndPrem.
         END.
         ELSE DO:

            RUN insur\EndPrem.p (BUFFER POLCOM, BUFFER PRODUCT, OUTPUT LD_EndPrem, OUTPUT LD_Issued).
            /* MESSAGE "NetFirst:" LD_NetFirst SKIP "End.Prm:" LD_EndPrem SKIP "Issued:" LD_Issued. */
            ASSIGN LD_NetFirst = LD_NetFirst + LD_EndPrem.

         END.
         IF GC_CoDir <> "Nisr" THEN DO:
            LD_NetFirst = (IF LD_NetFirst < 0 AND ABSOLUTE(LD_NetFirst) < 1 THEN 0 ELSE LD_NetFirst).
         END.
         IF LD_NewPrem <> 0 THEN ASSIGN LD_NetFirst = LD_NewPrem.
         ASSIGN LD_NetLC    = ROUND((LD_NetFirst * LD_CYRate) + LD_RoundUp , LI_LCDec)
                POLCOM.EndPrem = TRIM(STRING(LD_NetFirst, "->>>>>>>>>>>9.99<")) + 
                                 "," + STRING(LD_Issued,"99/99/9999").
         /* MESSAGE "S-EndPrem:" POLCOM.EndPrem. */
      END.
      ELSE DO:
         ASSIGN LD_NetFirst = DECIMAL(ENTRY(1,POLCOM.EndPrem))
                LD_NetLC    = ROUND((LD_NetFirst * LD_CYRate) + LD_RoundUp , LI_LCDec).
      END.
   END.
   ELSE DO:
      IF P_Action <> "View" THEN ASSIGN POLCOM.EndPrem = "".
   END.
   IF LL_OldSystem AND
      LD_NewPrem <> 0 THEN ASSIGN LD_NetFirst = LD_NewPrem.
   IF LL_StpExempt AND LL_FxdStpExempt THEN 
      ASSIGN LD_FixedFirst = 0 LD_FixedLC = 0.
   ELSE
      ASSIGN LD_FixedFirst = POLCOM.Fixed_Stamps
             LD_FixedLC    = POLCOM.Nbr_Copies * LD_1CopyLC.
   IF POLCOM.Src_of_Bus = "0" THEN
      ASSIGN LD_ChargesFirst = ROUND(LD_NetFirst * POLCOM.ChargesPct / 100, LI_CurDec)
             LD_CostFirst    = POLCOM.Policy_Cost
             LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_CYRate) + LD_RoundUp , LI_LCDec)
             LD_CostLC       = ROUND((LD_CostFirst    * LD_CYRate) + LD_RoundUp , LI_LCDec).
   ELSE
      ASSIGN LD_ChargesFirst = 0 LD_CostFirst = 0 LD_ChargesLC = 0 LD_CostLC = 0.


   /*** GRPMBSI Implementation For Individual Medical Products ***/
   IF PRODUCT.Category = "H" AND P_Action <> "View" AND NOT PRODUCT.Group_Pol THEN DO:

       LI_PrevpolSerno = 0.
       FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                          AND B-POLCOM.Product   = POLCOM.Product
                          AND B-POLCOM.Policy_no = POLCOM.Policy_no 
                          AND B-POLCOM.Und_Yr    = POLCOM.Und_Yr 
                          AND B-POLCOM.Inception = POLCOM.Inception NO-LOCK NO-ERROR.
        IF AVAIL B-POLCOM THEN DO:
            LI_PrevPolSerno = B-POLCOM.Pol_Serno.
        END.

       IF SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),3,2) = "00" OR CAN-FIND(FIRST GRPMBSI WHERE GRPMBSI.Grp_SerNo  = LI_PrevPolSerNo NO-LOCK) 
           OR (POLCOM.product = "MDI" AND POLCOM.Str_No = 8) THEN DO: 
           ASSIGN
               LC_Program = "Insur\CreateIndCover.p"
               LC_Program = GetProgram(LC_Program, GL_Develop).
           RUN VALUE(LC_Program)(POLCOM.Product, POLCOM.Pol_SerNo, LD_Issued, POLCOM.Acc_PIN, LD_Ratio,
                                   LD_StpRate, LD_TaxRate, LI_RoundUp, LI_StpFrq, LI_TaxFrq).
       END.
       /*LN_CvrNetPrem = 0.
       FOR EACH GRPMBSI WHERE GRPMBSI.Grp_SerNo = POLCOM.Pol_SerNo NO-LOCK:
           LN_CvrNetPrem = LN_CvrNetPrem + GRPMBSI.BNFPrem.
       END.
       
       IF LD_NetFirst <> LN_CvrNetPrem THEN DO:

           LN_Difference = LD_NetFirst - LN_CvrNetPrem.
           FIND FIRST GRPMBSI WHERE GRPMBSI.Grp_SerNo = POLCOM.Pol_SerNo 
                                AND GRPMBSI.BNFprem <> 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF AVAIL GRPMBSI THEN DO:
               GRPMBSI.BNFPrem   = GRPMBSI.BNFPrem   + LN_Difference.

               IF GRPMBSI.BNFPrem < 0 THEN DO:
                   ASSIGN 
                       LC_NegProg = "lib\NegPrem.p"
                       LC_NegProg = GetProgram(LC_NegProg, GL_Develop).
                   
                   IF lookup("medic", PRODUCT.ProductScope) > 0 THEN
                       ASSIGN 
                       LD_StpRate = 0
                       LD_TaxRate = 0
                       LI_RoundUp = 1.
                   
                   RUN VALUE(LC_NegProg) (POLCOM.Src_of_Bus, POLCOM.Cur_Code, GRPMBSI.BNFPrem, 
                             INPUT-OUTPUT LD_Charges, 0, 
                             INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp,
                             TODAY,                 /* POLCOM.EndInception, Wrong */
                             LD_Issued,             /* Date of Cancelled Premium */
                             LI_StpFrq,             /* Stamps Declaration Frq */
                             LI_TaxFrq,             /* Tax    Declaration Frq */
                             OUTPUT  LD_Stamps, OUTPUT  LD_Tax,
                             OUTPUT  LD_StpCost, OUTPUT LD_TaxCost, OUTPUT GRPMBSI.BNFGrossPrem).
                

                /* Since Cost is on Policy Level and not Cover
                ASSIGN 
                    LN_Stamps = LN_Stamps + LN_StpCost
                    LN_Tax    = LN_Tax    + LN_TaxCost.*/

               END.
               ELSE DO:
                   ASSIGN 
                       LC_StpSrc     = ""
                       LD_StpTaxable = 0.
                   
                   IF {&YRLY-PRPSTP} THEN do:
                       ASSIGN 
                           LD_StpTaxable = GRPMBSI.BNFPrem 
                           LC_StpSrc = "|" + STRING(LD_StpTaxable).
                   END.
                   
                   ASSIGN
                       LC_Program = "lib\Premium.p"
                       LC_Program = GetProgram(LC_Program, GL_Develop)
                       LD_Charges = GRPMBSI.BNFPrem * POLCOM.ChargesPct / 100.
                   
                   RUN VALUE(LC_Program) (POLCOM.Src_of_Bus + LC_StpSrc, POLCOM.Cur_Code, GRPMBSI.BNFPrem, 
                             INPUT-OUTPUT LD_Charges, 0, 
                             LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp,
                             OUTPUT  LD_Stamps, OUTPUT  LD_Tax, OUTPUT  GRPMBSI.BNFGrossPrem).


                   /*GRPMBSI.BNFTax    = GRPMBSI.BNFTax    + LN_Difference * (LD_TaxRate / 100)
                   GRPMBSI.BNFStamps = GRPMBSI.BNFStamps + LN_Difference * (LD_StpRate / 100)
                   GRPMBSI.GrossPrem = GRPMBSI.GrossPrem + */
               END.
               ASSIGN
                   GRPMBSI.BNFCharges    = LD_Charges
                   GRPMBSI.BNFTax        = LD_Tax
                   GRPMBSI.BNFStamps     = LD_Stamps.
           END.
       END.
       */
   END.
   
   IF LD_NetFirst < 0 THEN DO:
      ASSIGN LC_NegProg = "lib\NegPrem.p"
             LC_NegProg = GetProgram(LC_NegProg, GL_Develop).
      RUN VALUE(LC_NegProg) (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                             INPUT-OUTPUT LD_ChargesFirst, 
                             LD_CostFirst, INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp,
                             TODAY, /* POLCOM.EndInception, Wrong */
                             LD_Issued,             /* Date of Cancelled Premium */
                             LI_StpFrq,                /* Stamps Declaration Frq */
                             LI_TaxFrq,                /* Tax    Declaration Frq */
                             OUTPUT  LD_StampsFirst, OUTPUT  LD_TaxFirst,
                             OUTPUT  LD_StpCost, OUTPUT LD_TaxCost, OUTPUT LD_TotalFirst).
      IF GC_CoDir = "Nisr" THEN
         ASSIGN LD_TotalFirst  = LD_TotalFirst - LD_StampsFirst
                LD_StampsFirst = 0.
      
      &IF {&GUI-RUN} = "YES" &THEN
       ASSIGN LD_StampsFirst:TOOLTIP = "= " + Trim(String(LD_StampsFirst, "+>>>,>>>,>>>,>>9.99<")) + " " + 
                                       Trim(String(LD_StpCost, "+>>>,>>>,>>>,>>9.99<"))
              LD_TaxFirst:TOOLTIP    = "= " + Trim(String(LD_TaxFirst, "+>>>,>>>,>>>,>>9.99<")) + " " +
                                       Trim(String(LD_TaxCost, "+>>>,>>>,>>>,>>9.99<")).
      &ENDIF
      ASSIGN LD_StampsFirst = LD_StampsFirst + LD_StpCost
             LD_TaxFirst    = LD_TaxFirst    + LD_TaxCost
             LD_ChargesLC   = ROUND((LD_ChargesFirst * LD_CYRate) + LD_RoundUp , LI_LCDec).
      RUN VALUE(LC_NegProg) (POLCOM.Src_of_Bus, "01", LD_NetLC, 
                             INPUT-OUTPUT LD_ChargesLC, 
                             LD_CostLC, INPUT-OUTPUT LD_FixedLC, LD_StpRate, LD_TaxRate, LI_RoundLC,
                             TODAY, /* POLCOM.EndInception, Wrong */
                             LD_Issued, /* Date of Cancelled Premium */
                             LI_StpFrq, /* Stamps Declaration Frq */
                             LI_TaxFrq, /* Tax    Declaration Frq */
                             OUTPUT  LD_StampsLC, OUTPUT LD_TaxLC,
                             OUTPUT  LD_StpCost,  OUTPUT LD_TaxCost, OUTPUT LD_TotalLC).
      IF GC_CoDir = "Nisr" THEN
         ASSIGN LD_TotalLC  = LD_TotalLC - LD_StampsLC
                LD_StampsLC = 0.
      &IF {&GUI-RUN} = "YES" &THEN
       ASSIGN LD_StampsLC:TOOLTIP = "= " + Trim(String(LD_StampsLC, "+>>>,>>>,>>>,>>9.99<")) + " " +
                                    Trim(String(LD_StpCost,  "+>>>,>>>,>>>,>>9.99<"))
              LD_TaxLC:TOOLTIP = "= " + Trim(String(LD_TaxLC,    "+>>>,>>>,>>>,>>9.99<")) + " " +
                                 Trim(String(LD_TaxCost,  "+>>>,>>>,>>>,>>9.99<")).
      &ENDIF
      ASSIGN LD_StampsLC = LD_StampsLC + LD_StpCost
             LD_TaxLC    = LD_TaxLC    + LD_TaxCost.
   END.
   ELSE DO:
      ASSIGN 
          LC_Program = "lib\Premium.p"
          LC_Program = GetProgram(LC_Program, GL_Develop).

      RUN VALUE(LC_Program) (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                             INPUT-OUTPUT LD_ChargesFirst, 
                             LD_CostFirst, LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp,
                             OUTPUT  LD_StampsFirst, OUTPUT  LD_TaxFirst, OUTPUT  LD_TotalFirst).
      IF POLCOM.Cur_Code = "01" THEN DO:
         ASSIGN LD_NetLC      = LD_NetFirst
                LD_ChargesLC  = LD_ChargesFirst
                LD_CostLC     = LD_CostFirst
                LD_FixedLC    = LD_FixedFirst
                LD_StampsLC   = LD_StampsFirst
                LD_TaxLC      = LD_TaxFirst
                LD_TotalLC    = LD_TotalFirst.
      END.
      ELSE DO:
          ASSIGN LD_ChargesLC = ROUND((LD_ChargesFirst * LD_CYRate) + LD_RoundUp , LI_LCDec).
          RUN VALUE(LC_Program) (POLCOM.Src_of_Bus, "01", LD_NetLC, 
                                 INPUT-OUTPUT LD_ChargesLC, 
                                 LD_CostLC, LD_FixedLC, LD_StpRate, LD_TaxRate, LI_RoundLC,
                                 OUTPUT  LD_StampsLC, OUTPUT  LD_TaxLC, OUTPUT  LD_TotalLC).
      END.
      &IF {&GUI-RUN} = "YES" &THEN
       ASSIGN LD_StampsFirst:TOOLTIP = "" LD_TaxFirst:TOOLTIP = "" LD_StampsLC:TOOLTIP = "" LD_TaxLC:TOOLTIP = "".
      &ENDIF
   END.
   IF P_Action <> "View" THEN DO:
      IF PRODUCT.WholePeriod OR  /* Compute Period NET Premium */
         (PRODUCT.Long_Term AND
          POLCOM.Pay_Frq <> "S" AND
          (POLCOM.Expiry - POLCOM.Inception) >= 365 AND
          DAY(POLCOM.Inception) = DAY(POLCOM.Expiry) AND
          MONTH(POLCOM.Inception) = MONTH(POLCOM.Expiry) ) THEN DO:
          LD_Ratio = 1.
      END.
      ELSE DO:
         LI_Work = POLCOM.Expiry - POLCOM.Inception.
         IF LI_Work < 365 AND NOT LL_Amendment AND
            INDEX("YS", POLCOM.Pay_Frq) > 0 THEN DO:
            /* RUN lib\ShortPer.p (POLCOM.Product, POLCOM.Str_No, no, INPUT-OUTPUT LI_Work).
            LD_Ratio = LI_Work / 365. */
            LI_NbrDays = LI_Work.
            RUN lib\ShortPer.p (PRODSTR.Product, PRODSTR.Str_No, no, INPUT-OUTPUT LI_NbrDays).
            IF LL_ShortPerDays 
               THEN LD_Ratio = LI_NbrDays / 365.  /* LI_Days Nabil 27/4/2000 */
               ELSE LD_Ratio = LI_NbrDays / 100.
         END.
         ELSE DO:
            LD_Date = (IF PRODUCT.Long_Term THEN POLCOM.Next_Premium ELSE POLCOM.Expiry).
            RUN lib\DatRatio.p (POLCOM.Inception, LD_Date, OUTPUT LD_Ratio).
         END.
      END.
      
      IF LOOKUP("NO-PP", PRODUCT.ProductScope) > 0 THEN DO: 
          IF POLCOM.EXPIRY = LD_NewExpiry 
              THEN ASSIGN POLCOM.Net_Period = POLCOM.Net_Premium.
              ELSE ASSIGN POLCOM.Net_Period = ROUND((POLCOM.Net_Premium * LD_Ratio), li_curdec).      
      END.
      ELSE DO:
         ASSIGN POLCOM.Net_Period = ROUND((POLCOM.Net_Premium * LD_Ratio), LI_CurDec).
      END.

      ASSIGN POLCOM.Net_Frq    = LD_NetFrq
             POLCOM.NetFirst   = LD_NetFirst.
      /* MESSAGE "Net:" POLCOM.Net_Premium "x" LD_Ratio "=" POLCOM.Net_Period SKIP
              "1st Net:" POLCOM.NetFirst "NetFrq:" POLCOM.Net_Frq. */
      &IF {&GUI-RUN} = "YES" &THEN
       ASSIGN LL_ApplyStrategy = no 
              LL_ApplyStrategy:SCREEN-VALUE = "no".
      &ENDIF
   END.

   RUN ComputeDiscount.
   IF P_Action <> "View" AND
      LL_Proposal THEN DO:
      RUN SaveFirstPremium.
   END.
END.
RETURN "".
