/*   File: insur\claims\SMAAdr.p
  Purpose: SMA Address - Claim SMADesc
*/

DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_SMANo    AS INT  NO-UNDO.
DEF OUTPUT PARAMETER PC_SMADesc  AS CHAR NO-UNDO.
DEF VAR CRLF    AS CHAR  NO-UNDO.
DEF VAR LD_Date AS DATE  NO-UNDO.
DEF VAR LC_Date AS CHAR  NO-UNDO.
DEF VAR LI_Age  AS INT   NO-UNDO.

   ASSIGN PC_SMADesc = ""
          CRLF = chr(13) + chr(10).
   FIND POLSMA WHERE POLSMA.Pol_SerNo = PI_PolSerNo
                 AND POLSMA.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN RETURN "".
    
   ASSIGN PC_SMADesc = POLSMA.Building   + CRLF +
                       POLSMA.StreetName + CRLF +
                       POLSMA.CityName   + CRLF +
                       "Plot: " + POLSMA.PlotNo + " Zone: " + 
                         STRING(POLSMA.PlotZone,"9999") + 
                         " Location: " + POLSMA.Loc_Code.
RETURN "".

/* eof insur\claims\SMAAdr.p */
