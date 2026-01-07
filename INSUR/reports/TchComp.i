/* File: insur\reports\TchComp.i */
PROCEDURE POL-COMPONENTS:
DEF VAR LC_POLSPCL  AS CHAR NO-UNDO.
DEF VAR LC_CompDesc AS CHAR NO-UNDO.
DEF VAR LC_UpTo     AS CHAR NO-UNDO.
DEF VAR j           AS INT  NO-UNDO.
DEF VAR Y           AS INT  NO-UNDO.
    RUN NEW-PAGE-SPCL.
    FOR EACH POLSPCL WHERE POLSPCL.POL_SERNO = POLCOM.POL_SERNO 
                       AND POLSPCL.RECTYPE <= "Z" NO-LOCK
        BREAK BY POLSPCL.RECTYPE:
        IF FIRST-OF(POLSPCL.RECTYPE) THEN DO:
           IF NOT LL_Developer AND
              POLSPCL.RECTYPE > "9" THEN LEAVE.
           CASE POLSPCL.RECTYPE:
                WHEN "1" THEN LC_POLSPCL = "- SPECIAL CONDITIONS:".
                WHEN "2" THEN LC_POLSPCL = "- SPECIAL CLAUSES:".
                WHEN "3" THEN LC_POLSPCL = "- EXCLUSIONS:".
                WHEN "4" THEN LC_POLSPCL = "- PAYMENT NOTES:".
                WHEN "5" THEN LC_POLSPCL = "- MEDICAL NOTES:".
                WHEN "6" THEN LC_POLSPCL = "- U/W NOTES:".
                WHEN "7" THEN LC_POLSPCL = "- SPECIAL PROVISIONS:".
                WHEN "8" THEN LC_POLSPCL = "- BENEFICIARY(IES):".
                WHEN "9" THEN LC_POLSPCL = "- ERRORS:".
                OTHERWISE     LC_POLSPCL = "- DEVELOPER (" + POLSPCL.RECTYPE + "):".
           END CASE.     
           IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 2) THEN DO:
              RUN NEW-PAGE.
           END.
           DISPLAY STREAM R-STREAM 
                   LC_POLSPCL AT {&L-MARGIN} FORMAT "X(23)" 
              WITH FRAME REP-D21 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
           DOWN STREAM R-STREAM WITH FRAME REP-D21.
        END.
        IF NOT LL_Developer THEN DO:
           IF POLSPCL.RECTYPE > "9" THEN NEXT.
           IF LL_ExternalCopy THEN DO:
              IF POLSPCL.RECTYPE < "4" OR
                 (POLSPCL.RECTYPE = "7" AND
                  POLSPCL.RecNo > 1) THEN X = 0.
              ELSE NEXT.
           END.
        END.

        IF NOT UserDefined THEN DO:
           ASSIGN X = NUM-ENTRIES(DETAILS,",").
           DO i = 1 TO X:
              ASSIGN LC_PSCLCOD = ENTRY(I,DETAILS,",").
              FIND GENCOND WHERE GENCOND.RECTYPE = POLSPCL.RECTYPE 
                              AND GENCOND.GCONDREF = LC_PSCLCOD NO-LOCK NO-ERROR.
              IF LINE-COUNTER (R-STREAM) >= LI_PageSize THEN DO:
                 RUN NEW-PAGE.
                 DISPLAY STREAM R-STREAM 
                         LC_POLSPCL AT {&L-MARGIN} FORMAT "X(23)" 
                         "(CONT'D)"
                    WITH FRAME REP-D21A WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
                 DOWN STREAM R-STREAM WITH FRAME REP-D21A.
              END.
              IF AVAILABLE GENCOND THEN DO:
                 ASSIGN LC_CompDesc = (IF POLCOM.LANG = "0" THEN GENCOND.ENGNAME 
                                          ELSE IF POLCOM.LANG = "1" THEN GENCOND.FRNNAME 
                                                  ELSE GENCOND.ARBNAME).
              END.
              ELSE DO:
                 LC_CompDesc = "*** ERROR - Component Not Found! ***".
              END.
              ASSIGN P_POSITION = 80
                     P_STRING   = LC_CompDesc.
              RUN lib\StringCut.p (P_POSITION, INPUT-OUTPUT P_STRING).
              Y = NUM-ENTRIES(P_STRING,"|").
              DO j = 1 TO Y:
                 LC_STRCUT = ENTRY(j,P_STRING,"|").
                 IF LINE-COUNTER (R-STREAM) >= LI_PageSize THEN DO:
                    RUN NEW-PAGE.
                    DISPLAY STREAM R-STREAM 
                            LC_POLSPCL AT {&L-MARGIN} FORMAT "X(23)" 
                            "(CONT'D)"
                       WITH FRAME REP-D21B0 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
                    DOWN STREAM R-STREAM WITH FRAME REP-D21B0.
                 END.
                 DISPLAY STREAM R-STREAM 
                         "."         AT 12 WHEN j = 1
                         LC_PSCLCOD        FORMAT "X(20)" WHEN j = 1
                         LC_StrCut         FORMAT "X(80)"
                    WITH FRAME REP-D71 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
                 DOWN STREAM R-STREAM WITH FRAME REP-D71.
              END.
           END.
        END.
        ELSE DO:
           ASSIGN P_POSITION = 100
                  P_STRING   = POLSPCL.DETAILS.
           RUN lib\StringCut.p (P_POSITION, INPUT-OUTPUT P_STRING).
           X = NUM-ENTRIES(P_STRING,"|").
           DO i = 1 TO X:
              LC_STRCUT = ENTRY(i,P_STRING,"|").
              IF LINE-COUNTER (R-STREAM) >= LI_PageSize THEN DO:
                 RUN NEW-PAGE.
                 DISPLAY STREAM R-STREAM 
                         LC_POLSPCL AT {&L-MARGIN} FORMAT "X(23)" 
                         "(CONT'D)"
                    WITH FRAME REP-D21B WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
                 DOWN STREAM R-STREAM WITH FRAME REP-D21B.
              END.
              DISPLAY STREAM R-STREAM 
                      "."       AT 12 WHEN i = 1 
                      LC_STRCUT       FORMAT "X(100)"
                 WITH FRAME REP-D71A WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
              DOWN STREAM R-STREAM WITH FRAME REP-D71A.
           END.                       
        END.     
    END.   
RETURN "".
END PROCEDURE.
