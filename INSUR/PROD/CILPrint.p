/* Program: insur\prod\CILPrint.p 
   Purpose: Individual CyMed Medical Product Word Printing String 
*/

DEF PARAMETER BUFFER POLCOM         FOR POLCOM.
DEF INPUT  PARAMETER  PC_Lang       AS CHAR    NO-UNDO.
DEF OUTPUT PARAMETER  PC_ProdWord   AS CHAR    NO-UNDO.

DEF VAR i               AS INT      NO-UNDO.
DEF VAR cT              AS CHAR     NO-UNDO.
DEF VAR cQ              AS CHAR     NO-UNDO.
DEF VAR cQma            AS CHAR     NO-UNDO.
DEF VAR cSQ             AS CHAR     NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LI_OccupCode    AS INT      NO-UNDO.
DEF VAR LC_OccupDesc    AS CHAR     NO-UNDO.
DEF VAR LC_DueDate      AS CHAR     NO-UNDO.

DEF VAR LC_CoIns        AS CHAR     NO-UNDO.
DEF VAR LC_IPPlan       AS CHAR     NO-UNDO.
DEF VAR LC_IPClass      AS CHAR     NO-UNDO.
DEF VAR LD_IPSI         AS DEC      NO-UNDO.
DEF VAR LD_LifeLimit    AS DEC      NO-UNDO.
DEF VAR LC_CNSS         AS CHAR     NO-UNDO.
DEF VAR LC_OPPlan       AS CHAR     NO-UNDO.
DEF VAR LC_OPClass      AS CHAR     NO-UNDO.
DEF VAR LD_OPSI         AS DEC      NO-UNDO.
DEF VAR LD_OPDeduct     AS DEC      NO-UNDO.
DEF VAR LD_IPDedAmt     AS DEC      NO-UNDO.
DEF VAR LD_MajorOrgan   AS DEC      NO-UNDO.
DEF VAR LD_Accomod      AS DEC      NO-UNDO.
DEF VAR LD_Repatriat    AS DEC      NO-UNDO.

DEF VAR LC_Insureds     AS CHAR     NO-UNDO.
DEF VAR LC_DOB          AS CHAR     NO-UNDO.
DEF VAR LI_NbrIns       AS INT      NO-UNDO.

/* PRODUCT SPECIFIC CODE STARTS HERE */
FIND FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product 
                     AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                     AND MSMADEP.CertNo    = 0 
                     AND MSMADEP.Dep_No    = 0 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MSMADEP THEN RETURN "ERROR".

ASSIGN LI_OccupCode  = INTEGER(ENTRY( 1, MSMADEP.DepName, "|"))
       LC_IPPlan     =         ENTRY( 2, MSMADEP.DepName, "|")
       LC_IPClass    =         ENTRY( 3, MSMADEP.DepName, "|")
       LD_IPSI       = DECIMAL(ENTRY( 4, MSMADEP.DepName, "|"))
       LD_LifeLimit  = DECIMAL(ENTRY( 5, MSMADEP.DepName, "|"))
       LD_IPDedAmt   = DECIMAL(ENTRY( 6, MSMADEP.DepName, "|"))
       LC_CNSS       =         ENTRY( 7, MSMADEP.DepName, "|")
       LC_OPPlan     =         ENTRY( 8, MSMADEP.DepName, "|")
       LC_OPClass    =         ENTRY( 9, MSMADEP.DepName, "|")
       LD_OPSI       = DECIMAL(ENTRY(10, MSMADEP.DepName, "|"))
       LD_MajorOrgan = DECIMAL(ENTRY(11, MSMADEP.DepName, "|"))
       LD_OPDeduct   = DECIMAL(ENTRY(12, MSMADEP.DepName, "|"))
       LD_Accomod    = DECIMAL(ENTRY(13, MSMADEP.DepName, "|"))
       LD_Repatriat  = DECIMAL(ENTRY(14, MSMADEP.DepName, "|")).

ASSIGN cQ        = '"'
       cT        = '~t'
       cQma      = '",'
       cQma      = '"~t'
       cSQ       = "'"
       CRLF      = CHR(13) + CHR(10).

/* PRODUCT SPECIFIC DATA - Build Policy Data */
RUN lib\GetProf.p  (LI_OccupCode, no, OUTPUT LC_OccupDesc).
IF RETURN-VALUE = "ERROR" 
   THEN LC_OccupDesc = "".
   ELSE LC_OccupDesc = REPLACE(ENTRY(1, LC_OccupDesc), cQ, cSQ).
ASSIGN LC_Work    = ENTRY(MONTH(POLCOM.Inception), {incl\Months.i})
       LC_DueDate = LC_Work + 
                    STRING(DAY(POLCOM.Inception),">9") + ", " +
                    STRING(YEAR(POLCOM.Inception),"9999") + " and " +
                    LC_Work + STRING(DAY(POLCOM.Inception),">9") + 
                    ", therafter.".
ASSIGN 
  PC_ProdWord = cQ + LC_OccupDesc + cQma +
                cQ + LC_IPPlan    + cQma +
                cQ + LC_IPClass   + cQma +
                cQ + TRIM(STRING(LD_IPSI, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + TRIM(STRING(LD_LifeLimit, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + TRIM(STRING(LD_IPDedAmt, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + LC_DueDate   + cQma +
                cQ + LC_OPPlan    + cQma +
                cQ + LC_OPClass   + cQma +
                cQ + TRIM(STRING(LD_OPSI, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + TRIM(STRING(LD_MajorOrgan, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + TRIM(STRING(LD_OPDeduct, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + TRIM(STRING(LD_Accomod, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + TRIM(STRING(LD_Repatriat, ">>>,>>>,>>>,>>9")) + cQma.

ASSIGN LC_Insureds = ""
       LI_NbrIns = 0.
FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product 
                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                   AND MSMADEP.CertNo    = 0 
                   AND MSMADEP.Dep_No   >= 0 NO-LOCK:
    IF MSMADEP.PIN > 0 THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = MSMADEP.PIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN
          ASSIGN LC_Work = "** PIN: " + TRIM(STRING(MSMADEP.PIN,">>>>>>>9")) + " Not Found!".
       ELSE
          ASSIGN LC_Work = {incl\FullName.i}.
    END.
    ELSE
       ASSIGN LC_Work = ENTRY(1,MSMADEP.DepName,"|") + " " +
                        (ENTRY(2,MSMADEP.DepName,"|") + " ") +
                         ENTRY(3,MSMADEP.DepName,"|") + 
                        (IF ENTRY(4,MSMADEP.DepName,"|") <> "" 
                            THEN " (" + ENTRY(4,MSMADEP.DepName,"|") + ")" ELSE "").
    ASSIGN LI_NbrIns = LI_NbrIns + 1
           LC_DOB      = (IF MSMADEP.DOB_Day   > 0 THEN STRING(MSMADEP.DOB_Day,   "99/") ELSE "") +
                         (IF MSMADEP.DOB_Month > 0 THEN STRING(MSMADEP.DOB_Month, "99/") ELSE "") +
                         STRING(MSMADEP.DOB_Year, "9999")
           LC_CoIns    = (IF MSMADEP.CoIns = 0
                             THEN "----" 
                             ELSE STRING(MSMADEP.CoIns, ">9 %"))
           LC_Work     = LC_Work + cT + LC_DOB + cT + 
                         ENTRY(INTEGER(MSMADEP.DepRelation) + 1, "Self,Spouse,Child,Parent,Other") + cT +
                         LC_CoIns
           LC_Insureds = LC_Insureds + cQ + LC_Work + 
                         cQma.
END.
IF LI_NbrIns = 0 THEN DO:
   LC_Insureds = cQ + "None." + cQma.
   DO i = 1 TO 15:
      LC_Insureds = LC_Insureds + cQ + cQma.
   END.
END.
ELSE DO:
   DO i = (LI_NbrIns + 1) TO 15:
      LC_Insureds = LC_Insureds + cQ + cQma.
   END.
END.

ASSIGN PC_ProdWord = PC_ProdWord + 
                     LC_Insureds.
       LC_Work = "".
FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
               AND POLSPCL.RecType   = "5"   /* Medical Note */
               AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
IF AVAILABLE POLSPCL THEN
   LC_Work = REPLACE(POLSPCL.Details, cQ, cSQ).
ELSE 
   LC_Work = " None".
ASSIGN PC_ProdWord = PC_ProdWord + 
                     cQ + LC_Work + cQ.

RETURN "".

/* eof insur\prod\CILPrint.p */
