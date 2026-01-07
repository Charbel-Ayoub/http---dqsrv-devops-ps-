/*   File: insur\claims\TLA-SA.p
  Purpose: SMALIFE Claim SMADesc
*/

DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_SMANo    AS INT  NO-UNDO.   
DEF OUTPUT PARAMETER PC_SMADesc  AS CHAR NO-UNDO.

DEF VAR CRLF        AS CHAR  NO-UNDO.
DEF VAR LD_Date     AS DATE  NO-UNDO.
DEF VAR LC_Date     AS CHAR  NO-UNDO.
DEF VAR LI_Age      AS INT   NO-UNDO.
DEF VAR LC_Prof     AS CHAR  NO-UNDO.

  ASSIGN PC_SMADesc = ""
         CRLF = chr(13) + chr(10).
  FIND SMALIFE WHERE SMALIFE.Pol_SerNo = PI_PolSerNo 
                 AND SMALIFE.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMALIFE THEN RETURN "".

  IF SMALIFE.InsDOB <> ? THEN DO:
     RUN lib\Get-Age.p (SMALIFE.InsDOB, TODAY, "0", OUTPUT LI_Age).
     ASSIGN LC_Date = STRING(SMALIFE.InsDOB,"99/99/9999") + " Age: " + 
                      STRING(LI_Age, "99").
  END.
  ELSE DO:
     ASSIGN LI_Age  = 0
            LC_Date = "Unknown".
  END.
  RUN lib\GetProf.p(SMALIFE.Prof_Code, no, OUTPUT LC_Prof).
  LC_Prof = ENTRY(1, LC_Prof).
  ASSIGN PC_SMADesc = "DOB: " + LC_Date + CRLF +
                      "Profession: " + LC_Prof + 
                        " (" + TRIM(STRING(SMALIFE.Prof_Code,">>>>>9")) + ")".
RETURN "".

/* eof insur\claims\TLA-SA.p */
