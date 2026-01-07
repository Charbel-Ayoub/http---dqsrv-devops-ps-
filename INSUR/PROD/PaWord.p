/* Program: insur\prod\PAPrint.p 
   Purpose: PA Product Word Printing String 
*/

DEF PARAMETER BUFFER POLCOM         FOR POLCOM.
DEF INPUT  PARAMETER  PC_Lang       AS CHAR    NO-UNDO.
DEF OUTPUT PARAMETER  PC_ProdWord   AS CHAR    NO-UNDO.

DEF VAR i               AS INT      NO-UNDO.
DEF VAR cQ              AS CHAR     NO-UNDO.
DEF VAR cQma            AS CHAR     NO-UNDO.
DEF VAR cSQ             AS CHAR     NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.

/* PRODUCT SPECIFIC CODE STARTS HERE */
DEF VAR LC_WarCover     AS CHAR     NO-UNDO.
DEF VAR LC_PAOccup      AS CHAR     NO-UNDO.

FIND SMAPA WHERE SMAPA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SMAPA THEN RETURN "ERROR".

ASSIGN cQ        = '"'
       cQma      = '",'
       cQma      = '"~t'
       cSQ       = "'"
       CRLF      = CHR(13) + CHR(10).

/* PRODUCT SPECIFIC DATA - Build Policy Data */

RUN lib\GetProf.p  (SMAPA.Prof_Code, no, OUTPUT LC_PAOccup).
IF RETURN-VALUE = "ERROR" 
   THEN LC_PAOccup = "".
   ELSE LC_PAOccup = REPLACE(ENTRY(1, LC_PAOccup), cQ, cSQ).

IF SMAPA.WarCover THEN DO:
   CASE PC_Lang:
        WHEN "0" THEN LC_WarCover = (IF SMAPA.PTDCover THEN "DEATH + PERMANENT AND TOTAL DISABILITY" ELSE "DEATH ONLY.").
        WHEN "1" THEN LC_WarCover = (IF SMAPA.PTDCover THEN "DECES + INVALIDITE TOTALE ET PERMANENTE." ELSE "DECES SEULEMENT.").
        WHEN "2" THEN LC_WarCover = (IF SMAPA.PTDCover THEN "æÝÇÉ æÚÌÒ ÏÇÆã æßáí" ELSE "æÝÇÉ ÝÞØ").
   END CASE.
END.
ASSIGN 
  PC_ProdWord = cQ + TRIM(STRING(SMAPA.SumInsured, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + (IF SMAPA.PTDCover     THEN TRIM(STRING(SMAPA.SumInsured, ">>>,>>>,>>>,>>9")) ELSE "-----") + cQma +
                cQ + (IF SMAPA.WeeklyIncome THEN TRIM(STRING(SMAPA.WIncome, ">>>,>>>,>>>,>>>"))    ELSE "-----") + cQma +
                cQ + (IF SMAPA.WeeklyIncome THEN TRIM(STRING(SMAPA.WIDeduct, ">>>,>>>,>>>,>>>"))   ELSE "")      + cQma +
                cQ + (IF SMAPA.MedExp       THEN TRIM(STRING(SMAPA.MXLimit, ">>>,>>>,>>>,>>>"))    ELSE "-----") + cQma +
                cQ + (IF SMAPA.MXDeduct > 0 THEN TRIM(STRING(SMAPA.MXDeduct, ">>>,>>>,>>>,>>>"))   ELSE "")      + cQma +
                cQ + (IF SMAPA.WarCover     THEN TRIM(STRING(ROUND(SMAPA.WarPctSI * SMAPA.SumInsured / 100, 0),
                                                                             ">>>,>>>,>>>,>>9"))   ELSE "-----") + cQma +
                cQ + (IF SMAPA.WarCover     THEN LC_WarCover ELSE "") + cQma +
                cQ + LC_PAOccup + cQ.
RETURN "".

/* eof insur\prod\PAPrint.p */
