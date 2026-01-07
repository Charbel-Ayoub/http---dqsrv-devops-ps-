/* =======================================================================
      FILE: lib\GetArName.p
   PURPOSE: Get the Corresponding Arabic Name Providing the English one.
    AUTHOR: V. GH.
==========================================================================*/
DEF INPUT PARAMETER PC_NAME            AS CHAR NO-UNDO.
DEF INPUT PARAMETER Pl_MSG             AS LOG init yes NO-UNDO.
DEF INPUT PARAMETER PC_TYPE            AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_ARNAME   AS CHAR NO-UNDO.


IF PC_TYPE = "VIEW" THEN DO:
    FIND ARABDICT WHERE ARABDICT.Latin_Token  = PC_NAME NO-LOCK NO-ERROR. 
    IF AVAILABLE ARABDICT THEN DO:
        ASSIGN PC_ARNAME = ARABDICT.Arabic_Token . 
    END.
    ELSE ASSIGN PC_ARNAME = "" .
END.

IF PC_TYPE = "UPDATE" THEN DO:
    FIND ARABDICT WHERE ARABDICT.Latin_Token  = PC_NAME EXCLUSIVE-LOCK NO-ERROR. 
    IF LOCKED ARABDICT THEN DO:
        IF PL_MSG  THEN MESSAGE "Record is locked by another user".
        Return "error".
    END.
    IF NOT AVAILABLE ARABDICT AND PC_ARNAME <> "" THEN DO:    
        CREATE ARABDICT.
        ASSIGN ARABDICT.Latin_Token = PC_NAME
               ARABDICT.Arabic_Token = PC_ARNAME.
        RELEASE ARABDICT.            
        return "".
    END.
    IF PC_ARNAME <> "" THEN DO:
       ASSIGN ARABDICT.Latin_Token = PC_NAME
             ARABDICT.Arabic_Token = PC_ARNAME.
       return "".              
    END.

END.
RETURN "".

