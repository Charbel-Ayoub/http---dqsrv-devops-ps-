/* =======================================================================
      FILE: lib\GetClassGl.p
   PURPOSE: Get Amortization Class General Ledgers.
    AUTHOR: E.Bitar
==========================================================================*/

/*DEF var P_ClassCode LIKE DEPCLACC.Class_Code NO-UNDO.
 * DEF var P_AccType   LIKE DEPCLACC.AccType    NO-UNDO.
 * DEF var P_LocCod    LIKE DEPCLACC.LocCod     NO-UNDO.
 * DEF var P_DivCod    LIKE DEPDiv.Art_DivCod   NO-UNDO.
 * DEF var P_ClassStat LIKE DEPCLACC.Class_stat NO-UNDO.
 * DEF var P_ClassGl   LIKE DEPCLACC.Class_Gl   NO-UNDO.
 * DEF var P_Return    AS   CHAR  NO-UNDO.
 * P_ClassCode = "CA".
 * P_AccType   = "03".
 * P_LocCod    = 1.
 * P_DivCod    = 1.
 * P_ClassStat = "1".*/

DEF INPUT  PARAMETER P_ClassCode LIKE DEPCLACC.Class_Code NO-UNDO.
DEF INPUT  PARAMETER P_AccType   LIKE DEPCLACC.AccType    NO-UNDO.
DEF INPUT  PARAMETER P_LocCod    LIKE DEPCLACC.LocCod     NO-UNDO.
DEF INPUT  PARAMETER P_DivCod    LIKE DEPLoc.Art_DivCod   NO-UNDO.
DEF INPUT  PARAMETER P_ClassStat LIKE DEPCLACC.Class_stat NO-UNDO. /* "1" = ACTIVE, "2" = HISTORY */
DEF OUTPUT PARAMETER P_ClassGl   LIKE DEPCLACC.Class_Gl   NO-UNDO.
DEF OUTPUT PARAMETER P_Return    AS   CHAR NO-UNDO.

DEF var LI_Gl       AS   INT   NO-UNDO.

FIND DEPCLACC WHERE DEPCLACC.Class_Code = P_ClassCode 
                AND DEPCLACC.AccType    = P_AccType
                AND DEPCLACC.Class_Stat = "1"
                AND DEPCLACC.LocCod     = P_LocCod  NO-LOCK NO-ERROR.
IF NOT AVAILABLE DEPCLACC THEN DO:
   P_Return = "*** ERROR ***".
   RETURN.
END.    
ASSIGN P_ClassGl = DEPCLACC.Class_Gl.

IF DEPCLACC.GL_Detail = NO THEN DO:
    FIND CODES WHERE CODES.Tbl_Name = "DEPDiv" 
                 AND CODES.Code     = STRING(P_DivCod,"99")
                 NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        
        ASSIGN P_ClassGL = SUBSTRING(P_CLassGL,1,5) + CODES.Frn_Full.
        ASSIGN LI_GL = INTEGER(P_ClassGL).
            RUN LIB\Ckgld.p(INPUT-OUTPUT LI_Gl).
    
        ASSIGN P_CLassGl = STRING(LI_GL).
    
        FIND CHART WHERE CHART.Gl_No = P_ClassGl NO-LOCK NO-ERROR.
        IF NOT AVAILABLE CHART THEN DO:
            ASSIGN P_Return = "*** ERROR ***".
            RETURN.
        END.
        ELSE ASSIGN P_Return  = "".
    
    END.
    ELSE DO:
        P_Return = "*** ERROR ***".
        RETURN.
    END.
END.

RETURN.
/* EOF lib\GetClassGl.p */
