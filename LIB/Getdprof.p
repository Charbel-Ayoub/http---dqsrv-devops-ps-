/* =======================================================================
      FILE: lib\GetProf.p
   PURPOSE: Get Profession Code
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Prof_Code     LIKE PERSONS.Prof_Code NO-UNDO.
DEF INPUT  PARAMETER PC_Language        AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_Message          AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_Prof_Desc        AS CHAR NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.
FIND PROFESSION 
          WHERE PROFESSION.Prof_Code = P_Prof_Code 
             NO-LOCK NO-ERROR.
IF NOT AVAILABLE PROFESSION THEN DO:
   P_Prof_Desc = "*** ERROR ***,,,,,,,".
   IF P_Message THEN 
      {incl\MsgErr.i "RS0132"}  /* Profession Not Found */
   RETURN "ERROR".
END.
P_Prof_Desc = IF PC_Language = "0" 
                      THEN PROFESSION.Prof_Desc 
                      ELSE (IF PC_Language = "1" AND PROFESSION.FrnDesc <> ""
                               THEN PROFESSION.FrnDesc
                               ELSE (IF PC_Language = "2" AND PROFESSION.ArbDesc <> ""
                                     THEN PROFESSION.ArbDesc 
                                     ELSE PROFESSION.Prof_Desc)).
  
RETURN "".

/* EOF lib\GetdProf.p */
