/*  File: util\CheckIMS.p
  Author: N. Salloum
 Purpose: Check whether All Required IMS Parameters are Defined
          and
          Crash Protection is ENABLED
          BEFORE ALLOWING IMS USERS TO ACCESS THE APPLICATION
*/

{incl\sysvar.i}

DEF VAR cType AS CHAR NO-UNDO.
DEF VAR cValue AS CHAR NO-UNDO.
DEF VAR cErrors AS CHAR NO-UNDO.
DEF VAR nErrors AS INT NO-UNDO.
DEF VAR nLines AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cLine AS CHAR NO-UNDO.

/* MAKE SURE THAT ALL IMS REQUIRED PARAMETERS ARE DEFINED */

    FOR EACH CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI"
                     AND ENTRY(1, CODES.Frn_Short) = "M" NO-LOCK:
        ASSIGN cValue = TRIM(ENTRY(2,CODES.Eng_Full, "="))
               cType  = ENTRY(1,CODES.Eng_Short).
        IF (LOOKUP(cType, "Chr,Log,Dat") > 0 AND
            (cValue = "" OR cValue = ?)) OR
           (LOOKUP(cType, "Int,Dec") > 0 AND
            (DECIMAL(cValue) = 0 OR cValue = ?)) THEN DO:
           ASSIGN nErrors = nErrors + 1
                  cErrors = cErrors + "|" + 
                            " - Parameter: " + CODES.Eng_Full + "    MISSING/INVALID".
        END.
    END.

/* CHECK THAT THE IMS DATABASE IS RUNNING WITH ENABLED CRASH PROTECTION */
    FIND FIRST _startup NO-LOCK NO-ERROR.
    IF NOT AVAILABLE _startup THEN DO:
        ASSIGN nErrors = nErrors + 1
               cErrors = cErrors + "|" + 
                         " - Startup Parameters Record was Not Found!".
    END.
    ELSE DO:
        /* _Startup-CrashProt = 1   ENABLED */
        IF _startup._Startup-CrashProt <> 1 THEN DO:
            ASSIGN nErrors = nErrors + 1
                   cErrors = cErrors + "|" + 
                             " - Database Started with: CRASH PROTECTION DISABLED (-i).".
        END.
    END.
/* If at least 1 Error was Found:
   1) Show User the Error(s) Report
   2) Return "QUIT" to the Calling Procedure. 
*/
    IF nErrors > 0 THEN DO:
        ASSIGN nErrors = 0
               nLines = NUM-ENTRIES(cErrors, "|").
        OUTPUT TO "c:\IMS\IMS-Errors.prn".
        DISPLAY SKIP(1)
                "ATTENTION " + CAPS(GC_UserID) AT 5 FORMAT "X(50)" SKIP(1)
                "Today:" AT 5 TODAY FORMAT "99/99/9999" 
                          "Time:" STRING(TIME, "HH:MM:SS") SKIP(1)
                "THE FOLLOWING LISTED ERRORS NEED TO BE CORRECTED" AT 5  SKIP
                "BEFORE ACCESSING THE IMS APPLICATION." AT 5  SKIP(1)
            WITH FRAME ERR-HDR DOWN NO-BOX NO-LABEL WIDTH 200.
        DO i = 1 TO nLines:
            cLine = ENTRY(i, cErrors, "|").
            IF cLine = "" THEN NEXT.
            nErrors = nErrors + 1.
            DISPLAY nErrors AT 5 COLUMN-LABEL "Error#"  FORMAT ">>>>>9"
                    cLine COLUMN-LABEL "Description" FORMAT "X(88)"
                WITH FRAME ERR-FRAME DOWN STREAM-IO NO-BOX WIDTH 200.
            DOWN 1 WITH FRAME ERR-FRAME.
        END.
        OUTPUT CLOSE.
        RUN util\ViewFilD.w ("c:\IMS\IMS-Errors.prn").
        RETURN "ERROR".
    END.


RETURN "".
