/* File: insur\reports\TchPrem.i */

PROCEDURE PREM-VENT:
DEF VAR LD_ComRate    AS DEC     NO-UNDO.
DEF VAR LD_WORK       AS DEC     NO-UNDO.
DEF VAR LI_PolYear    AS INT     NO-UNDO.
 ASSIGN LI_PolYear = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
        LI_PolYear = (IF PRODUCT.Category = "M" THEN 1 ELSE LI_PolYear)
        LD_TOTALP  = POLCOM.TOTAL_PREMIUM
        LD_NETP    = POLCOM.NET_PREMIUM
        LD_CHGES   = POLCOM.CHARGES
        LD_COST    = POLCOM.POLICY_COST
        LD_FIXSTPS = POLCOM.FIXED_STAMPS
        LD_STPS    = POLCOM.STAMPS
        LC_NBCOPIES = POLCOM.NBR_COPIES
        LD_TXES    = POLCOM.TAX
        LD_TOTAL   = LD_NETP + LD_CHGES + LD_COST + LD_FIXSTPS + LD_STPS + LD_TXES
        LD_SBNET   = 0
        LD_SBCHG   = 0
        LD_SBCOST  = 0
        LD_SBFIX   = 0
        LD_SBSTP   = 0
        LD_SBTAX   = 0
        LD_SBTOT   = 0
        LC_TITLE   = "" 
        LC_L1      = ""
        LC_L2      = ""
        LC_ComAmt  = "".
 IF POLCOM.Src_of_Bus = "0" AND
    LI_PolYear > 1 THEN DO:
    ASSIGN LD_ComRate = 
              (IF LI_PolYear <= (POLCOM.Com2_Period + 1)
                  THEN POLCOM.Com2_Rate
                  ELSE (IF LI_PolYear <= (POLCOM.Com2_Period + POLCOM.Com3_Period + 1)
                           THEN POLCOM.Com3_Rate
                           ELSE 0)).
   END.
   ELSE DO:
      ASSIGN LD_ComRate    = POLCOM.Com1_Rate.
   END.

 FIND POLSPCL WHERE POLSPCL.POL_SERNO = POLCOM.POL_SERNO 
                AND POLSPCL.RECTYPE = "P"
                AND POLSPCL.RECNO = 1 NO-LOCK NO-ERROR.
 IF AVAILABLE POLSPCL THEN DO:
    ASSIGN LD_SBNET   = DECIMAL(ENTRY(1,POLSPCL.DETAILS,"|"))                
           LD_SBCHG   = DECIMAL(ENTRY(2,POLSPCL.DETAILS,"|"))                
           LD_SBCOST  = DECIMAL(ENTRY(3,POLSPCL.DETAILS,"|"))                
           LD_SBFIX   = DECIMAL(ENTRY(6,POLSPCL.DETAILS,"|"))                
           LD_SBSTP   = DECIMAL(ENTRY(7,POLSPCL.DETAILS,"|"))                
           LD_SBTAX   = DECIMAL(ENTRY(8,POLSPCL.DETAILS,"|"))                
           LD_SBTOT   = DECIMAL(ENTRY(9,POLSPCL.DETAILS,"|"))                
           LC_SBNET   = STRING(LD_SBNET,"->>,>>>,>>>,>>9.99<")
           LC_SBCHG   = STRING(LD_SBCHG,"->>,>>>,>>>,>>9.99<")
           LC_SBCOST  = STRING(LD_SBCOST,"->>,>>>,>>>,>>9.99<")
           LC_SBFIX   = STRING(LD_SBFIX,"->>,>>>,>>>,>>9.99<")
           LC_SBSTP   = STRING(LD_SBSTP,"->>,>>>,>>>,>>9.99<")
           LC_SBTAX   = STRING(LD_SBTAX,"->>,>>>,>>>,>>9.99<")
           LC_SBTOT   = STRING(LD_SBTOT,"->>,>>>,>>>,>>9.99<")
           LC_TITLE   = "  ISSUED PREMIUM" 
           LC_L1      = "----------------"
           LC_L2      = "----------------".

    /*TERRY*/
    CASE POLCOM.COM_TYPE:
        WHEN ""  THEN ASSIGN LD_WORK = LD_SBNET.
        WHEN "1" THEN ASSIGN LD_WORK = LD_SBNET + LD_SBCHG.
        WHEN "2" THEN ASSIGN LD_WORK = LD_SBNET + LD_SBCHG + LD_SBCOST.
        WHEN "3" THEN ASSIGN LD_WORK = LD_SBTOT.
    END CASE.
    /************/


    IF LD_SBNet <> 0 AND LD_ComRate <> 0 THEN
       LC_ComAmt  = "(Commission: " + TRIM(STRING(ROUND(LD_WORK * POLCOM.Com1_Rate / 100, 2), "->>>,>>>,>>9.99<")) + ")".
 END.

 DISPLAY STREAM R-STREAM
        "PREMIUMS IN "               AT {&L-MARGIN}
           LC_CUR1                      FORMAT "X(4)"
        "  ROUND TO"                 AT {&L-MARGIN}
           TRIM(STRING(POLCOM.ROUNDTO)) FORMAT "X(4)"
           (IF PRODUCT.WHOLEPERIOD THEN "  PERIOD PREMIUM" ELSE "  ANNUAL PREMIUM")   AT 35 FORMAT "X(16)"
           LC_TITLE                     AT 58 FORMAT "X(40)"
        "------------------"            AT {&L-MARGIN}
           "----------------"           AT 35
           LC_L1                        AT 58
        SKIP
        "NET     :"                  AT {&L-MARGIN}
           LD_NETP                      TO 50    FORMAT ">,>>>,>>>,>>9.99<"
           LC_SBNET                     TO 75    FORMAT "X(20)"
           LC_ComAmt                             FORMAT "X(40)"
        "CHARGES :"                  AT {&L-MARGIN}
           TRIM(STRING(POLCOM.CHARGESPCT,">>>9.99%"))
                                     AT 20 FORMAT "X(8)"
           LD_CHGES                     TO 50              FORMAT ">,>>>,>>>,>>9.99<"
           LC_SBCHG                     TO 75              FORMAT "X(20)"       
        "COST    :"                  AT {&L-MARGIN}
           LD_COST                      TO 50              FORMAT ">>,>>9.99<"
           LC_SBCOST                    TO 75              FORMAT "X(20)" 
        "FIX.STP :"                  AT {&L-MARGIN}
           "(" 
           LC_NBCOPIES               FORMAT ">9"     
           ")"
           LD_FIXSTPS                   TO 50               FORMAT ">>,>>9.99<"
           LC_SBFIX                     TO 75               FORMAT "X(20)"
        "STAMPS  :"                  AT {&L-MARGIN}
           LD_STPS                      TO 50               FORMAT ">,>>>,>>>,>>9.99<"
           LC_SBSTP                     TO 75               FORMAT "X(20)"
        "TAXES   :"                  AT {&L-MARGIN}
           LD_TXES                      TO 50               FORMAT ">,>>>,>>>,>>9.99<"
           LC_SBTAX                     TO 75               FORMAT "X(20)"
        "----------------"              TO 50
           LC_L2                        TO 75
        "TOTAL   :"                  AT {&L-MARGIN}
           LD_TOTALP                    TO 50               FORMAT ">,>>>,>>>,>>9.99<"
           LC_SBTOT                     TO 75               FORMAT "X(20)"
        SKIP(1)
   WITH FRAME REP-D4 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME REP-D4.
RETURN "".      
END.  
