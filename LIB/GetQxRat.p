/* =======================================================================
      FILE: lib\GetQxRate.p
   PURPOSE: Get Age Related Rate (Yearly Tables)
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER PC_QxCode   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_QxTable  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_Age      AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Gender   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_Term     AS INT  NO-UNDO.
DEF OUTPUT PARAMETER PD_Rate     AS DEC  NO-UNDO.

DEF VAR LC_Gender    AS CHAR   NO-UNDO.
DEF VAR LI_Age       AS INT    NO-UNDO.
DEF VAR LI_AgeRec    AS INT    NO-UNDO.
DEF VAR LD_Loading   AS DEC    NO-UNDO.
DEF VAR LC_WORK      AS CHAR   NO-UNDO.
DEF VAR LI_WORK      AS INT    NO-UNDO.

FIND QXTABLE WHERE QXTABLE.QXCode  = PC_QxCode
               AND QXTABLE.QXTable = PC_QxTable NO-LOCK NO-ERROR.
IF NOT AVAILABLE QXTABLE THEN RETURN "ERROR".
ASSIGN LC_Gender  = "M"
       LI_Age     = PI_Age
       LD_Loading = 1.
IF QXTABLE.QXType = "1" THEN DO:
   ASSIGN LI_Age    = PI_Age        /* Yearly Table */
          LI_AgeRec = 0.
   IF PC_Gender = "F" THEN
      IF QXTABLE.QXGender = "1" THEN 
         ASSIGN LC_Gender  = "M"
                LI_AgeRec  = LI_AgeRec + QXTABLE.QXFemaleAge              
                LD_Loading = QXTABLE.QXFemaleLoading.
              /* LD_Loading = 1 / (1 + (1 - QXTABLE.QXFemaleLoading)).    */
                
      ELSE 
         ASSIGN LC_Gender = "F".
END.
ELSE DO:
   ASSIGN LI_Age    = PI_Term       /* Term Table */
          LI_AgeRec = PI_Age.
   IF PC_Gender = "F" THEN
      IF QXTABLE.QXGender = "1" THEN 
         ASSIGN LC_Gender  = "M"
                LI_AgeRec  = LI_AgeRec + QXTABLE.QXFemaleAge
                LD_Loading = QXTABLE.QXFemaleLoading.
      ELSE 
         ASSIGN LC_Gender = "F".
END.

/* if age < Minimum Age then consider Minimum Age */
IF QXTABLE.QXType = "2" AND 
   LI_AgeRec < QXTABLE.QXMinAge THEN
   ASSIGN LI_AgeRec = QXTABLE.QXMinAge.

FIND QXRATES WHERE QXRATES.QX_Code   = PC_QxCode
               AND QXRATES.QX_Table  = PC_QxTable 
               AND QXRATES.QX_Gender = LC_Gender
               AND QXRATES.QX_Age    = LI_AgeRec NO-LOCK NO-ERROR.
IF NOT AVAILABLE QXRATES THEN RETURN "ERROR".
ASSIGN LI_Work = NUM-ENTRIES(QXRATES.QX_Rates).
IF LI_Work = 0 OR LI_Work < LI_Age THEN RETURN "ERROR".
/*
MESSAGE "QxType:"   QXTABLE.QxType
        "QxFemAge:" QXTABLE.QXFemaleAge SKIP
        "QxGender:" QXTABLE.QXGender SKIP
        "Loading:" LD_Loading SKIP(1)
        "Age:" LI_Age SKIP
        "Gender:" PC_Gender SKIP
        "AgeRec:" LI_AgeRec. */
ASSIGN PD_Rate = DECIMAL(ENTRY(LI_Age, QXRATES.QX_Rates)) * LD_Loading.
RETURN "".

/* EOF lib\GetQxRat.p */
