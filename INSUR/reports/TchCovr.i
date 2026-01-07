/* File: insur\reports\TchCovr.i */
PROCEDURE INS-COVERS:
  DEF VAR LC_Deduct   AS CHAR NO-UNDO.
  RUN NEW-PAGE-COV.
  FOR EACH POLATM   WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO NO-LOCK,
      EACH COVERAGE WHERE COVERAGE.COVER   = POLATM.COVER NO-LOCK,
      EACH PRODTMPL WHERE PRODTMPL.PRODUCT = POLCOM.PRODUCT 
                      AND PRODTMPL.STR_NO  = POLCOM.STR_NO 
                      AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK
      BREAK BY POLATM.SMA_No
            BY PRODTMPL.Order:
      ASSIGN LC_COVDESC   = CAPS((IF POLCOM.LANG = "0" THEN COVERAGE.ENG_DESC 
                                     ELSE (IF POLCOM.LANG = "1" 
                                              THEN COVERAGE.FRN_DESC 
                                              ELSE COVERAGE.ARB_DESC)))
             LC_COVCOD  = POLATM.COVER
             LD_SUMINS  = POLATM.SI_AMT
             LD_RATE    = POLATM.PRM_RATE
             LD_COVP    = POLATM.ANNCVRPREM
             LC_CLASSCODE = (IF MAIN_COVER THEN PRODTMPL.CLASS_CODE ELSE "").
             LC_Deduct  = "".
      IF POLATM.Deduct_Mode > "0" THEN DO:
         IF POLATM.Deduct_Pct > 0 THEN
            ASSIGN LC_Deduct  = STRING(POLATM.Deduct_Pct,">>9%") +
                                (IF POLATM.Deduct_Mode = "1" 
                                    THEN "(EEL)" 
                                    ELSE "(SI) " ).
         ELSE
            ASSIGN LC_Deduct = (IF POLATM.Deduct_Min = 0 THEN "    ---- " ELSE "     EEL").
         ASSIGN LC_Deduct = LC_Deduct + 
                            (IF POLATM.Deduct_Min = 0 
                                THEN "      ----" 
                                ELSE STRING(POLATM.Deduct_Min,">>>,>>>,>>9")).
      END.
      IF LINE-COUNTER (R-STREAM) >= LI_PageSize THEN RUN NEW-PAGE-COV.
      DISPLAY STREAM R-STREAM 
               POLATM.SMA_No AT {&L-MARGIN} FORMAT ">9" WHEN FIRST-OF(POLATM.SMA_No)
               PRODTMPL.Order FORMAT "X(3)"
               LC_COVCOD    FORMAT "X(5)"
               LC_COVDESC   FORMAT "X(30)"
               LD_SUMINS    FORMAT ">>>,>>>,>>>,>>9" 
               (IF PRODTMPL.SAR_Formula = "0" THEN "+" ELSE "") FORMAT "X(1)"
               LD_RATE      FORMAT ">>>9.999"       WHEN LD_RATE > 0
               LD_COVP      FORMAT ">>>,>>>,>>9.99" 
               LC_Deduct    FORMAT "X(20)"
         WITH FRAME REP-D6 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
      DOWN STREAM R-STREAM WITH FRAME REP-D6.
      IF LAST-OF(POLATM.SMA_No) THEN
         DOWN STREAM R-STREAM WITH FRAME REP-D6.
  END. /*FOR EACH*/            
RETURN "".
END PROCEDURE.
