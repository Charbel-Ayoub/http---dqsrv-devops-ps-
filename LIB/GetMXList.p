/* =======================================================================
      FILE: lib\GetMXList.p
   PURPOSE: Get Exclusion List of Surgical Procedures & Medical Treatments
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Code AS CHAR NO-UNDO.        /* Exclusion Code */
DEF OUTPUT PARAMETER P_List AS CHAR NO-UNDO.

DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR LI_Work       AS INT    NO-UNDO.
DEF VAR i             AS INT    NO-UNDO.
DEF VAR k             AS INT    NO-UNDO.
DEF VAR j             AS INT    NO-UNDO.
DEF VAR cActCode      AS CHAR   NO-UNDO.
DEF VAR nMedActs      AS INT    NO-UNDO.

FIND MEDEXCL WHERE MEDEXCL.ExclCode = P_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE MEDEXCL THEN DO:
   P_List = "".
   RETURN "ERROR".
END.
ASSIGN P_List = MEDEXCL.ExclMedActs.

IF MEDEXCL.ExclMedCases <> "" THEN DO:   /* Any Medical Cases? */
   ASSIGN LI_Work = NUM-ENTRIES(MEDEXCL.ExclMedCases).
   DO i = 1 TO LI_Work:
      LC_Work = ENTRY(i, MEDEXCL.ExclMedCases).
      FIND MEDCASE WHERE MEDCASE.CaseCode = LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE MEDCASE THEN DO:
         nMedActs = NUM-ENTRIES(MEDCASE.CaseMedActs).
         DO j = 1 TO nMedActs:
            cActCode = ENTRY(j, MEDCASE.CaseMedActs).
            IF LOOKUP(cActCode, MEDEXCL.ExclExceptions) = 0 AND
               LOOKUP(cActCode, p_List) = 0 THEN
               P_List = P_List + "," + cActCode.
         END.
      END.
   END.
END.

IF SUBSTR(P_List,1,1) = "," THEN
   P_List = SUBSTR(P_List,2).
  
RETURN "".

/* EOF lib\GetMXList.p */
