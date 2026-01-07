/*    File: acc\SemaPred.p
   Purpose: Check a Semaphore Predecessors
*/
DEF INPUT  PARAMETER  PC_SemaTable   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER  PC_Semaphore   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER  PD_Date        AS DATE NO-UNDO.
DEF OUTPUT PARAMETER  PL_Ready       AS LOG  NO-UNDO.

DEF VAR LC_EOMSema   AS CHAR     NO-UNDO.
DEF VAR LC_Work      AS CHAR     NO-UNDO.
DEF VAR LI_Work      AS INT      NO-UNDO.
DEF VAR LI_Date      AS INT      NO-UNDO.
DEF VAR LI_SemaDate  AS INT      NO-UNDO.
DEF VAR LC_SemaDate  AS CHAR     NO-UNDO.
DEF VAR i            AS INT      NO-UNDO.

ASSIGN PL_Ready = no.

IF PC_Semaphore = "" THEN DO:
   LC_EOMSema = "".
   FOR EACH CODES WHERE CODES.Tbl_Name = PC_SemaTable
                    AND CODES.Eng_Short <> "N/A" NO-LOCK:
       ASSIGN LC_EOMSema = LC_EOMSema + "," + CODES.Code.
   END.
   IF LC_EOMSema = "" THEN DO:
      MESSAGE "Semaphores of:" PC_SemaTable "are Missing!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_EOMSema = SUBSTR(LC_EOMSema,2).
END.
ELSE DO:
   FIND CODES WHERE CODES.Tbl_Name = PC_SemaTable
                AND CODES.Code     = PC_Semaphore NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Semaphore:" PC_SemaTable "/" PC_Semaphore "is Missing!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF CODES.Frn_Full = "" THEN DO:
      PL_Ready = yes.
      RETURN "".
   END.
   ASSIGN LC_EOMSema = CODES.Frn_Full.
END.
ASSIGN LI_Date = YEAR(PD_Date) * 100 + MONTH(PD_Date)
       LI_Work = NUM-ENTRIES(LC_EOMSema).
DO i = 1 TO LI_Work:
   LC_Work = ENTRY(i, LC_EOMSema).
   FIND CODES WHERE CODES.Tbl_Name = "_SEMAPHORES"
                AND CODES.Code     = LC_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Semaphore" LC_Work "is Missing!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF CODES.Arb_Short = "N/A" THEN NEXT.
   ASSIGN LI_SemaDate = INTEGER(ENTRY(2,CODES.Eng_Full,"/")) * 100 + 
                        INTEGER(ENTRY(1,CODES.Eng_Full,"/"))
          LC_SemaDate = CODES.Eng_Full.
  IF LI_SemaDate < LI_Date THEN DO:
     FIND CODES WHERE CODES.Tbl_Name = "_EOM-SEMAPHORES"
                  AND CODES.Code     = LC_Work NO-LOCK NO-ERROR.
     MESSAGE "The Process:" CODES.Eng_Full SKIP
             "was Last Executed for:" LC_SemaDate SKIP(1)
             "You must Run it for the Current Month" SKIP
             "     Before Running this Process!" 
        VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
  END.
END.
ASSIGN PL_Ready = yes.
RETURN "".
