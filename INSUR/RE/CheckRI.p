/*   File: insur\re\CheckRI.p
  Purpose: Check R/I Paths by Class of Business
*/   
{incl\sysvar.i}
DEF VAR LC_Msg      AS CHAR NO-UNDO.
DEF VAR LC_PathSeq  AS CHAR NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LD_Expiry   AS DATE NO-UNDO.
DEF VAR LI_Err      AS INT  NO-UNDO.
DEF STREAM R-STREAM.

OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "RIPERR.PRN") PAGED PAGE-SIZE 66 NO-ECHO.
DISPLAY STREAM R-STREAM
        "Checking R/I Paths as at"   AT 30
        TODAY FORMAT "99/99/9999" SKIP(1)
   WITH FRAME AAA NO-LABELS NO-BOX WIDTH 132 STREAM-IO.
FOR EACH CLOFBUS NO-LOCK:
    ASSIGN LC_Msg  = ""
           LC_PathSeq = CLOFBUS.Class_Code + "-"
           LD_Date = ?
           LD_Expiry = ?.
    FIND FIRST RIPATH WHERE RIPATH.Class_Code = CLOFBUS.Class_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE RIPATH THEN 
       ASSIGN LC_PathSeq = LC_PathSeq + "???"
              LC_Msg = "NO PATH WAS FOUND".
    ELSE DO:
       ASSIGN LC_PathSeq = LC_PathSeq + STRING(RIPATH.Path_Seq,"999")
              LD_Date = RIPATH.Path_Date
              LD_Expiry = DATE(MONTH(RIPATH.Path_Date), DAY(RIPATH.Path_Date), YEAR(RIPATH.Path_Date) + 1) - 1.
       IF RIPATH.ActivePath = no THEN LC_Msg = "NOT ACTIVE".
       ELSE DO:
          IF LD_Expiry < DATE(01,01,YEAR(TODAY)) THEN
             LC_Msg = "OLD PATH".
       END.
    END.
    IF LC_Msg <> "" THEN DO:
       ASSIGN LI_Err = LI_Err + 1.
       DISPLAY STREAM R-STREAM
               LC_PathSeq   AT 8  LABEL "R/I Path"  FORMAT "X(8)"
               CLOFBUS.Class_Desc LABEL "Class of Business" 
               LD_Date            LABEL "Effective" FORMAT "99/99/9999"
               LD_Expiry          LABEL "Expiry"    FORMAT "99/99/9999"
               LC_Msg             LABEL "Error Message" FORMAT "X(20)"
          WITH FRAME XXX 30 DOWN NO-BOX WIDTH 132 STREAM-IO.
    END.
END.
IF LI_Err > 0 THEN DO:
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           LI_Err       AT 8 FORMAT ">>>,>>9" 
           "Error(s) Found." SKIP(1)
           "NOTE: You'll not be able to Write Business in All above Listed Classes." AT 8
      WITH FRAME ZZZ NO-LABELS NO-BOX WIDTH 132 STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.
   MESSAGE LI_Err "Error(s) Found in R/I Paths!"
      VIEW-AS ALERT-BOX ERROR.
   RUN SysLog IN DQ-LIB1 ("R/I PATHS CHECKED *** " + TRIM(STRING(LI_Err,">>>,>>9")) + " Error(s) Found ***").
   RETURN (GC_Dir + "RIPERR.PRN").
END.
OUTPUT STREAM R-STREAM CLOSE.
RUN SysLog IN DQ-LIB1 ("R/I PATHS CHECKED W/O ERROR.").
RETURN "".
