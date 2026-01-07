/*   File: insur\claims\Insured.p
  Purpose: Person Insured Claim SMADesc
*/

DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_SMANo    AS INT  NO-UNDO.   
DEF OUTPUT PARAMETER PC_SMADesc  AS CHAR NO-UNDO.

DEF VAR CRLF    AS CHAR  NO-UNDO.
DEF VAR LD_Date AS DATE  NO-UNDO.
DEF VAR LC_Date AS CHAR  NO-UNDO.
DEF VAR LI_Age  AS INT   NO-UNDO.

  ASSIGN PC_SMADesc = ""
         CRLF = chr(10).
  FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "".
  FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "".
  IF PERSONS.DOB_Year > 0 THEN DO:
     ASSIGN LD_Date = DATE(MAXIMUM(PERSONS.DOB_Month, 1),
                      MAXIMUM(PERSONS.DOB_Day,1), PERSONS.DOB_Year).
            LC_Date = STRING(LD_Date,"99/99/9999").
     RUN lib\Get-Age.p (LD_Date, TODAY, "0", OUTPUT LI_Age).
  END.
  ELSE DO:
     ASSIGN LD_Date = ?
            LI_Age  = 0
            LC_Date = "Unknown".
  END.
  ASSIGN PC_SMADesc = "Insured: " + {incl\fullname.i} + CRLF +
                      "G: " + PERSONS.Gender + " DOB: " + LC_Date + " Age: " + STRING(LI_Age,"99") + CRLF +
                      "Prof: " + TRIM(STRING(PERSONS.Prof_Code,">>>>>9")) + 
                      " M/S: " + PERSONS.Marital + " E/L: " + PERSONS.EducLevel.
RETURN "".

/* eof insur\claims\Insured.p */
