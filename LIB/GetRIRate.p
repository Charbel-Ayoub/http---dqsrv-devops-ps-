/* =======================================================================
      FILE: lib\GetRIRate.p
   PURPOSE: Get RI Rate From R/I QXTable (Sami 03.541958)
    AUTHOR: N. Salloum
     NOTES: For Group Business 
            PC_QxTable = Treaty R/I Path as "_" + Class + Path_Seq.
            PC_Benefit = GRPCVR.GCV_BnfID+GRPCVR.GCV_OptID
            PC_TPDOption = GBOPTION.TPD-Option
            PI_PolAge = RIPATH.Und_Year
            PI_PolTerm = 1
==========================================================================*/
DEF INPUT  PARAMETER PC_QxTable  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Benefit  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_TPDOption AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_PolAge   AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_PolTerm  AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Gender   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_InsAge   AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_OccClass AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PD_SumInsured AS DEC NO-UNDO.

DEF INPUT  PARAMETER PC_SubType  AS CHAR NO-UNDO.  /* Pct, Rate, FlatPremium is Invalid here*/
DEF INPUT  PARAMETER PD_SubRate  AS DEC  NO-UNDO.
DEF INPUT  PARAMETER PD_DutyRate AS DEC  NO-UNDO.
DEF INPUT  PARAMETER PL_SpecialAcceptance AS LOG NO-UNDO.
DEF INPUT  PARAMETER PC_CurCode  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PD_Rate     AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_ComRate  AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PC_Msg      AS CHAR NO-UNDO.

DEF VAR dLoading   AS DEC    NO-UNDO.
DEF VAR dRate      AS DEC    NO-UNDO.
DEF VAR LC_WORK    AS CHAR   NO-UNDO.
DEF VAR LI_WORK    AS INT    NO-UNDO.
DEF VAR cQxTable   AS CHAR   NO-UNDO.
DEF VAR iRIDuty    AS INT    NO-UNDO.
DEF VAR iYear      AS INT    NO-UNDO.
DEF VAR iPolicyAge AS INT    NO-UNDO.
DEF VAR cBnfCode   AS CHAR   NO-UNDO.
DEF VAR cTreatyYear AS CHAR  NO-UNDO.
DEF VAR LL_Group  AS LOG NO-UNDO.

DEF VAR dUSRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dCYRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dSumInsured AS DEC NO-UNDO.

ASSIGN PD_Rate = 0   PD_ComRate = 0  PC_Msg = ""
       iRIDuty = 0.  /* Change it to 1 to Propagate Duty Rate to R/I */

LI_Work = INDEX("ABCD", PC_OccClass).
IF LI_Work = 0 THEN DO:
   LI_Work = INDEX("1234", PC_OccClass).
END.
IF LI_Work = 0 THEN DO:
   PC_Msg = "Invalid O/C Class [" + PC_OccClass + "]".
   RETURN "ERROR".
END.
IF INDEX("MF",PC_Gender) = 0 THEN DO:
   PC_Msg = "Invalid Gender [" + PC_Gender + "]".
   RETURN "ERROR".
END.
IF PC_SubType = "F" THEN DO:
   PC_Msg = "Invalid Substandard Type [" + PC_SubType + "]".
   RETURN "ERROR".
END.

IF PC_QxTable BEGINS "_" THEN DO:   /* Individual Business */
   ASSIGN iYear = 0
          LL_Group = no
          iPolicyAge = PI_PolAge
          cTreatyYear = SUBSTR(PC_QxTable,2)
          cQxTable = PC_QxTable
          cBnfCode = PC_Benefit.

   FIND GTTYRATE WHERE GTTYRATE.GT_Year = iYear
                   AND GTTYRATE.GB_Minor = PC_QxTable
                   AND GTTYRATE.GB_OptID = PC_Benefit NO-LOCK NO-ERROR.
END.
ELSE DO:  /* Group Business */
   ASSIGN iYear = PI_PolAge
          LL_Group = yes
          iPolicyAge = 0
          cTreatyYear = STRING(iYear,"9999")
          cQxTable = SUBSTR(PC_QxTable,2)
          cBnfCode = PC_Benefit.
   FIND GTTYRATE WHERE GTTYRATE.GT_Year = iYear
                   AND GTTYRATE.GB_Minor = ENTRY(1, PC_Benefit, ".")
                   AND GTTYRATE.GB_OptID = ENTRY(2, PC_Benefit, ".") NO-LOCK NO-ERROR.
END.
IF NOT AVAILABLE GTTYRATE THEN DO:
   PC_Msg = cBnfCode + " No TTY Rates for: " + cTreatyYear + " were FOUND!".
   RETURN "ERROR".
END.

/*
MESSAGE GTTYRATE.GB_Minor GTTYRATE.GB_OptID SKIP
        "Age Related:" GTTYRATE.AgeRelated SKIP
        "Death?" GTTYRATE.DeathCover SKIP
        "Risk Based?" GTTYRATE.RiskBased SKIP
        "Risk Type:" GTTYRATE.RiskType SKIP(1)
        "S/Acc:" PL_SpecialAcceptance SKIP
        "Q(x) Table:" cQxTable PC_QxTable.
*/
IF PL_SpecialAcceptance THEN DO:
   PD_ComRate = 0.
   IF GTTYRATE.AgeRelated THEN DO:
      RUN lib\GetQxRat.p  (GTTYRATE.RiskType, cQxTable, PI_InsAge, PC_Gender, 1, OUTPUT dRate).
      IF dRate = 0 THEN DO:
         PC_Msg = "Invalid Q(x) Rate in Table: " + cQxTable + 
                  " for Age: " + TRIM(STRING(PI_InsAge)) + " Gender: " + PC_Gender.
         RETURN "ERROR".
      END.
      PD_Rate = dRate.
   END.
   ELSE DO:
      PD_Rate = -1.  /* Use Same Rate as Client's Rate */
   END.
   IF PD_Rate = 0 THEN DO:
      PC_Msg = "   No R/I Rate is Found for Benefit: " + cBnfCode + " in Treaty: " + cTreatyYear.
      RETURN "ERROR".
   END.
   RUN SetSubstandard.
   /* PC_Msg = "RiskType:" + GTTYRATE.RiskType + " Q(x): " + cQxTable + 
               " Rate/mil: " TRIM(STRING(dRate)). */
   RETURN "".
END.

ASSIGN PD_Rate = GTTYRATE.GB_Rates[LI_Work] 
       PD_ComRate = (IF iPolicyAge = 0 THEN GTTYRATE.RIComPct ELSE GTTYRATE.RIRenComPct).

IF PC_Gender = "F" THEN DO:
   PD_Rate = PD_Rate * GTTYRATE.FemaleLoading.
END.

IF NOT GTTYRATE.RiskBased THEN DO:
   PD_Rate = -1.   /* Indication to Use Same Issued Premium */
END.
ELSE DO:
   IF GTTYRATE.AgeRelated THEN DO:
      ASSIGN dLoading = PD_Rate
             cQxTable = cQxTable + (IF INDEX("24", GTTYRATE.RiskType) = 0 
                                         THEN ""
                                         ELSE ("-" + PC_TPDOption)).
      RUN lib\GetQxRat.p  (GTTYRATE.RiskType, cQxTable, PI_InsAge, PC_Gender, 1, OUTPUT dRate).
      IF dRate = 0 THEN DO:
         IF PL_SpecialAcceptance THEN DO:
            PD_Rate = -1.
         END.
         ELSE DO:
            PC_Msg = "   No R/I Rate was Found for Age: " + TRIM(STRING(PI_InsAge, ">>9")) + " -> " +
                     " in Q(x) Table: " + GTTYRATE.RiskType + "/" + cTreatyYear + " - Benefit: " + cBnfCode.
            /* MESSAGE PC_Msg SKIP
                    GTTYRATE.RiskType cQxTable PI_InsAge PC_Gender "[" PC_TPDOption "]". */
            RETURN "ERROR".
         END.
      END.
      ELSE DO:
         /* Duty Rate is Waived from R/I Cession */
         /* MESSAGE "Qx:" cQxTable SKIP "Age:" PI_InsAge SKIP "Loading:" dLoading SKIP "Rate/mil:" dRate. */
         ASSIGN PD_Rate = dRate * (1 + (dLoading / 100)).
         RUN SetSubstandard.
      END.
   END.
   ELSE DO:
      IF PD_Rate = 0 THEN DO:
         PC_Msg = "   No R/I Rate was Found for Benefit: " + cBnfCode + " in Treaty: " + cTreatyYear.
         RETURN "ERROR".
      END.
      RUN SetSubstandard.
   END.
END. 
IF iPolicyAge = 0 THEN DO:
   IF GTTYRATE.ComTermBased THEN DO:
      PD_ComRate = MINIMUM((GTTYRATE.RIComPct * PI_PolTerm), GTTYRATE.RIMaxCom).
   END.
   ELSE DO:
      PD_ComRate = GTTYRATE.RIComPct.
   END.
END.
ELSE DO:
   PD_ComRate = GTTYRATE.RIRenComPct.
END.

IF PL_SpecialAcceptance THEN RETURN "".
dSumInsured = PD_SumInsured.

IF PC_CurCode <> "02" THEN DO:
   RUN lib\GetCYRat.p (TODAY, "02", OUTPUT dUSRate).
   IF PC_CurCode <> "01" THEN DO:
      RUN lib\GetCYRat.p (TODAY, PC_CurCode, OUTPUT dCYRate).
      dUSRate = dUSRate / dCYRate.
   END.
   dSumInsured = ROUND(PD_SumInsured / dUSRate, 0).
END.

IF dSumInsured > GTTYRATE.MaxSumIns THEN DO:
   PC_Msg = "  Benefit: " + cBnfCode + " Sum Insured: " + TRIM(STRING(PD_SumInsured,">>>>>>>>>>>9")) + 
            " > Maximum Sum Insured: " + TRIM(STRING(GTTYRATE.MaxSumIns, ">>>>>>>>>>>9")).
   RETURN "ERROR".
END.
IF PI_InsAge > GTTYRATE.MaxTermAge THEN DO:
   PC_Msg = "  Benefit: " + cBnfCode + " Insured Age: " + STRING(PI_InsAge,">>9") + " > Maximum Term Age: " +
            STRING(GTTYRATE.MaxTermAge, ">>9").
   RETURN "ERROR".
END.
RETURN "".

PROCEDURE SetSubstandard :
DO:
   CASE PC_SubType:
        WHEN "P" THEN PD_Rate = ROUND(PD_Rate * (1 + (PD_SubRate / 100)), 3).
        WHEN "L" THEN PD_Rate = ROUND(PD_Rate * (1 + (PD_SubRate / 100)), 3).
        WHEN "A" THEN PD_Rate = PD_Rate + PD_SubRate.
        WHEN "R" THEN PD_Rate = PD_Rate + PD_SubRate.
   END CASE.
   PD_Rate = PD_Rate + (iRIDuty * PD_DutyRate).
END.
RETURN "".
END PROCEDURE.
/* EOF lib\GetRIRate.p */
