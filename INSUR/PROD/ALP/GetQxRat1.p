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

/*define shared temp-table t-qxtable no-undo like qxtable.
define shared temp-table t-qxrates no-undo like qxrates.*/

DEFINE BUFFER t-qxtable FOR qxtable.
DEFINE BUFFER t-qxrates FOR qxrates.

FIND t-qxtable WHERE t-qxtable.QXCode  = PC_QxCode
               AND t-qxtable.QXTable = PC_QxTable NO-LOCK NO-ERROR.
IF NOT AVAILABLE t-qxtable THEN RETURN "ERROR".
ASSIGN LC_Gender  = "M"
       LI_Age     = PI_Age
       LD_Loading = 1.
IF t-qxtable.QXType = "1" THEN DO:
   ASSIGN LI_Age    = PI_Age        /* Yearly Table */
          LI_AgeRec = 0.
   IF PC_Gender = "F" THEN
      IF t-qxtable.QXGender = "1" THEN 
         ASSIGN LC_Gender  = "M"
                LI_AgeRec  = LI_AgeRec + t-qxtable.QXFemaleAge              
                LD_Loading = t-qxtable.QXFemaleLoading.
              /* LD_Loading = 1 / (1 + (1 - QXTABLE.QXFemaleLoading)).    */
                
      ELSE 
         ASSIGN LC_Gender = "F".
END.
ELSE DO:
   ASSIGN LI_Age    = PI_Term       /* Term Table */
          LI_AgeRec = PI_Age.
   IF PC_Gender = "F" THEN
      IF t-qxtable.QXGender = "1" THEN 
         ASSIGN LC_Gender  = "M"
                LI_AgeRec  = LI_AgeRec + t-qxtable.QXFemaleAge
                LD_Loading = t-qxtable.QXFemaleLoading.
      ELSE 
         ASSIGN LC_Gender = "F".
END.

/* if age < Minimum Age then consider Minimum Age */
IF t-qxtable.QXType = "2" AND 
   LI_AgeRec < t-qxtable.QXMinAge THEN
   ASSIGN LI_AgeRec = t-qxtable.QXMinAge.

FIND t-qxrates WHERE t-qxrates.QX_Code   = PC_QxCode
               AND t-qxrates.QX_Table  = PC_QxTable 
               AND t-qxrates.QX_Gender = LC_Gender
               AND t-qxrates.QX_Age    = LI_AgeRec NO-LOCK NO-ERROR.
IF NOT AVAILABLE t-qxrates THEN RETURN "ERROR".
ASSIGN LI_Work = NUM-ENTRIES(t-qxrates.QX_Rates).
IF LI_Work = 0 OR LI_Work < LI_Age THEN RETURN "ERROR".
/*
MESSAGE "QxType:"   t-qxtable.QxType
        "QxFemAge:" t-qxtable.QXFemaleAge SKIP
        "QxGender:" t-qxtable.QXGender SKIP
        "Loading:" LD_Loading SKIP(1)
        "Age:" LI_Age SKIP
        "Gender:" PC_Gender SKIP
        "AgeRec:" LI_AgeRec. 
*/
ASSIGN PD_Rate = DECIMAL(ENTRY(LI_Age, t-qxrates.QX_Rates)) * LD_Loading.
RETURN "".

/* EOF lib\GetQxRat.p */
