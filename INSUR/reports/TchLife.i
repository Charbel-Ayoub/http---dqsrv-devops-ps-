/* File: insur\reports\TchLife.i */

PROCEDURE PROC-SMALIFE:
DEF VAR LC_PolicyTerm    AS CHAR NO-UNDO.
DEF VAR LL_PrintDuty     AS LOG  NO-UNDO.
DEF VAR LC_Duty          AS CHAR NO-UNDO.
DEF VAR LI_Age           AS INT  NO-UNDO.
DEF VAR LC_Consider      AS CHAR NO-UNDO.
DEF VAR LD_LastAgeDate   AS DATE NO-UNDO.

    FIND SMALIFE WHERE SMALIFE.POL_SERNO = POLCOM.POL_SERNO 
                   AND SMALIFE.SMA_No = 1 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMALIFE THEN RETURN "ERROR".
    FIND PROFESSION WHERE PROFESSION.PROF_CODE = SMALIFE.PROF_CODE NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PROFESSION THEN ASSIGN LC_FOUND = "NO".
    FIND LOCATION WHERE LOCATION.LOC_CODE = SMALIFE.LOC_CODE NO-LOCK NO-ERROR.
        IF NOT AVAILABLE LOCATION THEN ASSIGN LC_FOUND = "NO".
    CASE GC_CoDir:
         WHEN "AROPE" OR
         WHEN "NISR"  THEN DO:
              ASSIGN LL_PrintDuty  = no
                     LC_Duty       = ""
                     LC_PolicyTerm = TRIM(STRING(SMALIFE.POLTERM)) + " YEARS) " +
                                     " PAYABLE OVER: " + 
                                     TRIM(STRING(SMALIFE.PAYTERM)) + " YEARS.".
              RUN lib\Get-Age.p (SMALIFE.InsDOB, SMALIFE.Inception, PRODUCT.AgeMode,
                                 OUTPUT LI_Age).
         END.
         OTHERWISE DO:
              ASSIGN LL_PrintDuty  = yes
                     LC_Duty       = (IF GC_CoDir = "ADIR" THEN "DUTY/mil" ELSE "+Rat/mil")
                     LC_PolicyTerm = TRIM(STRING(SMALIFE.POLTERMMONTHS)) + " MONTHS (" +
                                     TRIM(STRING(SMALIFE.POLTERM)) + " YEARS) " +
                                     "PAYABLE OVER: " + 
                                     TRIM(STRING(SMALIFE.PAYTERM)) + " YEARS.".
              ASSIGN LD_LastAgeDate = (IF SMALIFE.LastAgeDate = ? THEN SMALIFE.Inception ELSE SMALIFE.LastAgeDate)
                     LC_Consider    = SMALIFE.LastAgeConsidered.
              RUN lib\Get-Age.p (SMALIFE.InsDOB, LD_LastAgeDate, PRODUCT.AgeMode,
                                 OUTPUT LI_Age).
         END.
    END CASE.
    IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 24) THEN RUN NEW-PAGE.
    DISPLAY STREAM R-STREAM        
            SKIP(1)
            "SUBJECT MATTER ASSURED"         AT {&L-MARGIN}
            "======================"         AT {&L-MARGIN}
            "GENDER        :" AT {&L-MARGIN}
               "[" + SMALIFE.GENDER + "]" FORMAT "X(3)"
               "  DOB:" SMALIFE.INSDOB FORMAT "99/99/9999" 
               "  Age:" WHEN GC_CoDir = "ADIR"
                  LI_Age FORMAT ">9" WHEN GC_CoDir = "ADIR"
            "PROFESSION    :"       AT {&L-MARGIN} 
               "[" + SMALIFE.LIFECLASS + "]" FORMAT "X(5)"
               PROF_DESC         FORMAT "X(45)"
            "LOCATION      :"       AT {&L-MARGIN}
               LATIN_NAME        FORMAT "X(45)"
               "__ U/W REQUIREMENTS __" TO 116
            "INCEPTION     :"       AT {&L-MARGIN}
               SMALIFE.INCEPTION
               "   EXPIRY:" SMALIFE.EXPIRY
               "DOC: " + ENTRY(1,POLCOM.UWReq) FORMAT "X(22)" TO 116
            "POLICY TERM   :" AT {&L-MARGIN}
               LC_PolicyTerm FORMAT "X(45)"
              "REC: " + ENTRY(2,POLCOM.UWReq) FORMAT "X(22)" TO 116
            /* "  STATUS: [" SMALIFE.INSSTATUS "]" */
        WITH FRAME REP-D61 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
    DOWN STREAM R-STREAM WITH FRAME  REP-D61.

    DISPLAY STREAM R-STREAM        
            SKIP(1)
            "CLASS %SI SUM INSURED(SI) RATE/MIL" AT 30
                                                LC_Duty
                                                        "SUBS %     NET PREMIUM N  O  T  E  S"
            "----- --- --------------- -------- -------- ------ --------------- --------------------" AT  30
            "DEATH COVER   :"       AT {&L-MARGIN}
               "[" + SMALIFE.DEATHCOVER + "]" FORMAT "X(4)" AT 31
               "100"
               SMALIFE.DEATHSI    FORMAT ">>>,>>>,>>>,>>9"
               SMALIFE.DthRate    FORMAT ">>>9.999"
               SMALIFE.DutyRate   FORMAT ">>>9.999" WHEN LL_PrintDuty AND SMALIFE.DutyRate > 0
               SMALIFE.SBDthRate  FORMAT ">>9.99"   WHEN SMALIFE.SBDthRate > 0
               SMALIFE.DeathPrem     FORMAT ">>>,>>>,>>>,>>9" AT 81 
               "(including Riders)" WHEN (SMALIFE.PTDRate > 0) OR (SMALIFE.PPDRate > 0)
            "  - PTD       :"     AT {&L-MARGIN}
               STRING((SMALIFE.PTDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               SMALIFE.PTDPctSI   AT 36 FORMAT ">>9"   WHEN SMALIFE.PTDPctSI > 0
               SPACE(17)
               SMALIFE.PTDRate       FORMAT ">>>9.999" WHEN SMALIFE.PTDPctSI > 0
               SMALIFE.PTDDutyRate   FORMAT ">>>9.999" WHEN LL_PrintDuty AND SMALIFE.PTDDutyRate > 0
               SMALIFE.SBPTDRate     FORMAT ">>9.99"  WHEN SMALIFE.SBPTDRate > 0
            "  - PPD       :"     AT {&L-MARGIN}
               STRING((SMALIFE.PPDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               "   " AT 36
               SPACE(17)
               SMALIFE.PPDRate       FORMAT ">>>9.999" WHEN SMALIFE.PPDRate > 0
               SMALIFE.PPDDutyRate   FORMAT ">>>9.999" WHEN LL_PrintDuty AND SMALIFE.PPDDutyRate > 0
               SMALIFE.SBPPDRate     FORMAT ">>9.99"  WHEN SMALIFE.SBPPDRate > 0
            "ACCIDENT DEATH:"       AT {&L-MARGIN}
               "[" + SMALIFE.AccClass + "]" FORMAT "X(4)" AT 31
               SMALIFE.ACCPCTSI  AT 36 FORMAT ">>9"   WHEN SMALIFE.AccPctSI > 0
               SMALIFE.AccSI         FORMAT ">>>,>>>,>>>,>>9" WHEN SMALIFE.AccSI > 0
               SMALIFE.AccDthRate    FORMAT ">>>9.999" WHEN SMALIFE.AccDthRate > 0
               SMALIFE.SBAccRate     FORMAT ">>9.99"  WHEN SMALIFE.SBAccRate > 0
               SMALIFE.ACCPREM       FORMAT ">>>,>>>,>>>,>>9" AT 81 WHEN SMALIFE.ACCPREM > 0
               "(including Riders)" WHEN (SMALIFE.AccPTDRate > 0) OR (SMALIFE.AccPPDRate > 0)
            "  - PTD       :"     AT {&L-MARGIN}
               STRING((SMALIFE.AccPTDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               "   " AT 36
               SPACE(17)
               SMALIFE.AccPTDRate    FORMAT ">>>9.999" WHEN SMALIFE.AccPTDRate > 0
            "  - PPD       :"     AT {&L-MARGIN}
               STRING((SMALIFE.AccPPDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               "   "              AT 36
               SPACE(17)
               SMALIFE.AccPPDRate    FORMAT ">>>9.999" WHEN SMALIFE.AccPPDRate > 0
            "WAR DEATH     :"       AT {&L-MARGIN}
               "[" + SMALIFE.WARCOVER + "]" FORMAT "X(4)" AT 31
               SMALIFE.WARPCTSI  AT 36 FORMAT ">>9"   WHEN SMALIFE.WarPctSI > 0
               SMALIFE.WarSI         FORMAT ">>>,>>>,>>>,>>9" WHEN SMALIFE.WarSI > 0
               SMALIFE.WarDthRate    FORMAT ">>>9.999" WHEN SMALIFE.WarDthRate > 0
               SPACE(10)
               SMALIFE.SBWarRate     FORMAT ">>9.99"  WHEN SMALIFE.SBWarRate > 0
               SMALIFE.WarPREM       FORMAT ">>>,>>>,>>>,>>9" AT 81 WHEN SMALIFE.WarPREM > 0
               "(including Riders)" WHEN (SMALIFE.WarPTDRate > 0) OR (SMALIFE.WarPPDRate > 0)
            "  - PTD       :"     AT {&L-MARGIN}
               STRING((SMALIFE.WarPTDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               "   "              AT 36
               SPACE(17)
               SMALIFE.WarPTDRate    FORMAT ">>>9.999" WHEN SMALIFE.WarPTDRate > 0
            "  - PPD       :"     AT {&L-MARGIN}
               STRING((SMALIFE.WarPPDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               "   "              AT 36
               SPACE(17)
               SMALIFE.WarPPDRate    FORMAT ">>>9.999" WHEN SMALIFE.WarPPDRate > 0
            "WAIVER OF PRM.:"       AT {&L-MARGIN}
               "[" + STRING(SMALIFE.WOPCOVER,"X/") + "]" FORMAT "X(4)" AT 31
               "   "                AT 36
               SPACE(17)
               SMALIFE.WoPRate       FORMAT ">>>9.999" WHEN SMALIFE.WoPRate > 0
               SMALIFE.WoPPREM       FORMAT ">>>,>>>,>>>,>>9" AT 81 WHEN SMALIFE.WoPPREM > 0
            "--------------"        AT {&L-MARGIN}
            "---------------" AT 81
            "TOTAL NET     :"       AT {&L-MARGIN}
            SMALIFE.TOTALPREM     FORMAT ">>>,>>>,>>>,>>9" AT 81
       WITH FRAME REP-D61A WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
  DOWN STREAM R-STREAM WITH FRAME  REP-D61A.
RETURN "".
END PROCEDURE.
