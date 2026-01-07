
DEF INPUT PARAMETER pDir  AS CHAR NO-UNDO.
DEF INPUT PARAMETER pType AS CHAR NO-UNDO.

DEF SHARED VAR cIncludeExt AS CHAR NO-UNDO.
DEF SHARED TEMP-TABLE T-DIR NO-UNDO
    FIELD Dir  AS CHAR LABEL "R" FORMAT "X(1)"
    FIELD DirName AS CHAR LABEL " Parent" FORMAT "X(35)"
    FIELD File AS CHAR LABEL " FileName" FORMAT "X(50)"
    FIELD Type AS CHAR LABEL " Type" FORMAT "X(1)"
    FIELD AbsName AS CHAR LABEL " Absolute Name" FORMAT "X(35)"
    FIELD Size AS INT  LABEL " Size/Bytes" FORMAT ">>>,>>>,>>9"
    FIELD LUpdate AS CHAR LABEL " Last Update" FORMAT "X(20)"
    FIELD O-Size AS INT  LABEL " Size/Bytes" FORMAT ">>>,>>>,>>9"
    FIELD O-LUpdate AS CHAR LABEL " Last Update" FORMAT "X(20)"
    FIELD CStatus AS CHAR LABEL " Status" FORMAT "X(3)"
    INDEX T-DIR Dir DirName Type File.

DEF STREAM I-STREAM.
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR cAbsName   AS CHAR NO-UNDO.
DEF VAR cAttribute AS CHAR NO-UNDO.
DEF VAR cExt       AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.
DEF VAR cDirName   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   INPUT STREAM I-STREAM FROM OS-DIR(pDir) NO-ECHO.
   REPEAT:
      IMPORT STREAM I-STREAM 
             cFileName
             cAbsName
             cAttribute.
      IF cFileName = "." OR
         cFileName = ".." THEN NEXT.
      IF cAttribute <> "D" THEN DO:
         i = R-INDEX(cFileName, ".").
         IF i = 0 THEN NEXT.
         cExt = SUBSTR(cFileName, (i + 1)).
         IF LOOKUP(cExt, cIncludeExt) = 0 THEN NEXT.
         i = R-INDEX(cAbsName, "\").
         IF i = 0 THEN NEXT.
         cDirName = SUBSTR(cAbsName, 1, (i - 1)).
         CREATE T-DIR.
         ASSIGN T-DIR.Dir = PType
                T-DIR.DirName = LC(cDirName)
                T-DIR.File = LC(cFileName)
                T-DIR.Type = cAttribute
                T-Dir.AbsName = LC(cAbsName)
                .
      END.
      ELSE DO:
         RUN util\LoadDir.p (cAbsName, pType).
      END.
   END.
   INPUT STREAM I-STREAM CLOSE.
END.
RETURN.
