/*   File: insur\GetRISeq.p
  Purpose: Get R/I Path Sequence having:
           - a Class of Business and
           - a Date
*/
DEF INPUT  PARAMETER PC_Class   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PD_Date    AS DATE NO-UNDO.
DEF INPUT  PARAMETER PI_UndYr   AS INT  NO-UNDO.
DEF OUTPUT PARAMETER PI_PathSeq AS INT  NO-UNDO.

DEF VAR LD_Expiry   AS DATE NO-UNDO.

DEF SHARED VAR GC_CoDir AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.

FIND FIRST RIPATH WHERE RIPATH.Class_Code = PC_Class  AND RIPATH.Und_Year = PI_UndYr NO-LOCK NO-ERROR.
IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".

IF RIPATH.UY_Based OR PD_Date = ? THEN DO:
   FIND FIRST RIPATH WHERE RIPATH.Class_Code = PC_Class 
                       AND RIPATH.Und_Year   = PI_UndYr NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPATH THEN DO:
      CASE GC_CoDir: 
           WHEN "Arope" THEN DO:
              IF PC_Class = "LIF" THEN DO:
                 FIND FIRST RIPATH WHERE RIPATH.Class_Code = PC_Class
                                     AND RIPATH.Und_Year  <= PI_UndYr NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".
              END.
              ELSE DO:
                 RETURN "ERROR".
              END.
            END.
           WHEN "Adir"  THEN DO:
              IF PC_Class = "SOS" THEN DO:
                 FIND FIRST RIPATH WHERE RIPATH.Class_Code = PC_Class NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".
              END.
              ELSE DO:
                 RETURN "ERROR".
              END.
            END.
           WHEN "SNA"  OR
           WHEN "Nisr" THEN DO:
              IF PC_Class = "EAG" THEN DO:
                 FIND LAST RIPATH WHERE RIPATH.Class_Code = PC_Class
                                     AND RIPATH.Und_Year  >= PI_UndYr NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".
              END.
              ELSE DO:
                 RETURN "ERROR".
              END.
            END.
           OTHERWISE DO:
              RETURN "ERROR".
           END.
      END CASE.
   END.
   ASSIGN PI_PathSeq = RIPATH.Path_Seq.
   RETURN "".
END.
IF NOT RIPATH.ActivePath and RIPATH.Und_Year = year(today) THEN DO:
   FIND FIRST RIPATH WHERE RIPATH.Class_Code = PC_Class 
                       AND RIPATH.ActivePath = yes NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".
END.
IF RIPATH.Und_Year = year(today) THEN DO:
LD_Expiry = DATE(MONTH(RIPATH.Path_Date), DAY(RIPATH.Path_Date), YEAR(RIPATH.Path_Date) + 1) - 1.
IF LD_Expiry < DATE(01,01,YEAR(TODAY)) THEN RETURN "ERROR". end.
ASSIGN PI_PathSeq = RIPATH.Path_Seq.
RETURN "".
/* eof insur\GetRISeq.p */
