/*  File: lib\NegPrem.p
 Purpose: Compute Stamps, Taxes and Total Premium For Negative Net Premiums
*/
{incl\sysvar.i}
{incl\GetProg.i}

DEF INPUT  PARAMETER PC_Source   LIKE SUBFYL.Src_of_Bus   NO-UNDO.
DEF INPUT  PARAMETER PC_Cur      LIKE CURRENCY.Cur_Code   NO-UNDO.
DEF INPUT  PARAMETER PD_Net      LIKE SUBFYL.LC_Net       NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Charges LIKE SUBFYL.LC_Charges NO-UNDO.
DEF INPUT  PARAMETER PD_Cost     LIKE SUBFYL.LC_Cost      NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Fixed    LIKE SUBFYL.LC_Fixed     NO-UNDO.
DEF INPUT  PARAMETER PD_StpRate  AS DECIMAL               NO-UNDO.
DEF INPUT  PARAMETER PD_TaxRate  AS DECIMAL               NO-UNDO.
DEF INPUT  PARAMETER PI_RoundUp  AS INTEGER               NO-UNDO.
DEF INPUT  PARAMETER PD_Issued   AS DATE                  NO-UNDO.
DEF INPUT  PARAMETER PD_CnclDate AS DATE                  NO-UNDO.
DEF INPUT  PARAMETER PI_StpFrq   AS INT                   NO-UNDO.
DEF INPUT  PARAMETER PI_TaxFrq   AS INT                   NO-UNDO.
DEF OUTPUT PARAMETER PD_Stamps   LIKE SUBFYL.LC_Stamps    NO-UNDO.
DEF OUTPUT PARAMETER PD_Tax      LIKE SUBFYL.LC_Tax       NO-UNDO.
DEF OUTPUT PARAMETER PD_StpCost  LIKE SUBFYL.LC_Stamps    NO-UNDO.
DEF OUTPUT PARAMETER PD_TaxCost  LIKE SUBFYL.LC_Tax       NO-UNDO.
DEF OUTPUT PARAMETER PD_Total    LIKE SUBFYL.LC_Total     NO-UNDO.

DEF VAR LD_Taxable AS DEC  NO-UNDO.
DEF VAR LD_SalesTax     AS DEC   NO-UNDO.   /* Used for Nisr Only */
DEF VAR LD_Rounded AS DEC  NO-UNDO.
DEF VAR LD_Diff    AS DEC  NO-UNDO.
DEF VAR LD_Chg     AS DEC  NO-UNDO.
DEF VAR LL_Refund  AS LOG  NO-UNDO.
DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR LD_MinTaxable   AS DEC   NO-UNDO.
DEF VAR LD_MinStamps    AS DEC   NO-UNDO.
DEF VAR LD_CYRate       AS DEC   NO-UNDO.
DEF VAR LL_RoundFixed   AS LOG   NO-UNDO.
 DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR dLEBRoundStp    AS INT   NO-UNDO.
DEF VAR dLEBRoundTax    AS INT   NO-UNDO.

IF PC_Source = "1" THEN DO:   /* Accepted Business */
   ASSIGN PD_Stamps  = 0 PD_StpCost = 0 
          PD_Charges = 0 
          PD_Tax     = 0 PD_TaxCost = 0
          PD_Total   = PD_Net + PD_Fixed.
   RETURN "".
END.
/* Direct Business */
CASE GC_CoDir:
     WHEN "NISR" THEN DO:   /* APPLY JORDANIAN LAW */
          /* Date: 23/6/2001   IRC Fees of 7.5 /mil 
             Mr. Sabella decided not to Refund the IRC Fee to the Client
             therefore it does not affect the Refund Premium 
          */
          ASSIGN LD_Taxable  = PD_Net + PD_Charges + PD_Cost
                 LD_SalesTax = PD_Net + PD_Charges + PD_Cost
                 LD_MinTaxable = 50
                 LD_MinStamps  = .50
                 LL_RoundFixed = no.
          IF PC_Cur = "01" THEN DO:
             ASSIGN PD_Stamps  = 0 * ROUND((LD_Taxable * PD_StpRate / 100), 3)
                    PD_StpCost = 0   /* Needs to be confirmed */
                    PD_Tax     = ROUND((LD_SalesTax * PD_TaxRate / 100), 3)
                    PD_TaxCost = 0.  /* Needs to be confirmed */
          END.
          ELSE DO:
             RUN lib\GetCYRat.p (TODAY, PC_Cur, OUTPUT LD_CYRate).
             ASSIGN PD_Stamps  = 0 * ROUND(LD_Taxable * PD_StpRate / 100, 2)
                    PD_StpCost = 0
                    PD_Tax     = ROUND(LD_SalesTax * PD_TaxRate / 100, 2)
                    PD_TaxCost = 0
                    LD_MinTaxable = ROUND(LD_MinTaxable / LD_CYRate, 2)
                    LD_MinStamps  = ROUND(LD_MinStamps  / LD_CYRate, 2).
          END.
          IF ABSOLUTE(LD_Taxable) < LD_MinTaxable THEN DO:
             IF PD_StpRate > 0 THEN
                PD_Stamps = 0 * (IF LD_Taxable = 0 THEN 0 ELSE - LD_MinStamps).
             ELSE
                PD_Stamps = 0.
          END.
          ELSE DO:
             
IF PD_Stamps < 0 THEN DO:                 LD_Diff = ABSOLUTE(PD_Stamps).
                RUN lib\RoundUp.p (1, INPUT-OUTPUT LD_Diff).
                PD_Stamps = - LD_Diff.
             END.
             ELSE DO:
                RUN lib\RoundUp.p (1, INPUT-OUTPUT PD_Stamps).
             END.
          END.
      END.
     OTHERWISE DO:          /* APPLY LEBANESE LAW */
          ASSIGN LD_Taxable = PD_Net + PD_Charges
                 LL_RoundFixed = yes.
          IF PC_Cur = "01" THEN DO:
             RUN lib\GetParam.p ("_SYSTEM.INI", "ROUND-STAMPS-LC", OUTPUT LC_Work).
             dLEBRoundStp = (IF RETURN-VALUE <> "" THEN 0 ELSE INTEGER(LC_Work)).
             RUN lib\GetParam.p ("_SYSTEM.INI", "ROUND-TAX-LC",   OUTPUT LC_Work).
             dLEBRoundTax = (IF RETURN-VALUE <> "" THEN 0 ELSE INTEGER(LC_Work)).
             ASSIGN PD_Stamps  = ROUND((LD_Taxable * PD_StpRate / 100) + .49, 0)
                    PD_StpCost = ROUND((PD_Cost    * PD_StpRate / 100) + .49, 0)
                    PD_Tax     = ROUND((LD_Taxable * PD_TaxRate / 100) + .49, 0)
                    PD_TaxCost = ROUND((PD_Cost    * PD_TaxRate / 100) + .49, 0).
             /* MESSAGE "Before Rounding..." SKIP(1)
                     "P/Stamps:" PD_Stamps  "Stp/Cost:" PD_StpCost SKIP(1)
                     "M/Tax:" PD_Tax   "Tax/Cost:" PD_TaxCost. */
             IF dLEBRoundStp > 0 THEN DO: 
                IF PD_Stamps <> 0 THEN
                   RUN lib\RoundUp.p (dLEBRoundStp, INPUT-OUTPUT PD_Stamps).
                IF PD_StpCost <> 0 THEN
                   RUN lib\RoundUp.p (dLEBRoundStp, INPUT-OUTPUT PD_StpCost).
             END.
             IF dLEBRoundStp > 0 THEN DO:
                IF PD_Tax <> 0 THEN
                   RUN lib\RoundUp.p (dLEBRoundTax, INPUT-OUTPUT PD_Tax).
                IF PD_TaxCost <> 0 THEN
                   RUN lib\RoundUp.p (dLEBRoundTax, INPUT-OUTPUT PD_TaxCost).
             END. 
             /* MESSAGE "Round to:" dLEBRoundStp SKIP
                     "P/Stamps:" PD_Stamps  "Stp/Cost:" PD_StpCost SKIP(1)
                     "Round to:" dLEBRoundTax SKIP
                     "M/Tax:" PD_Tax   "Tax/Cost:" PD_TaxCost. */
          END.
          ELSE DO:
             ASSIGN PD_Stamps  = ROUND(LD_Taxable * PD_StpRate / 100, 2)
                    PD_StpCost = ROUND(PD_Cost    * PD_StpRate / 100, 2)
                    PD_Tax     = ROUND(LD_Taxable * PD_TaxRate / 100, 2)
                    PD_TaxCost = ROUND(PD_Cost    * PD_TaxRate / 100, 2).
          END.
      END.
END CASE.
/* MESSAGE "C/Y:" PC_Cur SKIP(1)
        "Stamps:" PD_Stamps SKIP
        "Stp/Cost:" PD_StpCost SKIP
        "Tax:" PD_Tax SKIP
        "Tax/Cost:" PD_TaxCost. */
IF GC_CoDir = "Nisr" THEN DO:   /* Stamps are Never Refunded, while */
   /* ASSIGN PD_Stamps = 0      /* Sales Tax is Always Refunded but */
             PD_Tax = 0. */     /* the Calling Program will deal with it */
END.
ELSE DO:
   ASSIGN LC_Program = GetProgram("lib\Refund.p", GL_Develop).
   RUN VALUE(LC_Program) (PD_CnclDate, PD_Issued, PI_StpFrq, OUTPUT LL_Refund).
   /* MESSAGE "Taxable:" LD_Taxable "- Refund Stamps?" LL_Refund SKIP
           " Stamps: x" PD_StpRate "=" PD_Stamps SKIP
           "    Tax: x" PD_TaxRate "=" PD_Tax. */
   IF NOT LL_Refund THEN
      ASSIGN PD_Stamps = 0.
   RUN VALUE(LC_Program) (PD_CnclDate, PD_Issued, PI_TaxFrq, OUTPUT LL_Refund).
   /* MESSAGE "Taxable:" LD_Taxable "- Refund Tax?" LL_Refund SKIP
           " Stamps: x" PD_StpRate "=" PD_Stamps SKIP
           "    Tax: x" PD_TaxRate "=" PD_Tax. */
   IF NOT LL_Refund THEN
      ASSIGN PD_Tax = 0.
END.

CASE GC_CoDir:
     WHEN "NISR" THEN DO:   /* APPLY JORDANIAN LAW */
          ASSIGN PD_Total = PD_Net + PD_Charges + PD_Cost 
                                   + PD_Fixed + PD_Stamps + PD_Tax
                                   + PD_StpCost + PD_TaxCost.
      END.
     OTHERWISE DO:          /* APPLY LEBANESE LAW */
          ASSIGN PD_Total = LD_Taxable + PD_Fixed + PD_Stamps + PD_Tax
                                       + PD_Cost  + PD_StpCost + PD_TaxCost.
      END.
END CASE.

IF LL_RoundFixed AND
   PC_Cur > "01" AND 
   PD_Fixed > 0  AND
   PI_RoundUp > 0 THEN DO:
   ASSIGN LD_Rounded = TRUNCATE(PD_Total,0)
          LD_Diff = ABSOLUTE(PD_Total) - ABSOLUTE(LD_Rounded).
   /* MESSAGE "Diff.: " LD_Diff SKIP
              "Total: " PD_Total  SKIP
              "Rounded: " LD_Rounded  SKIP
              "Fixed: " PD_Fixed. */

   IF LD_Diff > 0.49 THEN DO:
      ASSIGN PD_Total = LD_Rounded - 1
             PD_Fixed = PD_Fixed - (1 - LD_Diff).
   END.
   ELSE DO:
      ASSIGN PD_Total = LD_Rounded
             PD_Fixed = PD_Fixed + LD_Diff.
   END.
   /* MESSAGE "Diff.: " LD_Diff SKIP
              "Total: " PD_Total  SKIP
              "Rounded: " LD_Rounded  SKIP
              "Fixed: " PD_Fixed. */
END.
RETURN "".

/* EOF lib\NegPremium.p */
