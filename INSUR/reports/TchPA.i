/* File: insur\reports\TchPA.i */

PROCEDURE PROC-SMAPA:
    FIND SMAPA WHERE SMAPA.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMAPA THEN RETURN "ERROR".
    FIND PROFESSION WHERE PROFESSION.PROF_CODE = SMAPA.PROF_CODE NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PROFESSION THEN ASSIGN LC_FOUND = "NO".
    FIND LOCATION WHERE LOCATION.LOC_CODE = SMAPA.LOC_CODE  NO-LOCK NO-ERROR.
        IF NOT AVAILABLE LOCATION THEN ASSIGN LC_FOUND = "NO".
    IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 20) THEN RUN NEW-PAGE.
    DISPLAY STREAM R-STREAM        
            SKIP(1)
            "SUBJECT MATTER ASSURED"  AT {&L-MARGIN}
            "======================"  AT {&L-MARGIN}
            SMAPA.TRAVELPOLICY FORMAT "[X]/[ ]" AT {&L-MARGIN} WHEN SMAPA.TRAVELPOLICY
                "TRAVEL POLICY"                 WHEN SMAPA.TRAVELPOLICY
                " VOYAGE:"                      WHEN SMAPA.TRAVELPOLICY
                SMAPA.VoyageDesc FORMAT "X(80)" WHEN SMAPA.TRAVELPOLICY
            "GENDER        :" AT {&L-MARGIN}
               "[" + PERSONS.GENDER + "]" FORMAT "X(3)"
               "  DOB:" SMAPA.INSDOB FORMAT "99/99/9999"
               "__ U/W REQUIREMENTS __" TO 116
            "PROFESSION    :"       AT {&L-MARGIN} 
               PROFESSION.PROF_DESC         FORMAT "X(45)"
               "DOC: " + ENTRY(1, POLCOM.UWReq) TO 116 FORMAT "X(22)"
            "LOCATION      :"       AT {&L-MARGIN}
               LOCATION.LATIN_NAME          FORMAT "X(45)"
               "REC: " + ENTRY(2, POLCOM.UWReq) TO 116 FORMAT "X(22)"
         /* "STATUS        :" AT {&L-MARGIN} 
               "[" SMAPA.INSSTATUS "]" */
       WITH FRAME REP-D43 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
    DOWN STREAM R-STREAM WITH FRAME  REP-D43.

    DISPLAY STREAM R-STREAM        
            SKIP(1)
            "CLASS %SI SUM INSURED(SI) RATE/MIL SUBS % NET PREMIUM DEDUCTIBLE N  O  T  E  S" AT  30
            "----- --- --------------- -------- ------ ----------- ---------- ----------------------" AT  30
            "ACCIDENTAL DTH:"       AT {&L-MARGIN}
               "[" + SMAPA.OCCUPCLASS + "]" FORMAT "X(4)" AT 31
               "100" AT 36
               SMAPA.SumInsured      FORMAT ">>>,>>>,>>>,>>9"
               SMAPA.DTHRATE         FORMAT ">>>9.999"    WHEN SMAPA.DTHRATE > 0
               SMAPA.SBDTHRATE       FORMAT ">>9.99"      WHEN SMAPA.SBDTHRATE > 0
               SMAPA.ACCPREM         FORMAT ">>>,>>>,>>9" WHEN SMAPA.ACCPREM > 0
               "(including Riders)"  AT 95 WHEN SMAPA.PTDCOVER OR SMAPA.PPDCOVER
            "  - PTD       :"     AT {&L-MARGIN}
               STRING(SMAPA.PTDCOVER,"[X]/[ ]") AT 31 FORMAT "X(3)"
               SMAPA.PTDRATE   TO 63 FORMAT ">>>9.999"    WHEN SMAPA.PTDRATE > 0
               SMAPA.SBPTDRATE       FORMAT ">>9.99"      WHEN SMAPA.SBPTDRATE > 0
            "  - PPD       :"     AT {&L-MARGIN}
               STRING(SMAPA.PPDCOVER,"[X]/[ ]") AT 31 FORMAT "X(3)"
               SMAPA.PPDRATE   TO 63 FORMAT ">>>9.999"    WHEN SMAPA.PPDRATE > 0
               SMAPA.SBPPDRATE       FORMAT ">>9.99"      WHEN SMAPA.SBPTDRATE > 0
            "WAR DEATH     :"     AT {&L-MARGIN}
               STRING(SMAPA.WARCOVER,"[X]/[ ]") AT 31 FORMAT "X(3)"
               SMAPA.WARPCTSI   AT 36 FORMAT ">>9" WHEN SMAPA.WARPCTSI > 0
               SMAPA.WARDTHRATE TO 63 FORMAT ">>>9.999" WHEN SMAPA.WARDTHRATE > 0
               SMAPA.SBWARDTHRATE     FORMAT ">>9.99"   WHEN SMAPA.SBWARDTHRATE > 0
               SMAPA.WARPREM          FORMAT ">>>,>>>,>>9" WHEN SMAPA.WARPREM > 0
               "(including PTD War)"  AT 95 WHEN SMAPA.WARCOVER AND (SMAPA.WARPTDRate > 0)
            "  - WAR PTD   :"     AT {&L-MARGIN}
               STRING((SMAPA.WARPTDRate > 0),"[X]/[ ]") AT 31 FORMAT "X(3)"
               SMAPA.WARPTDRATE TO 63 FORMAT ">>>9.999" WHEN SMAPA.WARPTDRATE > 0
               SMAPA.SBWARPTDRATE    FORMAT ">>9.99"   WHEN SMAPA.SBWARPTDRATE > 0
            "WEEKLY INCOME :"     AT {&L-MARGIN}
               STRING(SMAPA.WEEKLYINCOME, "[X]/[ ]") AT 31 FORMAT "X(3)"
               SMAPA.WINCOME   AT 40 FORMAT ">>>,>>>,>>>,>>9" WHEN SMAPA.WEEKLYINCOME
               SMAPA.WIRATE    TO 63 FORMAT ">>9.99 %" WHEN SMAPA.WEEKLYINCOME
               SMAPA.SBWIRATE        FORMAT ">>9.99"   WHEN SMAPA.SBWIRATE > 0
               SMAPA.WIPREM          FORMAT ">>>,>>>,>>9" WHEN SMAPA.WEEKLYINCOME
               SMAPA.WIDEDUCT        FORMAT ">9" WHEN SMAPA.WIDEDUCT > 0
               "WEEK(S)"                         WHEN SMAPA.WIDEDUCT > 0
            "MEDICAL EXP.  :"     AT {&L-MARGIN}
               STRING(SMAPA.MEDEXP, "[X]/[ ]") AT 31 FORMAT "X(3)"
               SMAPA.MXLIMIT   AT 40 FORMAT ">>>,>>>,>>>,>>9" WHEN SMAPA.MXLIMIT > 0
               SMAPA.MXRATE    TO 63 FORMAT ">>9.99 %" WHEN SMAPA.MXRATE > 0
               SMAPA.SBMXRATE        FORMAT ">>9.99"   WHEN SMAPA.SBMXRATE > 0
               SMAPA.MXPREM          FORMAT ">>>,>>>,>>9" WHEN SMAPA.MXPREM > 0
               TRIM(STRING(SMAPA.MXDEDUCT,">,>>>,>>9")) FORMAT "X(9)" WHEN SMAPA.MXDEDUCT > 0
            "--------------"        AT {&L-MARGIN}
               "-----------"  AT 72
            "TOTAL NET     :"       AT {&L-MARGIN}
            SMAPA.TOTALPREM   AT 72 FORMAT ">>>,>>>,>>9"
            SKIP
       WITH FRAME REP-D43A WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
    DOWN STREAM R-STREAM WITH FRAME  REP-D43A.
RETURN "".
END PROCEDURE.
