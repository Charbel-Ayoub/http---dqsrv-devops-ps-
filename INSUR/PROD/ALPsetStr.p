DEF INPUT  PARAMETER PC_PROD     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_STR      AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_VARID    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_VARKEY   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_VALUE    AS CHAR NO-UNDO.


DEF VAR LI_RELKEY AS INT  NO-UNDO.
DEF VAR LC_RELVAL AS CHAR NO-UNDO.
DEF BUFFER B-alparams FOR alparams.
DEF BUFFER B-ALPSTR   FOR ALPSTR.
DEF VAR LI_RETRY AS INT NO-UNDO.


        FIND ALPARAMS WHERE ALPARAMS.VARID = PC_VARID NO-LOCK NO-ERROR. 
        IF NOT AVAILABLE ALPARAMS THEN RETURN "ERROR".
        ASSIGN LI_RELKEY = 0
               LC_RELVAL = "".
        CASE ALPARAMS.Category:
           WHEN "T" THEN DO:
           END.
           WHEN "F" THEN DO:
                FIND B-alparams WHERE B-alparams.ParamKey = alparams.RelatedKey NO-LOCK NO-ERROR.
                IF NOT AVAILABLE B-alparams THEN RETURN "ERROR".
                IF B-alparams.TABLEKey <> 0 THEN DO:
                    LI_RELKEY = B-alparams.TABLEKey.
                    FIND B-alparams WHERE B-alparams.ParamKey = LI_RELKEY NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE B-alparams THEN RETURN "ERROR".
                    LC_RELVAL = PC_VARKEY.
                END.
           END.
           OTHERWISE RETURN "".
        END.
        FIND ALPSTR WHERE ALPSTR.Product    = PC_Prod
                      AND ALPSTR.Str_no     = PI_STR
                      AND ALPSTR.TABLEKey = LI_RELKEY
                      AND ALPSTR.TABLEValue   = LC_RELVAL
                      AND ALPSTR.ParamKey   = ALPARAMS.ParamKey NO-LOCK NO-ERROR.
        IF AVAILABLE ALPSTR THEN DO:
            REPL-STR:
            DO TRANSACTION
               ON ERROR  UNDO REPL-STR, RETURN "ERROR"
               ON ENDKEY UNDO REPL-STR, RETURN "ERROR"
               ON QUIT   UNDO REPL-STR, RETURN "ERROR"
               ON STOP   UNDO REPL-STR, RETURN "ERROR":
               IF RETRY THEN DO:
                  ASSIGN LI_RETRY = LI_RETRY + 1.
                  IF LI_RETRY > 1000 THEN DO:
                     MESSAGE "Another User is Locking the strategy needed." SKIP
                              "I've Retried " STRING(LI_RETRY,">>>9") "times." 
                              "Please, Retry your Operation Sometimes Later." SKIP(1)
                         VIEW-AS ALERT-BOX WARNING.
                     UNDO REPL-STR, RETURN "ERROR".
                  END.
               END.
               FIND B-ALPSTR WHERE RECID(B-ALPSTR) = RECID(ALPSTR) EXCLUSIVE NO-WAIT NO-ERROR.
               IF AVAILABLE B-ALPSTR THEN DO:
                  ASSIGN B-ALPSTR.VarValue = PC_VALUE.
               END.
               ELSE DO:
                  IF LOCKED B-ALPSTR THEN UNDO REPL-STR, RETRY.
                  ELSE UNDO REPL-STR, RETURN "ERROR".
               END.
               IF ALPARAMS.Category = "T" THEN DO:
                /*...........*/
               END.
            END.
        END.                      
RETURN "".
