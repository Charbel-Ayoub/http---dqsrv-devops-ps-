/*  File: insur\GetPaySchDesc.p
 Purpose: Describe Policy Payment Schedule
*/
DEF INPUT  PARAMETER cPaySchedule  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER dIssueDate    AS DATE NO-UNDO. /* Policy Issue Date */
DEF INPUT  PARAMETER dDueDate      AS DATE NO-UNDO.
DEF OUTPUT PARAMETER cScheduleDesc AS CHAR NO-UNDO.
 

DEF VAR dDate AS DATE NO-UNDO.
DEF VAR iNbr  AS INT  NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR dPct AS DEC NO-UNDO.
DEF VAR nMonths AS INT NO-UNDO.
DEF VAR cPctString AS CHAR NO-UNDO.
DEF VAR cDateString AS CHAR NO-UNDO.
DEF VAR dTotalPct AS DEC NO-UNDO.
DEF VAR dToday AS DATE NO-UNDO.

IF cPaySchedule = "" OR
   cPaySchedule = ? THEN DO:
   cScheduleDesc = "Payment Due on " + STRING(MAXIMUM(dIssueDate,dDueDate), "99/99/9999") + ".".
   RETURN "".
END.

ASSIGN dToday = dDueDate
       iNbr = NUM-ENTRIES(cPaySchedule).
IF iNbr = 1 THEN DO:
    ASSIGN cEntry = ENTRY(1, cPaySchedule)
           dPct = DECIMAL(ENTRY(1, cEntry, ":"))
           nMonths = INTEGER(ENTRY(2, cEntry, ":")).
    IF nMonths = 0 THEN DO:
       cScheduleDesc = "Payment Due on " + STRING(MAXIMUM(dIssueDate,dDueDate), "99/99/9999") + ".".
    END.
    ELSE DO:
        ASSIGN nMonths = INTEGER(ENTRY(2, cEntry, ":")) * 30
               cScheduleDesc = "Payment Within " + TRIM(STRING(nMonths,">>>>9")) +
                               " Days from: " + STRING(MAXIMUM(dIssueDate, dDueDate), "99/99/9999") + ".".
    END.
    RETURN "".
END.
ASSIGN cScheduleDesc = "Payment Due as Following:"
       cPctString = ""
       cDateString = "".
DO i = 1 TO iNbr:
   ASSIGN cEntry = ENTRY(i, cPaySchedule)
          dPct = DECIMAL(ENTRY(1, cEntry, ":"))
          nMonths = INTEGER(ENTRY(2, cEntry, ":"))
          dDate = dIssueDate.
   IF nMonths > 0 THEN DO:
      RUN lib\AddMth.p (INPUT-OUTPUT dDate, nMonths).
   END.
   ASSIGN cPctString = cPctString + "," + TRIM(STRING(dPct))
          cDateString = cDateString + "," + STRING(dDate, "99/99/9999").
END.

IF cPctString <> "" THEN DO:
   ASSIGN cPctSTring = SUBSTR(cPctString, 2)
          cDateString = SUBSTR(cDateString, 2)
          iNbr = NUM-ENTRIES(cPctString)
          dTotalPct = 0.
   DO i = 1 TO iNbr:
      ASSIGN cEntry = ENTRY(i, cPctString)
             dDate  = DATE(ENTRY(i, cDateString)).
      IF dDate <= dTODAY THEN DO:
         dTotalPct = dTotalPct + DECIMAL(cEntry).
      END.
      ELSE DO:
         IF dTotalPct > 0 THEN DO:
            cScheduleDesc = cScheduleDesc + " " +
                   TRIM(STRING(dTotalPct,">>9.99%")) + " on:" + STRING(dTODAY,"99/99/9999").
            dTotalPct = 0.
         END.
         ASSIGN dPct = DECIMAL(cEntry)
                cScheduleDesc = cScheduleDesc + (IF i = 1 THEN " " ELSE ", then ") +
                       TRIM(STRING(dPct,">>9.99%")) + " on:" + STRING(dDate,"99/99/9999").
      END.
   END.
END.
IF dTotalPct > 0 THEN DO:
   cScheduleDesc = cScheduleDesc + " " +
                   TRIM(STRING(dTotalPct,">>9.99%")) + " on:" + STRING(dTODAY,"99/99/9999").
END.
cScheduleDesc = cScheduleDesc + ".".
RETURN "".
