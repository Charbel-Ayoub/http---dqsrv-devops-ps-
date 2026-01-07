/*   File: lib\AdjNxtRnwDate.p
  Purpose: Adjust Next Renewal Date based on Policy Expiry Day and 
           a computed Next Premium Date
*/
DEF INPUT        PARAMETER PD_Expiry       AS DATE NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_NextPremium  AS DATE NO-UNDO.

DEF VAR dDate       AS DATE NO-UNDO.
DEF VAR iLastDay    AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   IF DAY(PD_Expiry) = DAY(PD_NextPremium) THEN RETURN "".
   ASSIGN dDate = DATE(MONTH(PD_NextPremium), DAY(PD_Expiry), YEAR(PD_NextPremium)) NO-ERROR.
   IF NOT ERROR-STATUS:ERROR THEN DO:
      ASSIGN PD_NextPremium = dDate.
      RETURN "".
   END.
   dDate = DATE(MONTH(PD_Expiry), 1,  YEAR(PD_Expiry)).
   RUN lib\LastDay.p (dDate, OUTPUT iLastday).
   IF DAY(PD_Expiry) = iLastDay THEN DO:   /* Expiry is at the End of Month */
      ASSIGN dDate = DATE(MONTH(PD_NextPremium), 1, YEAR(PD_NextPremium)).
      RUN lib\LastDay.p (dDate, OUTPUT iLastday).
      ASSIGN PD_NextPremium = DATE(MONTH(PD_NextPremium), iLastDay, YEAR(PD_NextPremium)).
   END.
END.
RETURN "".
