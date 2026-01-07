/* File: insur\reports\TchRIFac.i */
PROCEDURE POL-RI-DIST:
DEF VAR LD_SAR          AS DEC   NO-UNDO.
DEF VAR LD_FacPct       AS DEC   NO-UNDO.
DEF VAR LD_QshPct       AS DEC   NO-UNDO.
DEF VAR LD_SrpPct       AS DEC   NO-UNDO.
DEF VAR LD_FcbPct       AS DEC   NO-UNDO.
DEF VAR LC_AccumList    AS CHAR  NO-UNDO.
DEF VAR LD_AccumSAR     AS DEC   NO-UNDO.
DEF VAR LL_Accumulation AS LOG   NO-UNDO.
DEF VAR LD_AccumFacPct  AS DEC   NO-UNDO.
DEF VAR LD_AccumQshPct  AS DEC   NO-UNDO.
DEF VAR LD_AccumSrpPct  AS DEC   NO-UNDO.
DEF VAR LD_AccumFcbPct  AS DEC   NO-UNDO.

IF LINE-COUNTER (R-STREAM) > (LI_PageSize - 7) THEN RUN NEW-PAGE.
DISPLAY STREAM R-STREAM        
        SKIP(1)
        "REINSURANCE DISTRIBUTION"         AT {&L-MARGIN}
        "========================"         AT {&L-MARGIN}
   WITH FRAME REP-D22 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
DOWN STREAM R-STREAM WITH FRAME  REP-D22.
FOR EACH CESSION WHERE CESSION.PRODUCT   = POLCOM.PRODUCT 
                   AND CESSION.POLICY_NO = POLCOM.POLICY_NO
                   AND CESSION.POL_SERNO = POLCOM.POL_SERNO 
                   AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                   AND CESSION.Rec_Sign  < "4" NO-LOCK,
    EACH RIPATH WHERE RIPATH.Class_Code = CESSION.Class_Code 
                  AND RIPATH.Path_Seq  = CESSION.Path_Seq NO-LOCK:
    IF LINE-COUNTER (R-STREAM) > (LI_PageSize - 1) THEN DO:
       RUN NEW-PAGE.
       DISPLAY STREAM R-STREAM        
               "REINSURANCE DISTRIBUTION"         AT {&L-MARGIN}
               "========================"         AT {&L-MARGIN}
          WITH FRAME REP-D22A WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
       DOWN STREAM R-STREAM WITH FRAME REP-D22A.
    END.

    ASSIGN LC_AccumList = (IF CESSION.AccumList <> "" 
                              THEN CESSION.AccumList
                              ELSE "0,0,0,0,0,0,0,0,0")
           LD_AccumSAR = DECIMAL(ENTRY(1,LC_AccumList))
           LL_Accumulation = (LD_AccumSAR > 0).
    IF LL_Accumulation THEN DO:
       ASSIGN LD_AccumFacPct = ROUND( DECIMAL(ENTRY(2,LC_AccumList)) * 100 / LD_AccumSAR, 2)
              LD_AccumQshPct = ROUND( DECIMAL(ENTRY(3,LC_AccumList)) * 100 / LD_AccumSAR, 2)
              LD_AccumSrpPct = ROUND((DECIMAL(ENTRY(4,LC_AccumList)) +
                                      DECIMAL(ENTRY(5,LC_AccumList)) +
                                      DECIMAL(ENTRY(6,LC_AccumList)) )
                                                                     * 100 / LD_AccumSAR, 2)
              LD_AccumFcbPct = ROUND((DECIMAL(ENTRY(7,LC_AccumList)) +
                                      DECIMAL(ENTRY(8,LC_AccumList)) +
                                      DECIMAL(ENTRY(9,LC_AccumList)))
                                                                     * 100 / LD_AccumSAR, 2).
    END.
    ASSIGN LD_SrpPct = ROUND((CESSION.SnSAR[1] + 
                              CESSION.SnSAR[2] +
                              CESSION.SnSAR[3]) * 100 / CESSION.Sum_at_Risk,2)
           LD_FcbPct = ROUND((CESSION.FoSAR[1] +
                              CESSION.FoSAR[2] +
                              CESSION.FoSAR[3]) * 100 / CESSION.Sum_at_Risk,2)
           LD_SAR    = CESSION.Sum_at_Risk
           LD_FacPct = CESSION.FACPCT
           LD_QshPct = CESSION.QSPCT.
    DISPLAY STREAM R-STREAM 
            CESSION.CLASS_CODE + "-" +
              STRING(CESSION.PATH_SEQ,"999")  AT {&L-MARGIN} FORMAT "X(7)" COLUMN-LABEL "R/I P A"
            RIPATH.RIPathName    FORMAT "!(15)" COLUMN-LABEL "T H    N A M E"
            CESSION.CSERNO       COLUMN-LABEL "CESSION S/N"
            CESSION.Risk_ID      COLUMN-LABEL "RSK"
            CESSION.RI_Ret       FORMAT ">>9%" COLUMN-LABEL "RET"
            ENTRY(MAXIMUM(1,INTEGER(CESSION.SAR_Base)),"S,M,G") FORMAT "X" COLUMN-LABEL "B"
         /* CESSION.Sum_Insured  FORMAT ">>>,>>>,>>>,>>9" COLUMN-LABEL "SUM INSURED" */
            LD_SAR               FORMAT ">>>,>>>,>>>,>>9" COLUMN-LABEL "SUM AT RISK"
            CESSION.NETPREMIUM   FORMAT "->>>,>>>,>>9.99" COLUMN-LABEL "NET PREMIUM"
            LD_FacPct            FORMAT ">>9.99" WHEN LD_FacPct > 0 COLUMN-LABEL "FACLT%"
            LD_QshPct            FORMAT ">>9.99" WHEN LD_QshPct > 0 COLUMN-LABEL "Q/SHR%"
            LD_SrpPct            FORMAT ">>9.99" WHEN LD_SrpPct > 0 COLUMN-LABEL "SURPL%"
            LD_FcbPct            FORMAT ">>9.99" WHEN LD_FcbPct > 0 COLUMN-LABEL "FACOB%"
       WITH FRAME REP-D23 DOWN WIDTH 245 NO-BOX STREAM-IO.
       DOWN STREAM R-STREAM WITH FRAME  REP-D23.
   IF LL_Accumulation THEN DO:
      ASSIGN LD_SAR    = LD_AccumSAR
             LD_FacPct = LD_AccumFacPct
             LD_QshPct = LD_AccumQshPct
             LD_SrpPct = LD_AccumSrpPct
             LD_FcbPct = LD_AccumFcbPct.
      DISPLAY STREAM R-STREAM
              " - ACCUMULATION" @ RIPATH.RIPathName
              LD_SAR
              LD_FacPct    WHEN LD_FacPct > 0
              LD_QshPct    WHEN LD_QshPct > 0
              LD_SrpPct    WHEN LD_SrpPct > 0
              LD_FcbPct    WHEN LD_FcbPct > 0
       WITH FRAME REP-D23 DOWN WIDTH 245 NO-BOX STREAM-IO.
       DOWN STREAM R-STREAM WITH FRAME  REP-D23.
   END.
END.
RETURN "".
END PROCEDURE.

/***************************** FACULTATIVE **************************************************/
PROCEDURE POL-FAC-INFO:

DEF VAR LC_FACNAME    AS CHAR NO-UNDO.
DEF VAR LC_TransType  AS CHAR NO-UNDO.
DEF VAR LC_Notes      AS CHAR NO-UNDO.
DEF VAR LD_TotPIN     AS DEC  NO-UNDO.
DEF VAR LI_NbrPIN     AS INT  NO-UNDO.
DEF VAR LI_NbrCess    AS INT  NO-UNDO.

    RUN NEW-PAGE-FAC.
    FOR EACH FACESS WHERE FACESS.POL_SERNO = POLCOM.POL_SERNO
                      AND FACESS.CSign < 4 NO-LOCK
        BREAK BY FACESS.PIN:
              
        IF FIRST-OF(FACESS.PIN) THEN DO:
           RUN lib\GetPName.p (FACESS.PIN, no, OUTPUT LC_FACNAME).
           ASSIGN LD_TotPIN  = 0
                  LI_NbrCess = 0
                  LI_NbrPIN  = LI_NbrPIN + 1.
        END.
        RUN lib\GetFull.p ("_RI-CESSION-SIGN", STRING(FACESS.CSIGN,"9"), 0, no, OUTPUT LC_TransType).
        ASSIGN LD_TotPIN  = LD_TotPIN  + FACESS.CEDEDPREM
               LI_NbrCess = LI_NbrCess + 1
               LC_Notes   = (IF FACESS.OrgCededPrem = FACESS.CededPrem THEN "" ELSE "#Premiums").
        IF LINE-COUNTER (R-STREAM) >= LI_PageSize THEN RUN NEW-PAGE-FAC.
        DISPLAY STREAM R-STREAM 
                FACESS.PIN              AT {&L-MARGIN}    FORMAT ">>>>>>9" COLUMN-LABEL "R/I PIN" 
                                        WHEN FIRST-OF(FACESS.PIN)
                LC_FACNAME              FORMAT "X(15)"     COLUMN-LABEL "R/I CO. NAME"
                                        WHEN FIRST-OF(FACESS.PIN)
                FACESS.CSERNO           FORMAT ">>>>>>>>9" COLUMN-LABEL "CESSION #"
                LC_TransType            FORMAT "X(16)"     COLUMN-LABEL "TRANSACTION"
                FACESS.CEDEDPCT         FORMAT ">>9.99"    COLUMN-LABEL "CEDED%"
                FACESS.CEDEDPREM        FORMAT "->>>,>>>,>>>,>>9.99" COLUMN-LABEL "CEDED PREMIUM"
                FACESS.ComRate          FORMAT ">9.99"     COLUMN-LABEL "COM %"
                LC_Notes                FORMAT "X(10)"     COLUMN-LABEL "NOTES"
          WITH FRAME REP-D28 DOWN WIDTH 245 NO-BOX STREAM-IO.
        DOWN STREAM R-STREAM WITH FRAME REP-D28.
        IF LAST-OF (FACESS.PIN) THEN DO:
           IF LI_NbrCess > 1 THEN
              DISPLAY STREAM R-STREAM 
                      "     ** TOTAL **" @ LC_TransType
                      LD_TotPIN @ FACESS.CededPrem
                 WITH FRAME REP-D28 DOWN WIDTH 245 NO-BOX STREAM-IO.
        END.
    END.   
RETURN "".
END PROCEDURE.
