/*    File: util\EditPers.p
   Purpose: Used in util\doubles.w 
            made in here in order not to disturb the PERSONS Pointer
*/
DEF INPUT  PARAMETER PI_PIN     AS INT           NO-UNDO.
DEF INPUT  PARAMETER PH_Handle  AS WIDGET-HANDLE NO-UNDO.
DEF OUTPUT PARAMETER PL_Cancel  AS LOG           NO-UNDO.
DEF VAR              LL_Work    AS LOG           NO-UNDO.
ASSIGN PL_Cancel = yes.
FIND PERSONS WHERE PERSONS.PIN = PI_PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF AVAILABLE PERSONS THEN DO:
   RUN root\PersonDE.w (BUFFER PERSONS, "Edit", PH_Handle, OUTPUT LL_Work).
END.
FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
ASSIGN PL_Cancel = LL_Work.
RETURN "".
