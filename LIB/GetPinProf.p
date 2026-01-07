/* =======================================================================
      FILE: lib\GetPinProf.p
   PURPOSE: Get a Person's Profession.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_PIN      LIKE PERSONS.PIN NO-UNDO.
DEF INPUT  PARAMETER P_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_Profession  AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
   
FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   P_Profession = "*** ERROR ***".
   IF P_Message THEN
      {incl\Message.i "AC0101"}         /* Person Not Found */
   RETURN "ERROR".
END.
IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
   RUN lib\GetProf.p(PERSONS.Prof_Code, no, OUTPUT LC_Work).
   P_Profession = TRIM(STRING(PERSONS.Prof_Code)) + "," + REPLACE(ENTRY(1, LC_Work), ","," ").
END.
ELSE DO:
   RUN lib\GetActiv.p(PERSONS.BA_Code, no, OUTPUT P_Profession).
   P_Profession = PERSONS.BA_Code + "," + REPLACE(P_Profession,","," ").
   
END.   
RETURN "".

/* EOF lib\GetPinProf.p */
