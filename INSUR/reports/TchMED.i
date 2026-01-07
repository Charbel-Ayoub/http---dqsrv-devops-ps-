/* File: insur\reports\TchMED.i */
PROCEDURE PROC-MSMADEP:
DEF VAR LC_Relation     AS CHAR  NO-UNDO.
DEF VAR LC_IPClass      AS CHAR  NO-UNDO.
DEF VAR LC_IPPlan       AS CHAR  NO-UNDO.
DEF VAR LC_OPClass      AS CHAR  NO-UNDO.
DEF VAR LC_OPPlan       AS CHAR  NO-UNDO.
DEF VAR LC_OPLiab       AS CHAR  NO-UNDO.

FIND FIRST MSMADEP WHERE MSMADEP.PRODUCT   = POLCOM.PRODUCT
                     AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MSMADEP THEN RETURN "ERROR".
  RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "B10-" + SUBSTR(MSMADEP.IP_CLASS,1,1), "0", no, OUTPUT LC_IPPlan).
  RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "B01-" + SUBSTR(MSMADEP.IP_CLASS,2,1), "0", no, OUTPUT LC_IPClass).
  RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "C01-" + SUBSTR(MSMADEP.OPCODE,1,1),   "0", no, OUTPUT LC_OPPlan).
  RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "C11-" + SUBSTR(MSMADEP.OPCODE,2,1),   "0", no, OUTPUT LC_OPClass).
  RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "C12-" + SUBSTR(MSMADEP.OPCODE,2,1),   "0", no, OUTPUT LC_OPLiab).

  IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 27) THEN RUN NEW-PAGE.          
  DISPLAY STREAM R-STREAM        
          SKIP(1)
          "SUBJECT MATTER ASSURED" AT {&L-MARGIN}
          "======================" AT {&L-MARGIN}
          "OCCUPATION CLASS :"     AT {&L-MARGIN}
              "[" + MSMADEP.OCCLASS + "]" FORMAT "X(3)"
          "NO CLAIM BONUS   :"     AT {&L-MARGIN}
              MSMADEP.NOCLAIMBONUS   FORMAT ">>9 %"
          "IN-PATIENT PLAN  :"     AT {&L-MARGIN}
              "[" + SUBSTR(MSMADEP.IP_CLASS,1,1) + "]" FORMAT "X(3)" 
              CAPS(LC_IPPlan) FORMAT "X(40)"
          '     "     CLASS :'     AT {&L-MARGIN}
              "[" + SUBSTR(MSMADEP.IP_CLASS,2,1) + "]" FORMAT "X(3)"
              CAPS(LC_IPClass) + " " + STRING(MSMADEP.IP_CNSS, "WITH SS/WITHOUT SS")
                                   FORMAT "X(70)"
          "OUT-PATIENT COVER:"     AT {&L-MARGIN}
              (IF MSMADEP.OP_COVER = "0" THEN "[X] COVERED WITH SS"
                  ELSE IF MSMADEP.OP_COVER = "1" THEN "[X] COVERED WITHOUT SS"
                          ELSE "[ ] COVERED")  FORMAT "X(20)"
          '     "      PLAN :'     AT {&L-MARGIN}
              "[" + SUBSTR(MSMADEP.OPCODE,1,1) + "]" FORMAT "X(3)" WHEN MSMADEP.OP_COVER <= "1"
              CAPS(LC_OPPlan) FORMAT "X(40)" WHEN MSMADEP.OP_COVER <= "1"
          '     "      CLASS:'     AT {&L-MARGIN}
              "[" + SUBSTR(MSMADEP.OPCODE,2,1) + "]" FORMAT "X(3)" WHEN MSMADEP.OP_COVER <= "1"
              CAPS(LC_OPClass) + " O/Liability: " + CAPS(LC_OPLiab) 
                                       FORMAT "X(70)" WHEN MSMADEP.OP_COVER <= "1"
          "PERSONAL ACCIDENT:"     AT {&L-MARGIN}
              MSMADEP.PACOVER      FORMAT "[X]/[ ]"  "COVERED"
          "ACCIDENT AT WORK :"     AT {&L-MARGIN}
              MSMADEP.WACOVER      FORMAT "[X]/[ ]"  "COVERED"
          SKIP(1)
      WITH FRAME REP-D80 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
      DOWN STREAM R-STREAM WITH FRAME REP-D80.
    FOR EACH MSMADEP WHERE MSMADEP.PRODUCT = POLCOM.PRODUCT
                       AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO NO-LOCK:
        RUN lib\GetPName.p (MSMADEP.PIN, no, OUTPUT LC_INSDESC).
        
        CASE MSMADEP.DepRelation :
             WHEN "0" THEN LC_Relation = "SELF".
             WHEN "1" THEN LC_Relation = "SPOUSE".
             WHEN "2" THEN LC_Relation = "CHILD".
             WHEN "3" THEN LC_Relation = "PARENT".
             WHEN "4" THEN LC_Relation = "OTHER".
             OTHERWISE     LC_Relation = "-----".
        END CASE.
        DISPLAY STREAM R-STREAM 
                MSMADEP.DEP_NO  AT {&L-MARGIN} FORMAT ">>"   COLUMN-LABEL "DP"
                LC_Relation                    FORMAT "X(6)" COLUMN-LABEL "RELATN"
                MSMADEP.GENDER                 FORMAT "X"    COLUMN-LABEL "G"
                MSMADEP.PIN                    FORMAT ">>>>>>9" COLUMN-LABEL "INSURED"
                LC_INSDESC                     FORMAT "X(22)" COLUMN-LABEL "N A M E"
                STRING(MSMADEP.DOB_DAY,"99") + 
                "/" + STRING(MSMADEP.DOB_MONTH,"99") + 
                "/" + STRING(MSMADEP.DOB_YEAR, "9999") FORMAT "X(10)" COLUMN-LABEL "BIRTH DATE"
                MSMADEP.AGE                    FORMAT ">>9" COLUMN-LABEL "AGE"
                MSMADEP.EntryDate              FORMAT "99/99/9999" COLUMN-LABEL "ENTRY DATE"
                MSMADEP.SubstandardPct         FORMAT ">>9.99" COLUMN-LABEL "SUB%" WHEN MSMADEP.SubstandardPct > 0
                (IF MSMADEP.EXCLUSIONS <> "" THEN "YES" ELSE "")  FORMAT "X(3)" COLUMN-LABEL "EXL"
                (MSMADEP.NETPREMIUM - MSMADEP.OPPremium) FORMAT ">>>,>>>,>>9"
                                               COLUMN-LABEL "I/P PREMIUM"
                MSMADEP.OPPremium              COLUMN-LABEL "O/P PREMIUM" WHEN MSMADEP.OPPremium > 0
                MSMADEP.CANCELLED              FORMAT "YES/" COLUMN-LABEL "KCL"
           WITH FRAME REP-D81 DOWN WIDTH 245 NO-BOX STREAM-IO.
    END.
RETURN "".
END PROCEDURE.
