/*    File: lib\WrapStr.p
   Purpose: Wrap a given String using Specified Length and Indentation.
*/

DEF INPUT        PARAMETER PI_Length  AS INT NO-UNDO.
DEF INPUT        PARAMETER PI_Indent  AS INT  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_String  AS CHAR NO-UNDO.

DEF VAR iLength AS INT  NO-UNDO.
DEF VAR iBreak  AS INT  NO-UNDO.
DEF VAR iPos    AS INT  NO-UNDO.
DEF VAR cString AS CHAR NO-UNDO.
DEF VAR CRLF    AS CHAR NO-UNDO.
DEF VAR cLine   AS CHAR NO-UNDO.
DEF VAR iLine   AS INT  NO-UNDO.
DEF VAR iSkip   AS INT  NO-UNDO.
DEF VAR iIndent AS INT  NO-UNDO.

/*
DEF VAR LC_PolicyNo     AS CHAR NO-UNDO.
DEF VAR LC_Inception    AS CHAR NO-UNDO.
DEF VAR LC_EndInception AS CHAR NO-UNDO.
DEF VAR LC_Expiry       AS CHAR NO-UNDO.
DEF VAR LC_Issued       AS CHAR NO-UNDO.
DEF VAR LC_CurShort     AS CHAR NO-UNDO.
DEF VAR LC_CurLong      AS CHAR NO-UNDO.
DEF VAR LC_PolicyHolder AS CHAR NO-UNDO.
DEF VAR LC_Insured      AS CHAR NO-UNDO.
DEF VAR LC_CompanyShort AS CHAR NO-UNDO.
DEF VAR LC_CompanyLong  AS CHAR NO-UNDO.
*/

/* MESSAGE PC_String "L:" LENGTH(PC_String). */
DO WITH FRAME MAIN-FRAME:
   ASSIGN CRLF    = chr(13) + chr(10)
          iLength = LENGTH(TRIM(PC_String))
          cString = REPLACE(TRIM(PC_String), CRLF, "|")
          cString = REPLACE(cString, CHR(13), "|")
          cString = REPLACE(cString, CHR(10), "|")
          iLine   = PI_Length
          iIndent = PI_Indent.
   IF iLength <= iLine THEN DO:
      ASSIGN PC_String = TRIM(PC_String).
      IF INDEX(cString,"|") > 0 THEN
         ASSIGN cString   = TRIM(cString) + FILL(" ", (iLine - iLength + 1))
                PC_String = ""
                iLength   = iLine + 1.
   END.
   ELSE
      ASSIGN PC_String = "".
   
   DO WHILE iLength > iLine:
      ASSIGN cLine = TRIM(SUBSTR(cString,1,iLine))
             iPos  = INDEX(cLine,"|").
      IF iPos > 0 THEN DO:
         ASSIGN iPos  = (IF iPos > 2 THEN (iPos - 1) ELSE 1)
                iSkip = 1.
      END.
      ELSE DO:
         ASSIGN iPos   = iLine
                iSkip  = 1
                iBreak = 0.
         FIND-BREAK:
         DO WHILE iBreak = 0:
            iBreak = INDEX(" ,.;:?!)", SUBSTR(cLine,iPos,1)).
            IF iBreak > 0 THEN DO:
               IF (iPos < iLine AND iPos > 2 AND
                   INDEX("0123456789-+", SUBSTR(cLine,(iPos - 1),1)) = 0 AND
                   INDEX("0123456789-+", SUBSTR(cLine,(iPos + 1),1)) = 0)
                  THEN LEAVE FIND-BREAK.
                  ELSE iBreak = 0.
            END.
            iPos = iPos - 1.
            IF iPos = 0 THEN DO:
               /* MESSAGE iPos SKIP
                 cString SKIP
                 "Line:" cLine. */
               LEAVE FIND-BREAK.
            END.
         END.
      END.
      IF iPos = 0 THEN DO:
         iPos = INDEX(cString, "|") - 1.
         IF iPos < 0 THEN iPos = iLine.
         /* MESSAGE "I'm Outside the Loop now!" SKIP
                 "iPos:" iPos. */
      END.
      IF SUBSTR(cLine,1,1) <> "|" THEN
         ASSIGN PC_String = PC_String + CRLF +
                            (IF PC_String = "" THEN "" ELSE FILL(" ", iIndent)) +
                            SUBSTR(cLine,1,iPos).
      ELSE
         ASSIGN PC_String = PC_String + CRLF.
      ASSIGN cString = TRIM(SUBSTR(cString, (iPos + iSkip)))
             iLength = LENGTH(cString).
      IF iLength <= iLine THEN DO:
         /* MESSAGE PC_String SKIP(1)
                    "R:" cString. */
         cString = TRIM(cString).
         IF INDEX(cString,"|") = 0 THEN DO:
            ASSIGN PC_String = PC_String + CRLF + FILL(" ", iIndent) + TRIM(cString)
                   iLength = 0.
         END.
         ELSE DO:
            ASSIGN cString = cString + FILL(" ", (iLine - iLength + 1))
                   iLength = iLine + 1.
         END.
      END.
   END.
   /* MESSAGE PC_String. */
   IF SUBSTR(PC_String,1,2) = CRLF THEN
      PC_String = SUBSTR(PC_String,3).
   PC_String = REPLACE(PC_String, (CRLF + CRLF), CRLF).
   /*
   PC_String = REPLACE(PC_String, ("<skipline>" + CRLF), CRLF).
   PC_String = REPLACE(PC_String, ("<PolicyNo>"), CRLF).
   */
END.
RETURN "".

