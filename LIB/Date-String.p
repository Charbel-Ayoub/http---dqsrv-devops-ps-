/* =======================================================================
      FILE: lib\DateString.p
   PURPOSE: Returns Date as string in Format cFormat.
    AUTHOR: N.Salloum
==========================================================================*/
DEF INPUT  PARAMETER dDate   AS DATE    NO-UNDO.
DEF OUTPUT PARAMETER cDate   AS CHAR    NO-UNDO.
cDate = STRING(dDate,"99/99/9999").
cDate = SUBSTR(cDate,1,2) + "-" +
        ENTRY(INTEGER(SUBSTR(cDate,4,2)), "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec") + "-" +
        SUBSTR(cDate,7,4).
RETURN "".

/* eof lib\DateString.p */
