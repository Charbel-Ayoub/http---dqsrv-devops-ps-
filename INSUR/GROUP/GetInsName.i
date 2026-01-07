/*------------------------------------------------------------------------------
  File:  insur\group\GetInsName.i FUNCTION
 Notes:  Define FUNCTION GetInsName with
           ( PI_PIN AS INT, PC_Name AS CHAR) :
         in your UIB Program and include this file
------------------------------------------------------------------------------*/
  DEF VAR LC_InsName AS CHAR NO-UNDO.
  IF PI_PIN > 0 THEN DO:
     FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN
        ASSIGN LC_InsName = "*** PIN Not Found ***".
     ELSE
        ASSIGN LC_InsName = PERSONS.FirstName + " " + 
                            (PERSONS.Father + " ") + PERSONS.Family +
                            (IF PERSONS.Maiden <> "" 
                                THEN " (" + PERSONS.Maiden + ")" ELSE "").
  END.
  ELSE DO:
     IF NUM-ENTRIES(PC_Name,"|") > 3 THEN
     ASSIGN LC_InsName = ENTRY(1,PC_Name,"|") + " " +
                         (ENTRY(2,PC_Name,"|") + " ") +
                         ENTRY(3,PC_Name,"|") + 
                         (IF ENTRY(4,PC_Name,"|") <> "" 
                                THEN " (" + ENTRY(4,PC_Name,"|") + ")" ELSE "").
  END.
  RETURN LC_InsName.   /* Function return value. */
