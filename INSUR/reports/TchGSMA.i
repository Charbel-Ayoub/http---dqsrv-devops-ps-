/* File: insur\reports\TchGSMA.i */
PROCEDURE PROC-POLSMA:
DEF VAR LC_Risk       AS CHAR  NO-UNDO.
DEF VAR LC_Cover      AS CHAR  NO-UNDO.
DEF VAR LD_DedPct     AS DEC   NO-UNDO.
DEF VAR LD_MinDed     AS DEC   NO-UNDO.
DEF VAR LD_Premium    AS DEC   NO-UNDO.
DEF VAR LL_Details    AS LOG   NO-UNDO.
DEF VAR LC_Details    AS CHAR  NO-UNDO.
DEF VAR LC_Strin      AS CHAR  NO-UNDO.
DEF VAR LC_Line       AS CHAR  NO-UNDO.
DEF VAR j             AS INT   NO-UNDO.

P_POSITION = 50.
FIND FIRST PRODRI WHERE PRODRI.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI THEN RETURN "ERROR".
FOR EACH POLSMA WHERE POLSMA.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
    RUN NEW-PAGE-SMA.
    FIND COBRISK WHERE COBRISK.Class_Code = PRODRI.Class_Code
                   AND COBRISK.Risk_No    = POLSMA.Risk_No NO-LOCK NO-ERROR.
    IF AVAILABLE COBRISK THEN LC_Risk = COBRISK.Risk_Name.
       ELSE LC_Risk = "*** ERROR - COB Risk Not Found! ***".

    IF PRODUCT.SMAADR THEN DO:
       FIND LOCATION WHERE LOCATION.LOC_CODE = POLSMA.LOC_CODE NO-LOCK NO-ERROR.
       DISPLAY STREAM R-STREAM 
               "BUILDING      : "      AT {&L-MARGIN}
                  POLSMA.BUILDING     FORMAT "X(40)"
                  "     PLOT NO:"
                  POLSMA.PlotNo       FORMAT "X(30)"
               "STREET        : "      AT {&L-MARGIN}
                  POLSMA.STREETNAME   FORMAT "X(40)"
                  "        ZONE:"
                  POLSMA.PlotZone     FORMAT ">>>>>>9" WHEN POLSMA.PlotZone > 0
               "CITY          : "      AT {&L-MARGIN}
                  POLSMA.CITYNAME     FORMAT "X(40)"
                  "    LOCATION:"     
                  LOCATION.Latin_Name FORMAT "X(30)" WHEN AVAILABLE LOCATION 
          WITH FRAME REP-D31 NO-LABELS NO-BOX STREAM-IO WIDTH 245.
       DOWN STREAM R-STREAM WITH FRAME REP-D31.
    END.
    IF PRODUCT.Category = "M" THEN DO:
       IF LINE-COUNTER (R-STREAM) >= LI_PageSize - 5 THEN RUN NEW-PAGE-SMA.
       DISPLAY STREAM R-STREAM 
               "OPEN COVER    : "      AT {&L-MARGIN}
               (IF POLSMA.OpenCover = "" THEN "[ ]"
                   ELSE ("[X] " + (IF POLSMA.OpenCover = "1" THEN "NORMAL" ELSE "FLOATING")))
                   FORMAT "X(20)"
             WITH FRAME REP-D72C NO-LABELS NO-BOX STREAM-IO WIDTH 245.
          DOWN STREAM R-STREAM WITH FRAME REP-D72C.
       IF POLSMA.OpenCover = "2" THEN DO:
          DISPLAY " - TOTAL LIMIT: "      AT {&L-MARGIN} 
                  POLSMA.TotalLimit       FORMAT "->>>,>>>,>>>,>>9"
                  " - TOTAL USED : "      AT {&L-MARGIN}
                  POLSMA.TotalUsed        FORMAT "->>>,>>>,>>>,>>9"
                  " - REMAIN.BAL.: "      AT {&L-MARGIN}
                  (POLSMA.TotalLimit - POLSMA.TotalUsed) FORMAT "->>>,>>>,>>>,>>9"
             WITH FRAME REP-D72B NO-LABELS NO-BOX STREAM-IO WIDTH 245.
          DOWN STREAM R-STREAM WITH FRAME REP-D72B.
       END.
    END.
    IF LINE-COUNTER (R-STREAM) >= LI_PageSize - 10 THEN RUN NEW-PAGE-SMA.
    DISPLAY STREAM R-STREAM 
            "RISK ID       :"      AT {&L-MARGIN}
               "[" + STRING(POLSMA.Risk_No,"9999") + "]" FORMAT "X(6)"
               "-"
               LC_Risk             FORMAT "X(40)"
         /* "ACCUM.CARD NO.:"      AT {&L-MARGIN}
               POLSMA.ACARDNO */
            "SUM AT RISK   :"      AT {&L-MARGIN}
               POLSMA.SumAtRisk    FORMAT ">>>,>>>,>>>,>>9"
               LC_CUR1             FORMAT "X(4)"
               SKIP(1)
       WITH FRAME REP-D72 NO-LABELS NO-BOX STREAM-IO WIDTH 245.
    DOWN STREAM R-STREAM WITH FRAME REP-D72.

    FOR EACH PRODSMA WHERE PRODSMA.PRODUCT = POLCOM.PRODUCT 
                       AND PRODSMA.STR_NO  = POLCOM.STR_NO NO-LOCK,    
        EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID NO-LOCK:
        ASSIGN LC_LABEL = (IF POLCOM.LANG = "0" THEN SMAFIELD.ENGLABEL 
                              ELSE (IF POLCOM.LANG = "1" THEN SMAFIELD.FRNLABEL  
                                       ELSE SMAFIELD.ARBLABEL)) 
               LC_Label = FILL(" ", PRODSMA.FieldLevel) + "- " + LC_Label.
        IF SMAFIELD.FieldType <> "H" THEN DO:
           FIND POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                           AND POLSDATA.SMA_No    = POLSMA.SMA_No 
                           AND POLSDATA.FieldNo   = SMAFIELD.FieldNo NO-LOCK NO-ERROR.
           IF NOT AVAILABLE POLSDATA THEN DO:
              IF LC_SMA = "3" THEN DO:
                 IF LINE-COUNTER (R-STREAM) >= LI_PageSize - 3 THEN RUN NEW-PAGE-SMA.
                 DISPLAY STREAM R-STREAM 
                         LC_LABEL        AT {&L-MARGIN}  FORMAT "X(40)" COLUMN-LABEL "DATA ITEM"
                    WITH FRAME REP-D73 DOWN NO-BOX STREAM-IO WIDTH 245. 
              END.
              NEXT.
           END.
           IF LC_SMA = "2" AND
              PRODSMA.PrintWhen <> "2" AND
              POLSDATA.FieldValue = "" AND
              POLSDATA.SumIns = 0 THEN NEXT.

           ASSIGN P_STRING = POLSDATA.FIELDVALUE
                  LC_Work  = ""
                  X = 0.
           IF P_STRING <> "" THEN DO:
              RUN lib\StringCut.p (P_POSITION, INPUT-OUTPUT P_STRING).
              ASSIGN X = NUM-ENTRIES(P_STRING,"|")
                     LC_Work = ENTRY(1, P_String, "|").
           END.
           IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - X - 5) THEN RUN NEW-PAGE-SMA.
           DISPLAY STREAM R-STREAM 
                   LC_LABEL        AT {&L-MARGIN}  FORMAT "X(40)" COLUMN-LABEL "U/W DATA ITEM"
                   POLSDATA.SumIns FORMAT ">>>,>>>,>>>,>>>"  COLUMN-LABEL "SUM INSURED"
                   LC_Work         FORMAT "X(50)" COLUMN-LABEL "D E S C R I P T I O N" 
              WITH FRAME REP-D73 DOWN NO-BOX STREAM-IO WIDTH 245. 
           DOWN STREAM R-STREAM WITH FRAME REP-D73.
           IF X > 1 THEN DO:
              DO i = 2 TO X:
                 LC_Work = ENTRY(I,P_STRING,"|").
                 DISPLAY STREAM R-STREAM 
                         LC_Work 
                    WITH FRAME REP-D73 DOWN NO-BOX STREAM-IO WIDTH 245.
                 DOWN STREAM R-STREAM WITH FRAME REP-D73.
              END.        
           END.
           IF POLSDATA.SUMINS <> 0 THEN DO:
              ASSIGN Y = NUM-ENTRIES(POLSDATA.RATES,",")
                     N = Y / 6
                     A = 0.
              DO M = 1 TO N:
                 ASSIGN R = 0
                        P = (M - 1) * 6 + 1
                        Q = (M * 6).
                 DO L = P TO Q:
                    ASSIGN A = A + 1
                           R = R + 1.
                    CASE R:
                        WHEN 1 THEN LC_Cover    = CAPS(ENTRY(A, POLSDATA.Rates)).
                        WHEN 2 THEN ASSIGN LC_PrmRate  = STRING(DECIMAL(ENTRY(A,POLSDATA.RATES)),">>>9.999").
                        WHEN 3 THEN ASSIGN LD_Premium  = DECIMAL(ENTRY(A,POLSDATA.RATES))
                                           LC_PrmAmt   = STRING(LD_Premium, ">>>,>>>,>>>.99").
                        WHEN 4 THEN ASSIGN LC_Work = ENTRY(A,POLSDATA.RATES)
                                           LD_DedPct = DECIMAL(LC_Work)
                                           LC_DISCTYP = (IF LC_Work = "1" THEN "(EEL)" 
                                                            ELSE IF LC_Work = "2" THEN "(SI)" ELSE ""). 
                        WHEN 5 THEN ASSIGN LC_DISCPER = STRING(DECIMAL(ENTRY(A,POLSDATA.RATES)),">9.99%").
                        WHEN 6 THEN ASSIGN LC_Work    = ENTRY(A,POLSDATA.RATES)
                                           LD_MinDed  = DECIMAL(LC_Work)
                                           LC_MINDISC = STRING(LD_MinDed,">>>,>>>,>>>").
                    END CASE.
                    FIND COVERAGE  WHERE COVERAGE.COVER = LC_Cover NO-LOCK NO-ERROR.
                    IF AVAILABLE COVERAGE THEN DO:
                       ASSIGN LC_COVDESC = CAPS((IF POLCOM.LANG = "0" THEN COVERAGE.ENG_DESC 
                                                    ELSE IF POLCOM.LANG = "1" THEN COVERAGE.FRN_DESC 
                                                            ELSE COVERAGE.ARB_DESC)).
                    END.
                 END.
                 IF LINE-COUNTER (R-STREAM) >= LI_PageSize - 4 THEN RUN NEW-PAGE-SMA.
                 DISPLAY STREAM R-STREAM 
                         LC_Cover   AT 15 FORMAT "X(5)"   COLUMN-LABEL "-----!COVER"
                         LC_COVDESC       FORMAT "X(36)"  COLUMN-LABEL "ITEM RATES -----!DESCRIPTION"
                         LC_PRMRATE       FORMAT "X(8)"   COLUMN-LABEL "RATE/mil"
                         LD_Premium       FORMAT ">>>,>>>,>>9.99"  COLUMN-LABEL "NET PREMIUM"
                         LC_DISCPER +
                         LC_DISCTYP       FORMAT "X(11)"  COLUMN-LABEL "DEDUCTIBLE" WHEN LD_DedPct > 0
                         LC_MINDISC       FORMAT "X(11)"  COLUMN-LABEL "MINIMUM!DEDUCTIBLE"
                    WITH FRAME REP-D79 DOWN NO-BOX STREAM-IO WIDTH 245.
                 DOWN STREAM R-STREAM WITH FRAME REP-D79.
              END.
              DISPLAY STREAM R-STREAM 
                      ""
                 WITH FRAME REP-D79A DOWN NO-BOX STREAM-IO WIDTH 245.
              DOWN STREAM R-STREAM WITH FRAME REP-D79A.
           END.
        END.
        ELSE DO:
           IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 3) THEN RUN NEW-PAGE-SMA.
           DISPLAY STREAM R-STREAM 
                LC_LABEL        AT {&L-MARGIN}  FORMAT "X(40)" COLUMN-LABEL "DATA ITEM"
           WITH FRAME REP-D73 DOWN NO-BOX STREAM-IO WIDTH 245. 
           DOWN STREAM R-STREAM WITH FRAME REP-D73.
        END.
    END.
    /* GLOBALLY DEFINED COVERAGES */
    IF POLSMA.CoversList <> "" THEN DO:
       ASSIGN LI_Work = NUM-ENTRIES(POLSMA.CoversList)
              LL_Details = no
              LC_Details = "".
       DISPLAY STREAM R-STREAM 
               ""
          WITH FRAME REP-D79AA DOWN NO-BOX STREAM-IO WIDTH 245.
       DOWN STREAM R-STREAM WITH FRAME REP-D79AA.
       DO i = 1 TO LI_Work:
          LC_Work = ENTRY(i, POLSMA.CoversList).
          FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                        AND POLATM.SMA_No    = POLSMA.SMA_No
                        AND POLATM.Cover     = LC_Work NO-LOCK NO-ERROR.
          IF NOT AVAILABLE POLATM THEN NEXT.
          FIND COVERAGE WHERE COVERAGE.Cover = LC_Work NO-LOCK NO-ERROR.
          IF NOT AVAILABLE COVERAGE THEN NEXT.
          ASSIGN LC_DISCPER = STRING(POLATM.Deduct_Pct,">9.99%")
                 LC_DISCTYP = (IF POLATM.Deduct_Mode = "1" THEN "(EEL)" 
                                  ELSE IF POLATM.Deduct_Mode = "2" THEN "(SI)" ELSE "")
                 LC_MINDISC = STRING(POLATM.Deduct_Min,">>>,>>>,>>>")
                 LC_COVDESC = CAPS(COVERAGE.Eng_Desc). 
          IF TRIM(POLATM.SMAData) <> "" THEN 
             ASSIGN LL_Details = yes
                    LC_Details = LC_Details + "," + LC_Work.
          IF LINE-COUNTER (R-STREAM) >= LI_PageSize - 3 THEN RUN NEW-PAGE-SMA.
          DISPLAY STREAM R-STREAM 
                  POLATM.Cover AT 13 FORMAT "X(5)"   COLUMN-LABEL "*****!COVER"
                  LC_CovDesc         FORMAT "X(32)"  COLUMN-LABEL "GLOBALLY DEFINED COVERS *****!DESCRIPTION"
                  "*"                COLUMN-LABEL "D" WHEN TRIM(POLATM.SMAData) <> ""
                  POLATM.SI_Amt      FORMAT ">>>,>>>,>>>,>>9" COLUMN-LABEL "SUM INSURED"
                  POLATM.Prm_Rate    FORMAT ">>>9.999" COLUMN-LABEL "RATE/mil" WHEN POLATM.Prm_Rate > 0
                  POLATM.AnnCvrPrem                  COLUMN-LABEL "NET PREMIUM" WHEN POLATM.AnnCvrPrem > 0
                  LC_DISCPER +
                  LC_DISCTYP       FORMAT "X(11)"  COLUMN-LABEL "DEDUCTIBLE" WHEN LD_DedPct > 0
                  LC_MINDISC       FORMAT "X(11)"  COLUMN-LABEL "MINIMUM!DEDUCTIBLE"
             WITH FRAME REP-D79-A DOWN NO-BOX STREAM-IO WIDTH 245.
          DOWN STREAM R-STREAM WITH FRAME REP-D79-A.
       END.
       IF LL_Details THEN DO:
          DISPLAY STREAM R-STREAM
                  ""
             WITH FRAME REP-D79-AA NO-LABELS NO-BOX STREAM-IO WIDTH 245.
          DOWN STREAM R-STREAM WITH FRAME REP-D79-AA.
          ASSIGN LI_Work = NUM-ENTRIES(LC_Details).
          DO i = 1 TO LI_Work:
             LC_Work = ENTRY(i, LC_Details).
             FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                           AND POLATM.SMA_No    = POLSMA.SMA_No
                           AND POLATM.Cover     = LC_Work NO-LOCK NO-ERROR.
             IF NOT AVAILABLE POLATM THEN NEXT.
             ASSIGN LC_String = POLATM.SMAData.
             RUN lib\StringCut.p (98, INPUT-OUTPUT LC_STRING).
             X = NUM-ENTRIES(LC_STRING,"|").
             DO j = 1 TO X:
                LC_Line = ENTRY(j, LC_STRING,"|").
                IF LINE-COUNTER (R-STREAM) >= LI_PageSize - 3 THEN RUN NEW-PAGE-SMA.
                DISPLAY STREAM R-STREAM
                        LC_Work   AT 13 FORMAT "X(5)"   COLUMN-LABEL "COVER" WHEN j = 1
                        LC_Line         FORMAT "X(98)"  COLUMN-LABEL "DETAILS (*)"
                   WITH FRAME REP-D79-AB DOWN NO-BOX STREAM-IO WIDTH 245.
                DOWN STREAM R-STREAM WITH FRAME REP-D79-AB.
             END.
          END.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

