/*   File: insur\UPolSpcl.p
  Purpose: Update POLSPCL based on POLATM and Cover Based Special
           Clauses, Conditions and Exclusions PRODSPCL.IncludeRef = "2"
*/

DEF INPUT PARAMETER PI_PolSerNo     AS INT      NO-UNDO.
DEF INPUT PARAMETER PC_Product      AS CHAR     NO-UNDO.

DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LC_Clist        AS CHAR     NO-UNDO.
DEF VAR LC_Addlist      AS CHAR     NO-UNDO.
DEF VAR i               AS INT      NO-UNDO.

ASSIGN LC_CList = "".
FOR EACH POLATM   WHERE POLATM.Pol_SerNo = PI_PolSerNo NO-LOCK,
    EACH PRODSPCL WHERE PRODSPCL.Product = PC_Product 
                    AND PRODSPCL.IncludeRef = "2"  /* Cover Based */
                    AND LOOKUP(POLATM.Cover, PRODSPCL.CoversList) > 0 NO-LOCK
    BREAK BY PRODSPCL.RecType
    ON ERROR  UNDO, RETURN "ERROR":
    IF FIRST-OF (PRODSPCL.RecType) THEN DO:
       LC_CList = "".
    END.
    IF LOOKUP(PRODSPCL.GCondRef, LC_CList) = 0 THEN
       LC_CList = LC_CList + "," + PRODSPCL.GCondRef.
    IF LAST-OF (PRODSPCL.RecType) THEN DO:
       LC_CList = SUBSTR(LC_CList,2).
       IF LC_CList <> "" THEN DO:
          FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = PI_PolSerNo
                         AND POLSPCL.RecType     = PRODSPCL.RecType
                         AND POLSPCL.RecNo       = 1
                         AND POLSPCL.UserDefined = no EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLSPCL THEN DO:
             CREATE POLSPCL.
             ASSIGN POLSPCL.Pol_SerNo   = PI_PolSerNo
                    POLSPCL.RecType     = PRODSPCL.RecType
                    POLSPCL.RecNo       = 1
                    POLSPCL.UserDefined = no.
                    POLSPCL.Details     = "".
          END.
          LC_AddList = "".
          DO i = 1 TO NUM-ENTRIES(LC_CList):
             LC_Work = ENTRY(i, LC_CList).
             IF LOOKUP(LC_Work, POLSPCL.Details) = 0 THEN
                LC_AddList = LC_AddList + "," + LC_Work.
          END.
          IF LC_AddList <> "" THEN
             POLSPCL.Details = POLSPCL.Details + 
                               (IF POLSPCL.Details <> "" THEN "," ELSE "") +
                               SUBSTR(LC_AddList,2).
       END.
    END.
END.
RETURN "".

/* eof insur\UPolSpcl.p */
