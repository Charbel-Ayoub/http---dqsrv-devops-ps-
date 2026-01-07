CASE pAction:
     WHEN "Open" THEN DO:
          PUT STREAM {&OutFile} TagReturn('', {&FileName}) FORMAT "X(50)" SKIP.
          RETURN "".
      END.
     WHEN "Close" THEN DO:
          PUT STREAM {&OutFile} TagReturn('/', {&FileName}) FORMAT "X(50)" SKIP.
          RETURN "".
      END.
END CASE.
TABLE-LOOP:
DO TRANSACTION:
  FIND _file WHERE _file-name = {&FileName} NO-LOCK NO-ERROR.
  IF NOT AVAILABLE _file THEN DO:
     UNDO TABLE-LOOP,  RETURN "NO-TABLE".
  END.
  &IF DEFINED(TEST) NE 0 &THEN
  OUTPUT stream {&OutFile} to c:\test.xml.
  &ENDIF
  FOR EACH _FIELD OF _FILE NO-LOCK BY _Order:
      AllFields = AllFields + "," + TableName + "." + _FIELD._FIELD-NAME.
  END.
  IF AllFields <> "" THEN AllFields = SUBSTR(AllFields,2).

  ASSIGN nFields = NUM-ENTRIES({&Fields}).
  DO i = 1 TO nFields:
     ASSIGN cField = ENTRY(i, {&Fields})
            cField = (IF NUM-ENTRIES(cField, ".") < 2 
                         THEN ({&FileName} + ".")
                         ELSE "") + 
                     cField
            FieldPlace = LOOKUP(cField, AllFields).
     IF FieldPlace = 0 THEN DO:
        UNDO TABLE-LOOP,  RETURN ("FIELD-" + ENTRY(i,{&Fields}) + "-UNKNOWN").
     END.
     ASSIGN FieldName [i] = cField
            FieldValue[i] = ENTRY(FieldPlace, {&Records}, ",").
  END.

  PUT STREAM {&OutFile} TagReturn('', {&FileName}) FORMAT "X(50)" SKIP.
  DO i = 1 TO nFields:
     LastVar = TagReturn('', FieldName[i]) + " " + 
                  TRIM(FieldValue[i]) + " " +
               TagReturn('/', FieldName[i]).
     PUT STREAM {&OutFile} LastVar SKIP.
  END.
  PUT STREAM {&OutFile} TagReturn('/', {&FileName}) FORMAT "X(50)" SKIP.
END.
RETURN "".
