/*    File: insur\claims\UMedIndex.p
   Purpose: Update Medical Claim Word Index
*/

DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEF INPUT  PARAMETER piEntry  AS INT   NO-UNDO.
DEF INPUT  PARAMETER pcEntry  AS CHAR  NO-UNDO.

DEF SHARED VAR GC_CoDir  AS CHAR NO-UNDO.

DEF VAR cEntry      AS CHAR NO-UNDO.

ASSIGN cEntry = ENTRY(piEntry, CLAIMS.MedIndex, " ") NO-ERROR.
IF ERROR-STATUS:ERROR THEN RETURN "ERROR".
ENTRY(piEntry, CLAIMS.MedIndex, " ") = pcEntry.
RETURN "".

/* eof insur\claims\UMedIndex.p */
