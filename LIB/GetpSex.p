/* =======================================================================
      FILE: lib\GetPSex.p
   PURPOSE: Get Persons Gender given the PIN.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_PIN      LIKE PERSONS.PIN NO-UNDO.
DEF OUTPUT PARAMETER P_Gender   AS CHAR NO-UNDO.

DEF        VAR LC_WORK AS CHAR   NO-UNDO.
   
FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   P_Gender = "*".
   RETURN "ERROR".
END.
ASSIGN P_Gender = PERSONS.Gender.
   
RETURN "".

/* EOF lib\GetPSex.p */
