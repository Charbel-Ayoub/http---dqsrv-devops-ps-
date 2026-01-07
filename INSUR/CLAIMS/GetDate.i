/*   File: insur\claims\GetDate.i
  used in: Medical Claims in order to Revert the MedIndex Date from
           YYYYMMMDD to DD/MM/YYYY as a Date
*/
DEF INPUT  PARAMETER cDate   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER dDate   AS DATE NO-UNDO.
DEF VAR  iMonth    AS INT  NO-UNDO.
DEF VAR cMonths    AS CHAR NO-UNDO.
DO:
  cMonths = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec".
  IF cDate = "_" THEN DO:
     ASSIGN dDate = ?.
  END.
  ELSE DO:
     iMonth = LOOKUP(SUBSTR(cDate,5,3), cMonths).
     IF iMonth = 0 THEN DO:
        ASSIGN dDate = ?.
     END.
     ELSE DO:
        ASSIGN dDate = DATE(SUBSTR(cDate,8,2) + "/" + 
                            STRING(iMonth,"99") + "/" + 
                            SUBSTR(cDate,1,4)) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN dDate = ?.
     END.
  END.
END.
RETURN "".
