FUNCTION AreControlsRegistered
         RETURNS LOGICAL (INPUT ChrObjectList AS CHARACTER):

    DEFINE VARIABLE logRC      AS LOGICAL    NO-UNDO INITIAL True.
    DEFINE VARIABLE intCnt     AS INTEGER    NO-UNDO.
    DEFINE VARIABLE hdlCheckIt AS COM-HANDLE NO-UNDO.

    DO intCnt = 1 TO NUM-ENTRIES(chrObjectList):
        CREATE VALUE(ENTRY(intCnt,chrObjectList)) hdlCheckIt NO-ERROR.
        IF ERROR-STATUS:ERROR = False THEN
            RELEASE OBJECT hdlCheckIt NO-ERROR.
        ELSE
            ASSIGN logRC = False.
            /*
             *
             * You can put code here to do more in-depth handling
             * of the fact that the object is not registered.
             *
             * One idea is to attempt to locate and register the
             * control using regsvr32.exe (assuming that it exists
             * on the users system).
             */
    END.

    RETURN logRC.

END FUNCTION.

