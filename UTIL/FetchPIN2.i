/*    File: util\FetchPIN2.i {1} {2} {3}
   Purpose: Fetch PIN in Passed TABLE
 Arguments: {1} TABLE Name
            {2} PINFiledName (w/o Table name)
            {3} Additional PINFieldName
            {4} Display #Records each {4}
*/
    
    ASSIGN cTable = "{1}"
           LI_NbrRead = 0
           LI_Created = 0
           LC_Running = "Fetching " + cTable + ", Please Wait...".
    RUN LogMsg(ENTRY(1,LC_Running), YES).
    DISPLAY LC_Running LI_NbrRead WITH FRAME Dialog-Frame.
    FOR EACH {1} FIELDS ({2} {3}) NO-LOCK:
        PROCESS EVENTS.
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE.
        END.
        ASSIGN LI_NbrRead = LI_NbrRead + 1.
        IF (LI_NbrRead MODULO {4}) = 0 THEN
           DISPLAY LI_NbrRead WITH FRAME Dialog-Frame.
        IF {1}.{2} > 0 THEN DO:
           RUN CheckPIN ({1}.{2}, RECID({1}), cTable).
        END.
        RUN CheckPIN ({1}.{3}, RECID({1}), cTable).
    END.
    RUN LogMsg("   Done - #Records Read: " + TRIM(STRING(LI_NbrRead)) +
                  " Created: " + (IF LI_Created > 0 THEN TRIM(STRING(LI_Created)) ELSE "None"), YES).
    IF LL_Halted THEN DO:
       ASSIGN LC_Running = "Process was Interrupted by User.".
       RUN LogMsg(LC_Running, YES).
       DISPLAY LC_Running WITH FRAME Dialog-Frame.
       RETURN "ERROR".
    END.

