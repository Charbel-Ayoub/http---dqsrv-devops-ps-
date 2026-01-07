/*  File: lib\UStructure.p
 Purpose: Maintain a Structure with the Following Format:
          Code1:V11,V12,...|Code2:V21,V22,...|...|Coden:Vn1,Vn2,...
          where in the Above Structure we have:
            |  as  cMainDelim
            :  as  cEntryDelim and
            ,  as  cValueDelim
    Note: IF ENTRY(2,pEntry,cEntryDelim) = "" THEN DELETE ENTRY.
 Used in: insur\PolRICes.w
          insur\prod\MedGulf\TLA-DE.w
*/
DEF INPUT PARAMETER pEntry      AS CHAR NO-UNDO.
DEF INPUT PARAMETER cMainDelim  AS CHAR NO-UNDO.
DEF INPUT PARAMETER cEntryDelim AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER cStructure AS CHAR NO-UNDO.

DEF VAR cString  AS CHAR NO-UNDO.
DEF VAR cEntryCode AS CHAR NO-UNDO.
DEF VAR i        AS INT NO-UNDO.
DEF VAR iPos     AS INT NO-UNDO.
DEF VAR cFirstSegment AS CHAR NO-UNDO.
DEF VAR cLastSegment  AS CHAR NO-UNDO.


DO WITH FRAME MAIN-FRAME:
   IF INDEX(pEntry,cMainDelim) > 0 THEN DO:
      MESSAGE "ATTENTION Developer - Invalid Character in Entry String!" SKIP(1)
              "Should Not Contain the" cMainDelim "character!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF NUM-ENTRIES(pEntry, cEntryDelim) <> 2 THEN DO:
      MESSAGE "ATTENTION Developer - Invalid Entry Stucture!" SKIP(1)
              "Must be a 2 Entries delimited by the " cEntryDelim "character!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   cEntryCode = ENTRY(1, pEntry, cEntryDelim).
   FIND CODES WHERE CODES.Tbl_Name = "_RI-SPECIAL-ACCEPT"
                AND CODES.Code = cEntryCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "ATTENTION Developer - Invalid Entry Code:" cEntryCode SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF cStructure = "" THEN DO:
      cStructure = pEntry.
      RETURN "".
   END.
   ASSIGN iPos = INDEX(cStructure, cEntryCode).
   IF iPos = 0 THEN DO:  /* New Entry Code - Add it */
      cStructure = cStructure + cMainDelim + pEntry.
      RETURN "".
   END.
   IF iPos = 1 THEN DO:
      ASSIGN cFirstSegment = ""
             cLastSegment  = cStructure.
   END.
   ELSE DO:
      ASSIGN cFirstSegment = SUBSTR(cStructure, 1, (iPos - 2))
             cLastSegment  = SUBSTR(cStructure,iPos).
   END.
   IF ENTRY(2,pEntry,cEntryDelim) = "" THEN DO:
      iPos = INDEX(cLastSegment, "|").
      
IF iPos = 0 THEN DO:
         cLastSegment = "".
      END.
      ELSE DO:
         cLastSegment = SUBSTR(cLastSegment, (iPos + 1)).
      END.
   END.
   ELSE DO:
      ASSIGN ENTRY(1, cLastSegment, cMainDelim) = pEntry.
   END.
   IF cFirstSegment <> "" THEN DO:
      
IF cLastSegment <> "" THEN DO:
         ASSIGN cStructure = cFirstSegment + cMainDelim + cLastSegment.
      END.
      ELSE DO:
         ASSIGN cStructure = cFirstSegment.
      END.
   END.
   ELSE
 DO:
      ASSIGN cStructure = cLastSegment.
   END.
END.
RETURN "".
/* lib\UStructure.p */
