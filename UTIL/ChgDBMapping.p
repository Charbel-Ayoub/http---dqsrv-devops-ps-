DEF VAR cParams    AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.
DEF VAR cParamKey  AS CHAR NO-UNDO.
DEF VAR lOK        AS LOG  NO-UNDO.
lOK = no.
MESSAGE "ATTENTION!" SKIP(1)
        "This Program must Run on the TEST Database" SKIP
        "AFTER Copying it from the REAL Database, and" SKIP
        "PRIOR to giving Access to the Users." SKIP(1) 
        "Note that ALL Users must have the following" SKIP(1)
        "Mapping set:            T:   mis\TestFiles" SKIP(1)
        "Sure you want to Proceed?" SKIP(1)
    VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
   TITLE "Changing the Test Dtaabase Mapping..."
  UPDATE lOK.
IF NOT lOK THEN DO:
   MESSAGE "Database Mapping was NOT CHANGED!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN.
END.
cParams = "_DOCUMENTS-DIR,_LOG-FILES-DIR,_SUPPORT-FILES".
DO i = 1 TO 3:
   cParamKey = ENTRY(i, cParams).
   FIND CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI"
                AND CODES.Code = cParamKey 
                EXCLUSIVE-LOCK NO-WAIT.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Missing Parameter" i
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   ENTRY(2,CODES.Eng_Full, "=") = "T" + SUBSTR(ENTRY(2,CODES.Eng_Full, "="),2).
END.
MESSAGE "OK, Database Mapping was CHANGED from Q: to T:" SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
RETURN.
