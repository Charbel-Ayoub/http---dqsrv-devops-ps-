/* =======================================================================
      FILE: lib\Getphone.p
   PURPOSE: Get Address Description given the PIN & Adr no
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_PIN        LIKE ADDRESS.PIN      NO-UNDO.
DEF INPUT  PARAMETER P_Adrno      LIKE ADDRESS.Adr_Seq  NO-UNDO.
DEF INPUT  PARAMETER P_Message    AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_Phone      AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
DEF        VAR CRLF    AS CHAR   NO-UNDO.

ASSIGN CRLF = chr(10).

FIND ADDRESS WHERE ADDRESS.PIN     = P_PIN 
               AND ADDRESS.Adr_Seq = P_Adrno NO-LOCK NO-ERROR.
IF NOT AVAILABLE ADDRESS THEN DO:
   P_Phone = "*** ADDRESS NOT FOUND ***".
   IF P_Message THEN
      {\dqprog\incl\Message.i "RS0131"}  /* PIN Address not Found */
   RETURN "ERROR".
END.

P_Phone = (IF ADDRESS.Adr_Phone[1] <> "" THEN ADDRESS.Adr_Phone[1] ELSE "").
IF P_Phone = "" AND ADDRESS.Adr_Phone[2] <> "" THEN 
   P_Phone = ADDRESS.Adr_Phone[2].
IF P_Phone = "" AND ADDRESS.Adr_Phone[3] <> "" THEN 
   P_Phone = ADDRESS.Adr_Phone[3].
       
RETURN "".

/* EOF lib\GetADest.p */
