/* File: insur\claims\MedIndex.i */
DEF VAR cIndex    AS CHAR NO-UNDO.
DEF VAR nEntries  AS INT  NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.

   IF CLAIMS.MedIndex <> "" AND
      CLAIMS.MedIndex <> ? THEN DO:
      ASSIGN cIndex = ""
             nEntries = NUM-ENTRIES(CLAIMS.MedIndex, " ").
      DO i = 1 TO nEntries:
         cIndex = cIndex + chr(10) + STRING(i,">>9") + " [" + ENTRY(i, CLAIMS.MedIndex, " ") + "]".
      END.
      cIndex = SUBSTR(cIndex,2).
      MESSAGE cIndex SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "Medical Index Entries:".
   END.
