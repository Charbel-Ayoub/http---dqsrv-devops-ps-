/*      File: util\incl\DumpTT.i
     Purpose: Dump TEMP-TABLE
  Parameters: hBuffer  = TEMP-TABLE Buffer Handle
              tth      = TEMP-TABLE Handle
              lTrailer = TRUE to Dump Trailer Information
              cOutput  = Dump Output File
*/
PROCEDURE DumpTT:
DEF INPUT PARAMETER hBuffer AS HANDLE NO-UNDO.
DEF INPUT PARAMETER tth AS HANDLE NO-UNDO.
DEF INPUT PARAMETER cOption AS CHAR NO-UNDO.
DEF INPUT PARAMETER cFieldsList AS CHAR NO-UNDO.
DEF INPUT PARAMETER cOutput AS CHAR NO-UNDO.

DEF VAR hQuery  AS HANDLE NO-UNDO.
DEF VAR hField  AS HANDLE NO-UNDO.

DEF VAR lFirst   AS LOGICAL   NO-UNDO.
DEF VAR iField   AS INT   NO-UNDO.
DEF VAR iNumber  AS INT   NO-UNDO.
DEF VAR iExtent  AS INT   NO-UNDO.
DEF VAR iBack    AS INT   NO-UNDO.
DEF VAR iTrailer AS INT   NO-UNDO.
DEF VAR cTimeStamp AS CHAR NO-UNDO.
DEF VAR nRecords   AS DECIMAL DECIMALS 0 INITIAL 0 NO-UNDO.
DEF VAR lTrailer AS LOG NO-UNDO.
DEF VAR lHeader AS LOG NO-UNDO.
DEF VAR cHeader AS CHAR NO-UNDO.
DEF VAR cLabel  AS CHAR NO-UNDO.
DEF VAR cHdrVal AS CHAR NO-UNDO.

DO:
/*    MESSAGE hBuffer "Valid?" VALID-HANDLE(hBuffer) SKIP  */
/*        tth "Valid?" VALID-HANDLE(tth) SKIP              */
/*        "Name:" hBuffer:NAME SKIP                        */
/*        "#Fields:" hBuffer:NUM-FIELDS.                   */
   cLabel = "N".
   IF NUM-ENTRIES(cOption, ".") > 1 THEN DO:
      ASSIGN cLabel = ENTRY(2, cOption, ".")
          cOption = ENTRY(1, cOption, ".").
   END.
   IF cOption = "T" THEN lTrailer = YES.
   ELSE IF cOption = "H" THEN lHeader = YES.

   CREATE QUERY hQuery.

   hQuery:SET-BUFFERS(hBuffer).
   hQuery:QUERY-PREPARE('FOR EACH ':u + hBuffer:NAME + ' NO-LOCK':u).
   hQuery:QUERY-OPEN().
   hQuery:GET-FIRST().
   
   ASSIGN iNumber = hBuffer:NUM-FIELDS
       cTimeStamp = STRING(YEAR( TODAY),"9999") + "/"
                 + STRING(MONTH(TODAY),"99") + "/"
                 + STRING(DAY(  TODAY),"99") + "-" 
                 + STRING(TIME,"HH:MM:SS").
   OUTPUT TO VALUE(cOutput) NO-ECHO NO-MAP.
   EXPORT ?.
   iBack = SEEK(OUTPUT) - 1.
   SEEK OUTPUT TO 0.
   lFirst   = TRUE.
   IF lHeader THEN DO:
       DO iField = 1 TO iNumber:
          hField = hBuffer:BUFFER-FIELD(iField).
          IF hField:DATA-TYPE = "recid":u THEN NEXT.
          IF cFieldsList <> "" AND 
             LOOKUP(hField:NAME, cFieldsList) = 0 THEN NEXT.
          IF lFirst THEN
             lFirst = FALSE.
          ELSE DO:
             SEEK OUTPUT TO SEEK(OUTPUT) - iBack.
             PUT CONTROL ' ':u.
          END.
          cHdrVal = hField:NAME.
          IF cLabel = "L" THEN DO:
             cHdrVal = (IF hField:COLUMN-LABEL = ? OR
                           hField:COLUMN-LABEL = ""
                           THEN hField:LABEL 
                           ELSE hField:COLUMN-LABEL).
          END.
          IF hField:EXTENT > 1 THEN DO iExtent = 1 TO hField:EXTENT:
             IF iExtent > 1 THEN DO:
                SEEK OUTPUT TO SEEK(OUTPUT) - iBack.
                PUT CONTROL ' ':u.
             END.
             EXPORT cHdrVal + "[" + TRIM(STRING(iExtent)) + "]".
          END.
          ELSE
             EXPORT cHdrVal.
       END.
   END.

   DO WHILE hBuffer:AVAILABLE:
      ASSIGN nRecords = nRecords + 1.
        lFirst   = TRUE.
      DO iField = 1 TO iNumber:
        hField = hBuffer:BUFFER-FIELD(iField).
        IF hField:DATA-TYPE = "recid":u THEN NEXT.
        IF cFieldsList <> "" AND 
           LOOKUP(hField:NAME, cFieldsList) = 0 THEN NEXT.
        IF lFirst THEN
          lFirst = FALSE.
        ELSE DO:
          SEEK OUTPUT TO SEEK(OUTPUT) - iBack.
          PUT CONTROL ' ':u.
        END.
        IF hField:EXTENT > 1 THEN DO iExtent = 1 TO hField:EXTENT:
           IF iExtent > 1 THEN DO:
              SEEK OUTPUT TO SEEK(OUTPUT) - iBack.
              PUT CONTROL ' ':u.
           END.
           EXPORT hField:BUFFER-VALUE(iExtent).
        END.
        ELSE
           EXPORT hField:BUFFER-VALUE.
      END.
      hQuery:GET-NEXT().
   END.

   IF lTrailer THEN DO:
       PUT UNFORMATTED ".":u SKIP.
       iTrailer = SEEK(OUTPUT).
       PUT UNFORMATTED
           "PSC":u SKIP
           "filename=":u hBuffer:TABLE SKIP
           "records=":u  STRING(nRecords,"9999999999999":u) SKIP
           "ldbname=":u  hBuffer:DBNAME SKIP
           "timestamp=":u cTimeStamp SKIP
           "numformat=":u ASC(SESSION:NUMERIC-SEPARATOR) ",":u ASC(SESSION:NUMERIC-DECIMAL-POINT) SKIP
           "dateformat=":u SESSION:DATE-FORMAT "-":u SESSION:YEAR-OFFSET SKIP
           "map=NO-MAP":u SKIP
           "cpstream=":u SESSION:CPSTREAM SKIP
           ".":u SKIP
           STRING(iTrailer,"9999999999":u) SKIP.
   END.

   OUTPUT CLOSE.
   hQuery:QUERY-CLOSE().
   DELETE OBJECT hQuery.
END.
END PROCEDURE.
