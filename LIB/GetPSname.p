/* =======================================================================
      FILE: lib\GetPSName.p
   PURPOSE: Get Persons Short Name (if any) 
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_PIN      LIKE PERSONS.PIN NO-UNDO.
DEF INPUT  PARAMETER P_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_NAME     AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
   
FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   P_NAME = "*** ERROR ***".
   IF P_Message THEN
      {incl\Message.i "AC0101"}         /* Person Not Found */
   RETURN "ERROR".
END.
IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
   ASSIGN P_Name = PERSONS.Family + ", " + PERSONS.FirstName + 
                   (IF TRIM(PERSONS.Father) <> "" THEN (" " + SUBSTR(TRIM(PERSONS.Father),1,1) + ".") ELSE "").
END.
ELSE DO:
   ASSIGN P_Name = (IF PERSONS.Maiden <> "" THEN PERSONS.Maiden ELSE PERSONS.FirstName).
END.   
RETURN "".

/* EOF lib\GetPSName.p */
