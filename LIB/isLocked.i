/**********************
 *  lib\isLocked.i
 *
 * To check is polcom in use
 *
 *    {1} polcom buffer
 *    {2} pol_serno
 ***********************/
    DO TRANSACTION ON ERROR  UNDO, RETURN "ERROR"
                   ON STOP   UNDO, RETURN "ERROR"
                   ON QUIT   UNDO, RETURN "ERROR"
                   ON ENDKEY UNDO, RETURN "ERROR":
       FIND {1} WHERE {1}.POL_SERNO = {2} EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE {1} THEN DO:
          IF LOCKED {1} THEN RETURN "Locked by Another User - " + STRING({2}).
                             ELSE RETURN "Record Not Found - " + STRING({2}).
       end.
    END.
    FIND {1} WHERE {1}.POL_SERNO = {2} share-lock no-wait NO-ERROR.
