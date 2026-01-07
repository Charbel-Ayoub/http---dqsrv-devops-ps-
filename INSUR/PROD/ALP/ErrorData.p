DEF INPUT           PARAMETER   Pi_Serno    AS int      NO-UNDO.
DEF INPUT           PARAMETER   PC_TYPE     AS CHAR     NO-UNDO.
DEF INPUT-OUTPUT    PARAMETER   PC_MSG      AS CHAR     NO-UNDO.


DEF VAR LI_retry    AS INT INIT 0 NO-UNDO.

DEF VAR LL_WORK AS LOG NO-UNDO.
DEF VAR LC_rectype   AS CHAR NO-UNDO.
DEF BUFFER B-POLSPCL FOR POLSPCL.
/*DEF BUFFER B-POLCOM  FOR POLCOM.*/

        assign LC_rectype = "9".
        IF LENGTH(PC_TYPE) = 2 AND INDEX("AUV",SUBSTR(PC_TYPE,1,1) ) > 0 THEN DO:
           ASSIGN LC_rectype = SUBSTR(PC_TYPE,2,1)
                  PC_TYPE    = SUBSTR(PC_TYPE,1,1).
        END.

/*        FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = Pi_Serno NO-LOCK NO-ERROR.
 *         IF NOT AVAILABLE B-POLCOM THEN RETURN "".*/
        CASE PC_TYPE:
            WHEN "U" OR WHEN "A" THEN DO:
                REPL-POL:
                DO TRANSACTION
                    ON ERROR  UNDO, RETURN "ERROR"
                    ON ENDKEY UNDO, RETURN "ERROR"
                    ON STOP   UNDO, RETURN "ERROR"
                    ON QUIT   UNDO, RETURN "ERROR":
                    IF RETRY THEN DO:
                       li_retry = li_retry + 1.
                       if li_retry > 100 then do:
                          UNDO repl-POL, return "Could not Update Records, at least one record locked".
                       end.
                    END.
                    FIND FIRST B-POLSPCL WHERE B-POLSPCL.Pol_SerNo = Pi_Serno
                                           AND B-POLSPCL.RecType  = LC_rectype
                                           AND B-POLSPCL.RecNo    = 1 EXCLUSIVE NO-WAIT NO-ERROR.
                    IF NOT AVAILABLE B-POLSPCL THEN DO:
                       IF LOCKED B-POLSPCL THEN UNDO, RETRY.
                       IF PC_MSG <> "" THEN DO:
                            CREATE B-POLSPCL.
                            ASSIGN B-POLSPCL.Pol_SerNo = Pi_Serno
                                   B-POLSPCL.RecType  = LC_rectype
                                   B-POLSPCL.RecNo    = 1
                                   B-POLSPCL.UserDefined = YES.
                       END.
                    END.
                    IF AVAILABLE B-POLSPCL THEN DO:
                       IF PC_TYPE = "U" THEN
                          ASSIGN B-POLSPCL.Details = PC_MSG.
                       IF PC_TYPE = "A" THEN
                          ASSIGN B-POLSPCL.Details = B-POLSPCL.Details + PC_MSG.
                    END.
                END.
            END.
            OTHERWISE DO:
                FIND FIRST B-POLSPCL WHERE B-POLSPCL.Pol_SerNo = Pi_Serno
                                       AND B-POLSPCL.RecType  = LC_rectype
                                       AND B-POLSPCL.RecNo    = 1 NO-LOCK NO-ERROR.
                PC_MSG = (IF AVAILABLE B-POLSPCL THEN B-POLSPCL.Details ELSE "").
            END.
        END.
RETURN "".
