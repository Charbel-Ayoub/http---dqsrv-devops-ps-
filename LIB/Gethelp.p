/* =======================================================================
      FILE: lib\GetHelp.p
   PURPOSE: Get Code Description From CODES Table
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER PC_System   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_module   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Language AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PL_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PC_Return   AS CHAR NO-UNDO.

{INCL\SYSVAR.I}
/*DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.*/
DEF        VAR LC_WORK AS CHAR   NO-UNDO.

PC_Return = "".

FIND alphelp WHERE AlpHelp.Bas-System = PC_System
               AND AlpHelp.Bas-Progam = PC_module
               AND AlpHelp.Bas-Field  = PC_Field
             NO-LOCK NO-ERROR.

IF NOT AVAILABLE alphelp THEN DO:
   IF GL_DEVELOP THEN DO:
      PC_Return = "No help for " + PC_module + chr(13) + pc_field + chr(13) + "Use F10".
      RETURN "".
   END.
   IF PL_Message THEN
      message "Help not Found".
   RETURN "ERROR".
END.
  
ASSIGN PC_Return = IF PC_Language = "0" 
                      THEN AlpHelp.Bas-EnDes 
                      ELSE (IF PC_Language = "1" AND AlpHelp.Bas-FrDes <> ""
                               THEN AlpHelp.Bas-FrDes 
                               ELSE (IF PC_Language = "2" AND AlpHelp.Bas-ArDes <> ""
                                     THEN AlpHelp.Bas-ArDes
                                     ELSE AlpHelp.Bas-EnDes)).

RETURN "".

/* eof incl\GetHelp.p */
