PROCEDURE LogPatch:
DEF INPUT PARAMETER PC_Log AS CHAR NO-UNDO.
DEF VAR LL_FLAG AS LOG INIT TRUE NO-UNDO.
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   FIND CODES WHERE CODES.TBL_NAME = "_PATCHES"
                AND CODES.CODE     = "_00000"    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RETURN "ERROR".
   END.
   CASE PC_Log:
       WHEN "Create" THEN DO:
           IF CODES.ENG_Short <> "Started" THEN LL_FLAG = FALSE.
           FIND P-CODES WHERE P-CODES.TBL_NAME = "_PATCHES"
                          AND P-CODES.CODE     = "_" + string(PI_VERSION,"99999")    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE P-CODES THEN DO:
              IF LOCKED P-CODES THEN RETURN "ERROR".
              CREATE P-CODES.
              ASSIGN P-CODES.TBL_NAME  = "_PATCHES"
                     P-CODES.CODE      = "_" + string(PI_VERSION,"99999")
                     P-CODES.ENG_FULL  = {&PatchTitle}
                     P-CODES.ENG_Short = "Started"
                     .
           END.
           P-CODES.Arb_FULL  = P-CODES.Arb_FULL + "|" +
                               STRING(TODAY,"99/99/9999") + ";" +
                               STRING(TIME,"HH:MM") + ";" +
                               STRING(GI_USERNO).
           IF {&PatchNeedsBckup} THEN DO:
              ASSIGN CODES.Frn_Short = "Backup"
                     P-CODES.Frn_Short = "Backup".
           END.
       END.
    WHEN "Ended" THEN DO:
        FIND P-CODES WHERE P-CODES.TBL_NAME = "_PATCHES"
                       AND P-CODES.CODE     = "_" + string(PI_VERSION,"99999")    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE P-CODES THEN DO:
           RETURN "ERROR".
        END.
        P-CODES.ENG_Short = "Ended".
        P-CODES.Arb_FULL  = P-CODES.Arb_FULL + ";" +
                            STRING(TIME,"HH:MM").
    END.
   END CASE.
   IF NOT LL_FLAG THEN DO:
       ASSIGN CODES.ENG_Short = PC_Log.
   END.
END.
FIND CODES WHERE CODES.TBL_NAME = "_PATCHES"
             AND CODES.CODE     = "_00000"   NO-LOCK NO-ERROR.

RETURN "".
END PROCEDURE.

PROCEDURE CheckVersion:
IF PI_VERSION <> {&PatchVersion} THEN DO:
   RETURN "Wrong Version:(" + STRING(PI_VERSION) + "-" + STRING({&PatchVersion}) + ")".
END.
RETURN "".
END PROCEDURE.

PROCEDURE CheckBackup:
DEF VAR ll_continue AS LOG NO-UNDO.
IF {&PatchNeedsBckup} THEN DO:
   MESSAGE "A Backup is required for this Patch !!!" SKIP
           "Did you Backup you Database?" VIEW-AS ALERT-BOX BUTTONS YES-NO
           UPDATE ll_continue.
   IF NOT ll_continue THEN RETURN "System needs Backup".
END.
RETURN "".
END PROCEDURE.
