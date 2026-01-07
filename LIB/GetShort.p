/* =======================================================================
      FILE: lib\GetShort.p
   PURPOSE: Get Code Short Description From CODES Table
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER PC_Table    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Code     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Language AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PL_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PC_Return   AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.

PC_Return = "".

FIND CODES WHERE CODES.Tbl_Name = PC_Table
             AND CODES.Code     = PC_Code NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN DO:
   PC_Return = "*** ERROR ***".
   IF PL_Message THEN
      {incl\Message.i "GN1009"}   /* Code not Found */
   RETURN "ERROR".
END.
ASSIGN PC_Return = IF PC_Language = "0" 
                      THEN CODES.Eng_Short 
                      ELSE (IF PC_Language = "1" AND CODES.Frn_Short <> ""
                               THEN CODES.Frn_Short
                               ELSE (IF PC_Language = "2" AND CODES.Arb_Short <> ""
                                     THEN CODES.Arb_Short
                                     ELSE CODES.Eng_Short)).

RETURN "".

/* eof incl\GetShort.p */
