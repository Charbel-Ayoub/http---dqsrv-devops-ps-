/*  File: util\DblTableSMA.i
 Purpose: Clean SMA Tables using POLCOM.Pol_SerNo
*/
       /* SMAMVI */
       DEF VAR LI_SMARec AS INT NO-UNDO.
       LI_SMARec = 0.
       FOR EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo 
                         AND SMAMVI.PIN       = PI_OrgPIN NO-LOCK
           ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
           ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
           ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
           ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
           FIND B-SMAMVI WHERE RECID(B-SMAMVI) = RECID(SMAMVI) 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE B-SMAMVI THEN UNDO CLEAN-PIN, RETURN "ERR-SMAMVI".
           ASSIGN B-SMAMVI.PIN = PI_NewPIN
                  LI_SMARec = LI_SMARec + 1.
       END.
       IF LI_SMARec > 0 THEN DO:
          LC_Msg = "- Table SMAMVI " + TRIM(STRING(LI_SMARec)) + " Record(s) Changed".
          DISPLAY STREAM DblStream 
                  LC_Msg AT 15
             WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       END.

       /* SMALIFE */
       LI_SMARec = 0.
       FOR EACH SMALIFE WHERE SMALIFE.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND SMALIFE.PIN       = PI_OrgPIN NO-LOCK
           ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
           ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
           ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
           ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
           FIND B-SMALIFE WHERE RECID(B-SMALIFE) = RECID(SMALIFE) 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE B-SMALIFE THEN UNDO , RETURN "ERR-SMALIFE".
           ASSIGN B-SMALIFE.PIN = PI_NewPIN
                  LI_SMARec = LI_SMARec + 1.
       END.
       IF LI_SMARec > 0 THEN DO:
          LC_Msg = "- Table SMALIFE " + TRIM(STRING(LI_SMARec)) + " Record(s) Changed".
          DISPLAY STREAM DblStream 
                  LC_Msg AT 15
             WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       END.

       /* NOTES: Add Here any SMATable that is PIN Related */
