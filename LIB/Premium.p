/*  File: lib\Premium.p
 Purpose: Compute Stamps, Taxes and Total Premium
    NOTE: JORDANIAN & LEBANESE LAWS
*/
DEF INPUT  PARAMETER PC_Source   LIKE SUBFYL.Src_of_Bus   NO-UNDO.
DEF INPUT  PARAMETER PC_Cur      LIKE CURRENCY.Cur_Code   NO-UNDO.
DEF INPUT  PARAMETER PD_Net      LIKE SUBFYL.LC_Net       NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Charges LIKE SUBFYL.LC_Charges NO-UNDO.
DEF INPUT  PARAMETER PD_Cost     LIKE SUBFYL.LC_Cost      NO-UNDO.
DEF INPUT  PARAMETER PD_Fixed    LIKE SUBFYL.LC_Fixed     NO-UNDO.
DEF INPUT  PARAMETER PD_StpRate  AS DECIMAL               NO-UNDO.
DEF INPUT  PARAMETER PD_TaxRate  AS DECIMAL               NO-UNDO.
DEF INPUT  PARAMETER PI_RoundUp  AS INTEGER               NO-UNDO.
DEF OUTPUT PARAMETER PD_Stamps   LIKE SUBFYL.LC_Stamps    NO-UNDO.
DEF OUTPUT PARAMETER PD_Tax      LIKE SUBFYL.LC_Tax       NO-UNDO.
DEF OUTPUT PARAMETER PD_Total    LIKE SUBFYL.LC_Total     NO-UNDO.

DEF SHARED VAR GC_CoDir          AS CHAR                  NO-UNDO.

DEF VAR LD_Taxable      AS DEC   NO-UNDO.
DEF VAR LD_SalesTax     AS DEC   NO-UNDO.   /* Used for Nisr Only */
DEF VAR LD_IRCFees      AS DEC   NO-UNDO.   /* Used for Nisr Only */
DEF VAR dIRCRate        AS DEC   NO-UNDO.   /* Used for Nisr Only */
DEF VAR LD_Rounded      AS DEC   NO-UNDO.
DEF VAR LD_Diff         AS DEC   NO-UNDO.
DEF VAR LD_Chg          AS DEC   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LD_MinTaxable   AS DEC   NO-UNDO.
DEF VAR LD_MinStamps    AS DEC   NO-UNDO.
DEF VAR LD_CYRate       AS DEC   NO-UNDO.

DEF VAR dLEBRoundStp    AS INT   NO-UNDO.
DEF VAR dLEBRoundTax    AS INT   NO-UNDO.

IF PC_Source = "1" THEN DO:   /* Accepted Business */
   ASSIGN PD_Stamps  = 0
          PD_Charges = 0
          PD_Tax     = 0
          PD_Total   = PD_Net + PD_Fixed.
   RETURN "".
END.
/* Direct Business */
CASE GC_CoDir:
     WHEN "NISR" THEN DO:   /* APPLY JORDANIAN LAW */
        RUN lib\GetParam.p ("_SYSTEM.INI", "IRC-FEES", OUTPUT LC_Work).
        IF RETURN-VALUE <> "" THEN RETURN "ERROR".
        ASSIGN dIRCRate = DECIMAL(LC_Work)
               LD_Taxable  = PD_Net + PD_Charges + PD_Cost
               LD_SalesTax = PD_Net + PD_Charges + PD_Cost 
               LD_MinTaxable = 50
               LD_MinStamps  = .50.
        IF PC_Cur = "01" THEN DO:
           ASSIGN PD_Stamps = ROUND((LD_Taxable * PD_StpRate / 100), 3)
                  PD_Tax    = ROUND((LD_SalesTax * PD_TaxRate / 100), 3)
                  LD_IRCFees = ROUND(PD_Net * dIRCRate / 1000, 3).
        END.
        ELSE DO:
           RUN lib\GetCYRat.p (TODAY, PC_Cur, OUTPUT LD_CYRate).
           ASSIGN PD_Stamps = ROUND((LD_Taxable  * PD_StpRate / 100), 2)
                  PD_Tax    = ROUND((LD_SalesTax * PD_TaxRate / 100), 2)
                  LD_IRCFees = ROUND(PD_Net * dIRCRate / 1000, 2)
                  LD_MinTaxable = ROUND(LD_MinTaxable / LD_CYRate, 2)
                  LD_MinStamps  = ROUND(LD_MinStamps  / LD_CYRate, 2).
        END.
        IF LD_Taxable < LD_MinTaxable THEN DO:
           IF PD_StpRate > 0 THEN
              PD_Stamps = (IF LD_Taxable = 0 THEN 0 ELSE LD_MinStamps).
           ELSE
              PD_Stamps = 0.
        END.
        ELSE DO:
           RUN lib\RoundUp.p (1, INPUT-OUTPUT PD_Stamps).
        END.
        ASSIGN PD_Stamps = PD_Stamps + LD_IRCFees.
        
        ASSIGN PD_Total = PD_Net + PD_Fixed + PD_Stamps + PD_Tax + PD_Charges + PD_Cost.
         /*MESSAGE "Stp%" PD_StpRate "Tax%" PD_TaxRate SKIP(1)
                PD_Total "=" LD_Taxable "+" PD_Fixed "+" PD_Stamps "+" PD_Tax "+" PD_Charges "+" PD_Cost. */
        IF PI_RoundUp > 0 THEN DO:
           LD_Rounded = PD_Total.
           RUN lib\RoundUp.p (PI_RoundUp, INPUT-OUTPUT LD_Rounded).

           LD_Diff = LD_Rounded - PD_Total.
           IF LD_Diff > 0 THEN DO:
              ASSIGN PD_Total   = LD_Rounded 
                     LD_Chg     = LD_Diff / (1 + (PD_TaxRate / 100))
                     PD_Charges = PD_Charges + LD_Chg.
              IF PC_Cur = "01" THEN
                 ASSIGN PD_Tax  = ROUND(PD_Tax + (LD_Chg * PD_TaxRate / 100),3).
              ELSE
                 ASSIGN PD_Tax  = ROUND(PD_Tax + (LD_Chg * PD_TaxRate / 100),3).
              ASSIGN PD_Charges = PD_Total - 
                                 (PD_Net + PD_Cost + PD_Fixed + PD_Stamps + PD_Tax).
              /*MESSAGE "Diff.: " LD_Diff SKIP
                      "A-Chg: " LD_Chg  SKIP
                      "A-Stp: " PD_Stamps  SKIP
                      "A-IRC: " LD_IRCFees SKIP
                      "A-Tax: " PD_Tax  SKIP
                      "Charges: " PD_Charges.*/
           END.
        END.
         /*MESSAGE PD_Total "=" LD_Taxable "+" PD_Fixed "+" PD_Stamps "+" PD_Tax "+" PD_Charges "+" PD_Cost. */
      END.

    WHEN "MDGSA" THEN DO:   /*APPLY SAUDI ARABIA LAW */
       
       ASSIGN PD_Stamps  = 0
              PD_Tax     = 0.
       
       ASSIGN PD_Total = PD_Net + PD_Fixed + PD_Stamps + PD_Tax + PD_Charges + PD_Cost.
       /* MESSAGE "Stp%" PD_StpRate "Tax%" PD_TaxRate SKIP(1)
               PD_Total "=" LD_Taxable "+" PD_Fixed "+" PD_Stamps "+" PD_Tax "+" PD_Charges "+" PD_Cost. */
       IF PI_RoundUp > 0 THEN DO:
          LD_Rounded = PD_Total.
          RUN lib\RoundUp.p (PI_RoundUp, INPUT-OUTPUT LD_Rounded).

          LD_Diff = LD_Rounded - PD_Total.
          IF LD_Diff > 0 THEN DO:
             ASSIGN PD_Total   = LD_Rounded 
                    LD_Chg     = LD_Diff / (1 + (PD_TaxRate / 100))
                    PD_Charges = PD_Charges + LD_Chg.
             IF PC_Cur = "01" THEN
                ASSIGN PD_Tax  = ROUND(PD_Tax + (LD_Chg * PD_TaxRate / 100),2).
             ELSE
                ASSIGN PD_Tax  = ROUND(PD_Tax + (LD_Chg * PD_TaxRate / 100),2).
             ASSIGN PD_Charges = PD_Total - 
                                (PD_Net + PD_Cost + PD_Fixed + PD_Stamps + PD_Tax).
             /*MESSAGE "Diff.: " LD_Diff SKIP
                     "A-Chg: " LD_Chg  SKIP
                     "A-Stp: " PD_Stamps  SKIP
                     "A-IRC: " LD_IRCFees SKIP
                     "A-Tax: " PD_Tax  SKIP
                     "Charges: " PD_Charges.*/
          END.
       END.
       /* MESSAGE PD_Total "=" LD_Taxable "+" PD_Fixed "+" PD_Stamps "+" PD_Tax "+" PD_Charges "+" PD_Cost. */
     END.

     OTHERWISE DO:          /* APPLY LEBANESE LAW */
        ASSIGN LD_Taxable = PD_Net + PD_Charges + PD_Cost.
        IF PC_Cur = "01" THEN DO:
           RUN lib\GetParam.p ("_SYSTEM.INI", "ROUND-STAMPS-LC", OUTPUT LC_Work).
           dLEBRoundStp = (IF RETURN-VALUE <> "" THEN 0 ELSE INTEGER(LC_Work)).
           RUN lib\GetParam.p ("_SYSTEM.INI", "ROUND-TAX-LC",   OUTPUT LC_Work).
           dLEBRoundTax = (IF RETURN-VALUE <> "" THEN 0 ELSE INTEGER(LC_Work)).
           ASSIGN PD_Stamps = ROUND((LD_Taxable * PD_StpRate / 100) + .49, 0)
                  PD_Tax    = ROUND((LD_Taxable * PD_TaxRate / 100) + .49, 0).
           IF dLEBRoundStp > 0 AND PD_Stamps <> 0 THEN
              RUN lib\RoundUp.p (dLEBRoundStp, INPUT-OUTPUT PD_Stamps).
           IF dLEBRoundTax > 0 AND PD_Tax <> 0 THEN
              RUN lib\RoundUp.p (dLEBRoundTax, INPUT-OUTPUT PD_Tax).
        END.
        ELSE DO:
           ASSIGN PD_Stamps = ROUND(LD_Taxable * PD_StpRate / 100, 2)
                  PD_Tax    = ROUND(LD_Taxable * PD_TaxRate / 100, 2).      
        END.
        ASSIGN PD_Total = LD_Taxable + PD_Fixed + PD_Stamps + PD_Tax.
        IF PI_RoundUp > 0 THEN DO:
           LD_Rounded = PD_Total.
           RUN lib\RoundUp.p (PI_RoundUp, INPUT-OUTPUT LD_Rounded).
           LD_Diff = LD_Rounded - PD_Total.
           IF LD_Diff > 0 THEN DO:
              ASSIGN PD_Total   = LD_Rounded 
                     LD_Chg     = LD_Diff / (1 + (PD_StpRate / 100) + (PD_TaxRate / 100))
                     PD_Charges = PD_Charges + LD_Chg.
              IF PC_Cur = "01" THEN DO:
                 ASSIGN PD_Stamps = ROUND(PD_Stamps + (LD_Chg * PD_StpRate / 100) + .49,0)
                        PD_Tax    = ROUND(PD_Tax    + (LD_Chg * PD_TaxRate / 100) + .49,0).
                 IF dLEBRoundStp > 0 AND PD_Stamps <> 0 THEN
                    RUN lib\RoundUp.p (dLEBRoundStp, INPUT-OUTPUT PD_Stamps).
                 IF dLEBRoundTax > 0 AND PD_Tax <> 0 THEN
                    RUN lib\RoundUp.p (dLEBRoundTax, INPUT-OUTPUT PD_Tax).
              END.
              ELSE DO:
                 ASSIGN PD_Stamps = ROUND(PD_Stamps + (LD_Chg * PD_StpRate / 100),2)
                        PD_Tax    = ROUND(PD_Tax    + (LD_Chg * PD_TaxRate / 100),2).
              END.
              ASSIGN PD_Charges = PD_Total - 
                                 (PD_Net + PD_Cost + PD_Fixed + PD_Stamps + PD_Tax).
           END.
        END.
      
     /*MESSAGE PD_Total "=" PD_Net "+" PD_Fixed "+" PD_Stamps "+" PD_Tax "+" PD_Charges "+" PD_Cost. */
     END.
END CASE.

RETURN "".

/* EOF lib\Premium.p */
