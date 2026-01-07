
{incl\sysvar.i}
{incl\GetNewDate.i}
{incl\getprog.i}
{INSUR\PROD\ALP\KYNCVRS.I}
{INSUR\PROD\ALP\ALPTCH.I "NEW"}
{INSUR\PROD\ALP\ALPTRN.I "NEW"}
{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}

DEF INPUT PARAMETER pi_newserno AS INT NO-UNDO.
DEF INPUT PARAMETER Pc_type     AS CHAR NO-UNDO.

/*DEF INPUT PARAMETER ll_debug    AS LOG NO-UNDO.*/

DEF SHARED TEMP-TABLE T-POLCOM    LIKE POLCOM
    FIELD PolStatus    AS CHAR
    INDEX I-DATE AS PRIMARY STATUS_DATE.
DEF SHARED TEMP-TABLE T-SMAALP    LIKE SMAALP.
DEF SHARED TEMP-TABLE T-ALPDPND   LIKE ALPDPND.
DEF SHARED TEMP-TABLE T-ALPINS    LIKE ALPINS.
DEF SHARED TEMP-TABLE T-ALPINSCVR LIKE ALPINSCVR.
DEF SHARED TEMP-TABLE T-AlpTrm    LIKE AlpTrm.


DEF BUFFER b-polcom     FOR t-polcom.
DEF BUFFER b-smaalp     FOR t-smaalp.


DEF BUFFER b-alpdpnd    FOR T-alpdpnd.
DEF BUFFER b-Alpins     FOR T-Alpins.
DEF BUFFER b-Alpinscvr  FOR T-Alpinscvr.


DEF VAR cnt         AS INT INIT 1       NO-UNDO.
DEF VAR ld_nwdate   AS DATE             NO-UNDO.
DEF VAR ld_nwdate1  AS DATE             NO-UNDO.
DEF VAR ld_RIdate   AS DATE             NO-UNDO.
DEF VAR ld_SOPDAT   AS DATE             NO-UNDO.
DEF VAR LI_retry    AS INT INIT 0       NO-UNDO.
DEF VAR LC_WORK     AS CHAR             NO-UNDO.
DEF VAR LL_WORK     AS LOG              NO-UNDO.
DEF VAR LL_ANIV     AS LOG              NO-UNDO.
DEF VAR LI_WORK     AS INT              NO-UNDO.
DEF VAR LI_SEQ      AS INT              NO-UNDO.
DEF VAR LD_WORK     AS DEC              NO-UNDO.
DEF VAR LC_STATUS   AS CHAR             NO-UNDO.
DEF VAR Lrndup      AS dec init 0.40    NO-UNDO.
DEF VAR Li_frq      AS INT              NO-UNDO.
DEF VAR LD_SOPFOLIO AS DEC              NO-UNDO.
DEF VAR ld_sopbst   AS DEC              NO-UNDO.
DEF VAR LI_Year     AS INT              NO-UNDO.
DEF VAR LL_UPDAT    AS LOG              NO-UNDO.
DEF VAR LL_BST_ISS  AS LOG              NO-UNDO.
DEF VAR LC_OPTION   AS CHAR             NO-UNDO.
DEF VAR LC_METHOD   AS CHAR             NO-UNDO.
DEF VAR LC_prdalp   AS CHAR             NO-UNDO.
DEF VAR li_fltseq   AS INT              NO-UNDO.
DEF VAR LI_MAXAGE   AS INT              NO-UNDO.
DEF VAR LC_LIST     AS CHAR             NO-UNDO.
DEF VAR LC_VALUE    AS CHAR             NO-UNDO.
DEF VAR LC_ACQ_T    AS CHAR             NO-UNDO.
DEF VAR ld_fstp     AS DEC              NO-UNDO.
DEF VAR ld_chg      AS DEC              NO-UNDO.
DEF VAR LC_ACCKEY   AS CHAR             NO-UNDO.
DEF VAR LC_TYPE     AS CHAR             NO-UNDO.
DEF VAR LC_ERR      AS CHAR             NO-UNDO.
 
 /*IF LL_DEBUG THEN MESSAGE "in newimage.p".*/
 REPL-POL:
 DO TRANSACTION
     ON ERROR  UNDO REPL-POL, RETURN "ERROR"
     ON ENDKEY UNDO REPL-POL, RETURN "ERROR"
     ON STOP   UNDO REPL-POL, RETURN "ERROR"
     ON QUIT   UNDO REPL-POL, RETURN "ERROR":
           
            FIND T-POLCOM WHERE T-POLCOM.POL_SERNO = pi_newserno NO-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE T-POLCOM THEN DO:
                IF LOCKED T-POLCOM THEN UNDO REPL-POL, RETRY.
                                   ELSE UNDO REPL-POL, RETURN "ERROR".
            END.
            
            ASSIGN LL_ANIV = TRUE.

            FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_prdalp,OUTPUT li_fltseq).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            CREATE T-STRALP.
            ASSIGN T-STRALP.Product = LC_prdalp
                   T-STRALP.Str_No  = li_fltseq
                   T-STRALP.LstCur  = T-polcom.cur_code.
            RELEASE T-STRALP.
            RUN INSUR\PROD\ALPFILLSTR.P.
            IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".
            FIND FIRST T-STRALP NO-LOCK NO-ERROR.
            
            FIND T-SMAALP WHERE T-SMAALP.POL_SERNO = pi_newserno NO-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE T-SMAALP THEN DO:
                IF LOCKED T-SMAALP THEN UNDO REPL-POL, RETRY.
                                   ELSE UNDO REPL-POL, RETURN "ERROR".
            END.

            FIND SMAALP WHERE SMAALP.POL_SERNO = T-SMAALP.POL_SERNO NO-LOCK NO-ERROR.
            RUN insur\prod\alp\GetBstAmount.p(BUFFER SMAALP,T-POLCOM.PAY_FRQ,OUTPUT LD_WORK).
            ASSIGN LL_BST_ISS = (LD_WORK > 0).

            FIND Product WHERE Product.product = T-polcom.product NO-LOCK NO-ERROR.
            IF NOT AVAILABLE Product THEN DO:
               IF LOCKED Product THEN UNDO REPL-POL, RETRY.
                                 ELSE UNDO REPL-POL, RETURN "ERROR".
            END.
            FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = T-POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
            FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = T-POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
            
            /*IF LL_DEBUG THEN MESSAGE "FIND B-POLCOM".*/
              
            ASSIGN LD_nwDate = b-polcom.Expiry.
		    REPEAT WHILE LD_nwDate >= b-polcom.Next_Premium: 
		        RUN lib\SubMth.p (INPUT-OUTPUT LD_nwDate, 12).
		    end.
            ASSIGN LD_nwDate1 = LD_nwDate.
            RUN lib\AddMth.p (INPUT-OUTPUT LD_nwDate, 12).
            IF LD_NWDATE > B-POLCOM.EndInception AND PC_TYPE <> "R" THEN DO:
               ASSIGN B-POLCOM.Inception  = LD_nwDate1.
               /*RUN SAME_IMAGE(LD_nwDate1, LD_nwDate).
               IF RETURN-VALUE <> "" THEN UNDO REPL-POL, RETURN "ERROR".
               RUN FIX_AMND_DATA.
               IF RETURN-VALUE <> "" THEN UNDO REPL-POL, RETURN "ERROR".*/
               RETURN "".
            END.
		    ASSIGN B-POLCOM.Inception    = ld_nwdate
                   LD_RIDATE             = ld_nwdate
                   B-POLCOM.EndInception = (IF pc_type = "T" THEN ld_nwdate ELSE B-POLCOM.Next_Premium).

            ASSIGN ld_SOPDAT = B-POLCOM.EndInception.
            
            ASSIGN LC_ACCKEY = TRIM(T-polcom.product) + "/" + TRIM(STRING(T-polcom.policy_no)) + "/" 
                   LC_type   = "1".
            /*RUN INSUR\SOP\GET_SOP.P (LC_ACCKEY + "PRM", LC_TYPE, ld_SOPDAT, OUTPUT LD_SOPFOLIO).
            IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.*/
            LC_type   = "0".
            /*RUN INSUR\SOP\GET_SOP.P (LC_ACCKEY + "BST", LC_TYPE, ld_SOPDAT, OUTPUT LD_SOPBST).
            IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.*/
            
            RUN lib\AddMth.p (INPUT-OUTPUT LD_RIDATE, 12).
            ASSIGN B-POLCOM.NextRIPrem   = LD_RIDATE.

            /*IF pc_type = "R" THEN DO:
               run INSUR\PROD\ALP\getnewendno.P (PRODUCT.PolGenerator, "RNW", output B-POLCOM.endors_no).
            END.
            ELSE B-POLCOM.endors_no = 0.*/

            ASSIGN B-POLCOM.Next_Premium   = GetNewDate (B-POLCOM.Cur_Code,B-POLCOM.ENDInception,"1" + B-POLCOM.Pay_Frq ,NO,NO,NO).
            ASSIGN LC_WORK                 = STRING(POLCOM.Policy_Seq,"9999")
                                             /*INTEGER(SUBSTR(LC_WORK,1,2))*/
                   LI_Year                 = b-smaalp.pol_year - (IF NOT LL_ANIV THEN 1 ELSE 0)
                   LI_SEQ                  = (IF PC_TYPE = "T"  THEN (INTEGER(SUBSTR(LC_WORK,3,4)) + 1) ELSE 0)
                   B-POLCOM.POLICY_SEQ     = (LI_Year * 100) + LI_SEQ
                   B-POLCOM.USER_NO        = GI_USERNO
                   B-POLCOM.Charges        = 0
                   B-POLCOM.Fixed_Stamps   = 0.
                   

            /*IF LL_DEBUG THEN MESSAGE   pc_type SKIP B-POLCOM.EndInception SKIP  B-POLCOM.endors_no.*/

            IF PC_TYPE = "T" THEN ASSIGN B-SMAALP.PLAMD = TRUE.

            ASSIGN B-SMAALP.Pol_year       = B-SMAALP.Pol_year + 1
                   B-SMAALP.PayPrd         = MAX(B-SMAALP.PayPrd  - 1,0) 
                   B-SMAALP.CntrPrd        = MAX(B-SMAALP.CntrPrd - 1,0) 
                   B-SMAALP.ComEntry       = MIN(B-SMAALP.ComEntry + 1,NUM-ENTRIES(B-SMAALP.ComRates))
                   B-SMAALP.AcqEntry       = MIN(B-SMAALP.AcqEntry + 1,NUM-ENTRIES(B-SMAALP.AcqRates))
                   B-SMAALP.Lstupd         = TODAY
                   B-SMAALP.Income         = round(B-SMAALP.Income  * (1 + (B-SMAALP.VarRate  / 100)),0).
            
            IF NOT T-STRALP.TermLifePlan THEN do:
                IF B-SMAALP.Income > 0  and B-SMAALP.PrmPct > 0 
                   then assign B-POLCOM.Anl_Premium = ROUND( (B-SMAALP.PrmPct * B-SMAALP.Income / 100) + Lrndup,0).
                   ELSE assign B-POLCOM.Anl_Premium = ROUND( (B-POLCOM.Anl_Premium * (1 + (B-SMAALP.VarRate  / 100)))  + Lrndup ,0).
            END.

            RUN insur\prod\alp\GET_frqprm.p(BUFFER t-stralp,B-POLCOM.Anl_Premium,B-POLCOM.Pay_Frq,
                                            "POL_SERNO=" + STRING(B-POLCOM.POL_SERNO) + "|",OUTPUT B-POLCOM.NET_FRQ).

            IF t-stralp.prefix = {&SAFIR_PLAN} 
               THEN ASSIGN B-SMAALP.CvrA_Amt       = B-SMAALP.CvrA_Amt + B-POLCOM.Anl_Premium.
               ELSE ASSIGN B-SMAALP.CvrA_Amt       = round(B-SMAALP.CvrA_Amt * (1 + (B-SMAALP.CvrA_Var / 100)),0).

            ASSIGN B-SMAALP.Bst_Amt        = round(B-SMAALP.Bst_Amt  * (1 + (B-SMAALP.Bst_Var  / 100)),0)
                   B-SMAALP.CvrB_Amt       = round(B-SMAALP.CvrB_Amt * (1 + (B-SMAALP.CvrB_Var / 100)),0)
                   B-SMAALP.CvrC_Amt       = round(B-SMAALP.CvrC_Amt * (1 + (B-SMAALP.CvrC_Var / 100)),0)
                   B-SMAALP.CvrE_Amt       = round(B-SMAALP.CvrE_Amt * (1 + (B-SMAALP.CvrE_Var / 100)),0)
                   B-SMAALP.Acc_Amt        = round(B-SMAALP.Acc_Amt  * (1 + (B-SMAALP.Acc_Var  / 100)),0)
                   B-SMAALP.War_Amt        = round(B-SMAALP.War_Amt  * (1 + (B-SMAALP.War_Var  / 100)),0)
                   b-smaalp.Bst_Nbr        = MAX(b-smaalp.Bst_Nbr - (IF LL_BST_ISS THEN 1 ELSE 0),0).

            IF b-smaalp.Bst_Nbr <= 0 THEN ASSIGN b-smaalp.Bst_Nbr = 0
                                                 b-smaalp.bst_amt = 0
                                                 b-smaalp.bst_var = 0
                                                 b-smaalp.bst_startyr = 0
                                                 b-smaalp.bst_eachyr = 0.

            ASSIGN LL_WORK = T-STRALP.CvrBExeedTrm.
            IF  NOT LL_WORK THEN DO:
                ASSIGN Li_WORK = B-SMAALP.CntrPrd. /*(B-SMAALP.CntrPrd - B-SMAALP.Pol_year + 1).*/
                if li_WORK < B-SMAALP.CvrB_Mth then assign B-SMAALP.CvrB_Mth = Li_WORK.
            END.

            
            FIND T-alptrm WHERE T-alptrm.pol_serno = B-polcom.pol_serno EXCLUSIVE NO-WAIT NO-ERROR.
            IF AVAILABLE t-alptrm THEN DO:
               ASSIGN T-ALPTRM.Beg_Rsrv_dth =  T-ALPTRM.End_Rsrv_dth    
                      T-ALPTRM.Beg_Rsrv_Ptd =  T-ALPTRM.End_Rsrv_Ptd    
                      T-ALPTRM.Beg_Rsrv_Acc =  T-ALPTRM.End_Rsrv_Acc    
                      T-ALPTRM.Beg_Rsrv_War =  T-ALPTRM.End_Rsrv_War. 
               IF PC_TYPE = "T" THEN 
                    ASSIGN T-ALPTRM.Min_Rate_Dth =  T-ALPTRM.EMin_Rate_Dth
                           T-ALPTRM.Min_Rate_Ptd =  T-ALPTRM.EMin_Rate_Ptd.
               ELSE ASSIGN T-ALPTRM.Min_Rate_Dth =  0
                           T-ALPTRM.Min_Rate_Ptd =  0.
            END.

            /*IF LL_DEBUG THEN MESSAGE "FOR EACH B-ALPINS".*/
            ASSIGN LI_MAXAGE = 0.
            FOR EACH B-ALPINS WHERE B-ALPINS.pol_serno = b-polcom.pol_serno:
                ASSIGN B-ALPINS.INSAGE = B-ALPINS.INSAGE + 1
                       LI_MAXAGE       = MAX(LI_MAXAGE,B-ALPINS.INSAGE).
                /*  Get PTD Cover per Insured */
                IF  B-ALPINS.INSAGE >= T-STRALP.DisabilityMaxTermAge THEN DO:
                    FIND B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-ALPINS.Pol_SerNo AND
                                           B-ALPINSCVR.PIN       = B-ALPINS.PIN AND
                                           B-ALPINSCVR.Cover     = {&PTD_CVR_CODE}
                                           EXCLUSIVE NO-WAIT no-error.
                    if available B-ALPINSCVR THEN DELETE B-ALPINSCVR.
                END.
                /*  Get Accident Cover per Insured */
                IF  B-ALPINS.INSAGE >= T-STRALP.AccdMaxTermAge THEN DO:
                    FIND B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-ALPINS.Pol_SerNo AND
                                           B-ALPINSCVR.PIN       = B-ALPINS.PIN AND
                                           B-ALPINSCVR.Cover     = {&ACC_CVR_CODE} 
                                           EXCLUSIVE NO-WAIT no-error.
                    if available B-ALPINSCVR THEN DELETE B-ALPINSCVR.
                END.
                /*  Get War Cover per Insured */
                IF  B-ALPINS.INSAGE >= T-STRALP.WARMaxTermAge THEN DO:
                    FIND B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-ALPINS.Pol_SerNo AND
                                           B-ALPINSCVR.PIN       = B-ALPINS.PIN AND
                                           B-ALPINSCVR.Cover     = {&WAR_CVR_CODE} 
                                           EXCLUSIVE NO-WAIT no-error.
                    if available B-ALPINSCVR THEN DELETE B-ALPINSCVR.
                END.
           END.
              
           IF LI_MAXAGE >= T-STRALP.CoverBMaxTermAge THEN 
              ASSIGN B-SMAALP.CvrB_Amt       = 0
                     B-SMAALP.CvrB_PCT       = 0
                     B-SMAALP.CvrB_VAR       = 0
                     B-SMAALP.CvrB_MTH       = 0.

           IF LI_MAXAGE >= T-STRALP.CoverCMaxTermAge THEN 
              ASSIGN B-SMAALP.CvrC_Amt       = 0
                     B-SMAALP.CvrC_PCT       = 0
                     B-SMAALP.CvrC_VAR       = 0.

           IF NOT CAN-FIND(FIRST B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-polcom.Pol_SerNo AND
                                 B-ALPINSCVR.Cover     = {&ACC_CVR_CODE} NO-LOCK) THEN do:
              ASSIGN B-SMAALP.Acc_Amt       = 0
                     B-SMAALP.Acc_PCT       = 0
                     B-SMAALP.Acc_VAR       = 0
                     B-SMAALP.Acc_Rate      = 0.
           END.
          
           
           IF NOT CAN-FIND(FIRST B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-polcom.Pol_SerNo AND
                                 B-ALPINSCVR.Cover     = {&WAR_CVR_CODE} NO-LOCK) THEN do:
              ASSIGN B-SMAALP.War_Amt       = 0
                     B-SMAALP.War_PCT       = 0
                     B-SMAALP.War_VAR       = 0
                     B-SMAALP.War_Rate      = 0
                     B-SMAALP.War_MAX       = 0.
           END.
           IF NOT CAN-FIND(FIRST B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-polcom.Pol_SerNo AND
                                 B-ALPINSCVR.Cover     = {&PTD_CVR_CODE} NO-LOCK) THEN do:
              ASSIGN B-SMAALP.PTD_PCT_DTH   = 0.
           END.
           /*IF LL_DEBUG THEN MESSAGE "FOR EACH B-ALPDPND".*/
           ASSIGN LD_WORK = 0
                  LI_WORK = 0.
           FOR EACH B-ALPDPND WHERE B-ALPDPND.pol_serno = b-polcom.pol_serno:
               ASSIGN B-ALPDPND.Dp_Age = B-ALPDPND.Dp_Age + 1.
               IF  B-ALPDPND.Dp_Age >= B-ALPDPND.DP_SCHL_TERM_AGE THEN
                   ASSIGN B-ALPDPND.Dp_Schooling  = 0
                          B-ALPDPND.Dp_CvrC_pct   = 0.
               ELSE DO:
                   IF T-STRALP.EducationPlan 
                      THEN ASSIGN B-ALPDPND.Dp_Schooling  = round(B-ALPDPND.Dp_Schooling  * (1 + (B-SMAALP.CvrC_Var / 100)),0).
                      ELSE ASSIGN B-ALPDPND.Dp_Schooling  = ROUND(((B-ALPDPND.Dp_CvrC_pct / B-SMAALP.CVRC_PCT) * B-SMAALP.CvrC_amt),0).
               END.
               ASSIGN LD_WORK = LD_WORK + B-ALPDPND.Dp_Schooling
                      LI_WORK = LI_WORK + B-ALPDPND.Dp_CvrC_pct.

               IF T-STRALP.EducationPlan THEN DO:
                  ASSIGN B-ALPDPND.Dp_UNIVERSITY = round(B-ALPDPND.Dp_UNIVERSITY * (1 + (B-ALPDPND.Dp_unv_Var / 100)),0).
                  IF  B-ALPDPND.Dp_Age >= (B-ALPDPND.Dp_unv_st_age + B-ALPDPND.Dp_unv_yr) THEN DO:
                      ASSIGN B-ALPDPND.Dp_UNIVERSITY = 0.
                  END.
                  IF  B-ALPDPND.Dp_Age >= B-ALPDPND.Dp_unv_st_age AND B-ALPDPND.Dp_UNIVERSITY > 0 THEN DO:
                      /* ATTENTION: Issue Payment for child when issuing this proposal if same conditions exist*/
                  END.
               END.
           END.
           IF T-STRALP.EducationPlan AND LD_WORK <> B-SMAALP.CvrC_amt THEN
              ASSIGN B-SMAALP.CvrC_amt = LD_WORK.

           IF NOT T-STRALP.EducationPlan AND LI_WORK <> B-SMAALP.CVRC_PCT THEN 
              ASSIGN B-SMAALP.CvrC_amt = ROUND((LI_WORK / B-SMAALP.CVRC_PCT) * B-SMAALP.CvrC_amt,0)
                     B-SMAALP.CVRC_PCT = LI_WORK.

           IF (T-STRALP.EducationPlan AND B-SMAALP.CvrC_amt = 0) OR 
              (NOT T-STRALP.EducationPlan AND B-SMAALP.CVRC_PCT = 0) THEN 
               ASSIGN B-SMAALP.CvrC_Amt       = 0
                      B-SMAALP.CvrC_PCT       = 0
                      B-SMAALP.CvrC_VAR       = 0.

           ASSIGN LD_WORK               = T-STRALP.MgtFeeCashValue
                  B-SMAALP.SoPortFolio  = LD_SOPFOLIO
                  B-SMAALP.Sop_Inv      = ld_sopbst
                  B-SMAALP.ManagFees    = ROUND(LD_SOPFOLIO * LD_WORK / 100,2)
                  B-SMAALP.PREM_NO      = 0
                  B-SMAALP.Frq_Sop      = 0
                  LL_UPDAT              = TRUE
                  LC_OPTION             = ""
                  LC_METHOD             = "2".   
           /*
           IF pc_type = "T" AND 
              B-SMAALP.War_max <> T-STRALP.WarMaxAmt AND 
              T-STRALP.WarMaxAmt <> 0 AND B-SMAALP.War_max <> 0 THEN DO:

              MESSAGE "Difference in WAR Maximum Amount between Contract (" + STRING(B-SMAALP.War_max) + ")" SKIP
                      " and Strategy (" + STRING(T-STRALP.WarMaxAmt) + ")" SKIP(1)
                      "Do you want to apply The Startegy Limit? "
                      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                  
   TITLE "ATTENTION!" UPDATE choice AS LOGICAL.
              IF choice THEN ASSIGN B-SMAALP.War_max = T-STRALP.WarMaxAmt.
           END.
           */
           ASSIGN LC_ERR = "".
           IF T-STRALP.TermLifePlan THEN do:
               ASSIGN ll_updat = TRUE.
               run value(getprogram("INSUR\PROD\ALP\Renewal\TENTPRECOMPUT.P",gl_develop))(BUFFER T-POLCOM, LL_UPDAT, LC_OPTION, LC_METHOD).
               ASSIGN LC_ERR = RETURN-VALUE.
               IF LC_ERR = "" THEN DO:
                  FIND FIRST T-TCHTBL WHERE T-TCHTBL.Station_No  = GC_STATION 
                                        AND T-TCHTBL.Tch_Option  = LC_OPTION
                                        AND T-TCHTBL.Year_Seq    = 1 NO-LOCK NO-ERROR.
                  IF NOT AVAIL T-TCHTBL OR T-TCHTBL.PREMIUM <> B-POLCOM.ANL_PREMIUM THEN DO:
                     ASSIGN LC_ERR = "Error difference between original premium and computed premium - " + trim(STRING(B-POLCOM.ANL_PREMIUM)) + " - " + trim(STRING(T-TCHTBL.PREMIUM)).
                  END.
               END.
           END.
           /*
           IF lc_err <> "" THEN DO:
                FIND POLSPCL WHERE POLSPCL.Pol_SerNo = b-POLCOM.Pol_SerNo
                           AND POLSPCL.RecType   = "9"
                           AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
                IF NOT AVAILABLE POLSPCL THEN DO:
                  CREATE POLSPCL.
                  ASSIGN POLSPCL.Pol_SerNo   = b-POLCOM.Pol_SerNo
                         POLSPCL.RecType     = "9"  
                         POLSPCL.RecNo       = 0
                         POLSPCL.UserDefined = yes.
                END.  
                ASSIGN POLSPCL.Details = lc_err /*RETURN-VALUE*/
                       B-POLCOM.STATUS_CODE = "0".
           END.
           ELSE
           */
           RETURN LC_ERR.


           /*run value(getprogram("INSUR\PROD\ALP\PRECOMPUT.P",gl_develop))(b-POLCOM.pol_serno, LL_UPDAT, LC_OPTION, LC_METHOD).
           IF RETURN-VALUE <> "" THEN DO:
                FIND POLSPCL WHERE POLSPCL.Pol_SerNo = b-POLCOM.Pol_SerNo
                           AND POLSPCL.RecType   = "9"
                           AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
                IF NOT AVAILABLE POLSPCL THEN DO:
                  CREATE POLSPCL.
                  ASSIGN POLSPCL.Pol_SerNo   = b-POLCOM.Pol_SerNo
                         POLSPCL.RecType     = "9"  
                         POLSPCL.RecNo       = 0
                         POLSPCL.UserDefined = yes.
                END.  
                ASSIGN POLSPCL.Details = RETURN-VALUE
                       B-POLCOM.STATUS_CODE = "0".
           END.
           ELSE DO:
               ASSIGN B-POLCOM.ENDPREM  = TRIM(STRING(B-POLCOM.NETFIRST, "->>>>>>>>>>>9.99<"))
                      B-POLCOM.STATUS_CODE = "9".
               IF pc_type = "T" THEN DO:
                  RUN INSUR\PROD\ALP\CmpAlpStamps.p(BUFFER b-polcom, OUTPUT ld_fstp, OUTPUT ld_chg).
                  IF RETURN-VALUE = "" THEN DO:
                     ASSIGN b-polcom.charges = ld_chg
                            b-polcom.FIXED_STAMPS = LD_FSTP
                            B-POLCOM.Total_Premium = B-POLCOM.Anl_Premium + B-POLCOM.Policy_Cost + 
                                                     b-polcom.charges + b-polcom.FIXED_STAMPS.
                  END.
               END.
               IF PC_TYPE = "T" THEN do:
                  FIND POLCOM WHERE POLCOM.POL_SERNO = PI_NewSerno NO-LOCK  NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE POLCOM THEN UNDO REPL-POL, RETURN "ERROR".
                  FIND SMAALP WHERE SMAALP.POL_SERNO = Pi_NewSerno EXCLUSIVE NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE SMAALP THEN DO:
                     IF LOCKED SMAALP THEN UNDO REPL-POL, RETRY.
                                      ELSE UNDO REPL-POL, RETURN "ERROR".
                  END.
                  ASSIGN LC_WORK = "ORG_PRM="     + STRING(POLCOM.Anl_Premium)  + "|" +
                                   "ORG_ACQY="    + STRING(SMAALP.AcqEntry)     + "|" +
                                   "ORG_ACQ="     + SMAALP.AcqRates             + "|" +
                                   "ORG_COMY="    + STRING(SMAALP.ComEntry)     + "|" +
                                   "ORG_COM="     + SMAALP.ComRates             + "|" +
                                   "ORG_INCOME="  + STRING(SMAALP.INCOME)       + "|" +
                                   "ORG_CVRA_AMT=" + STRING(SMAALP.CVRA_AMT)    + "|" +
                                   "ORG_CVRA_PCT=" + STRING(SMAALP.CVRA_PCT)    + "|" +
                                   "ORG_CVRB_AMT=" + STRING(SMAALP.CVRA_AMT)    + "|" +
                                   "ORG_CVRB_PCT=" + STRING(SMAALP.CVRA_PCT)    + "|" +
                                   "ORG_CVRC_AMT=" + STRING(SMAALP.CVRA_AMT)    + "|" +
                                   "ORG_CVRC_PCT=" + STRING(SMAALP.CVRA_PCT).

                  FIND ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo
                                AND ALPINS.PIN       = POLCOM.InsPin   NO-LOCK NO-ERROR.
                  if available ALPINS THEN DO:
                     LC_WORK = LC_WORK + "|" + "ORG_TAG=" + STRING(ALPINS.Trmage).
                  end.
                  /* ATTENTION: DO WE NEED THIS
                  FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo
                                   AND ALPINSCVR.PIN       = POLCOM.InsPin
                                   AND ALPINSCVR.Cover     = {&DEATH_COVER} 
                                  NO-LOCK no-error.
                  if available ALPINSCVR THEN DO:
                     LC_WORK = LC_WORK + "|" + "ORG_SAR="   + STRING(ALPINSCVR.SumAtRisk)
                                       + "|" + "ORG_SUBRD=" + STRING(ALPINSCVR.CvrSubr)
                                       + "|" + "ORG_SUBRM=" + STRING(ALPINSCVR.Add_Subr)
                                       + "|" + "ORG_SUBRY=" + STRING(ALPINSCVR.Add_Subryr).
                  end.                          

                  FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo
                                   AND ALPINSCVR.PIN       = POLCOM.InsPin
                                   AND ALPINSCVR.Cover     = {&PTD_COVER} NO-LOCK no-error.
                  if available ALPINSCVR THEN DO:
                     LC_WORK = LC_WORK + "|" + "ORG_SUBRP=" + STRING(ALPINSCVR.CvrSubr).
                  end.
                  */
                  LC_ACQ_T = "".
                  DO LI_WORK = 1 TO NUM-ENTRIES(SMAALP.AcqRates):
                     FIND FIRST T-TCHTBL WHERE T-TCHTBL.Station_No  = GC_STATION 
                                           AND T-TCHTBL.Tch_Option  = ""
                                           AND T-TCHTBL.Year_Seq    = LI_WORK
                                           NO-LOCK NO-ERROR.
                     IF NOT AVAILABLE t-tchtbl THEN ASSIGN LC_ACQ_T = LC_ACQ_T + "," + STRING(0).
                     ELSE DO:
                          ASSIGN LD_WORK  = ROUND(t-tchtbl.Acquisition * 100 / t-tchtbl.Premium , 2) * 100
                                 LC_ACQ_T = LC_ACQ_T + "," + STRING(LD_WORK).
                     END.
                  END.
                  ASSIGN LC_ACQ_T = SUBSTR(LC_ACQ_T,2)
                         LC_WORK = LC_WORK + "|" + "ORG_ACQT=" + LC_ACQ_T.

                   ASSIGN SMAALP.AMND_DATA = LC_WORK.
                   RELEASE SMAALP.
               END.
           END.*/

           /* Compute premium to issue */
END.
RETURN "".

PROCEDURE GET_ACTUAL_CV:
/*
DEFINE PARAMETER BUFFER POLCOM FOR POLCOM.
DEFINE INPUT  PARAMETER PD_SOPDATE  AS DATE NO-UNDO.
DEFINE OUTPUT PARAMETER PD_SOP      AS DEC  NO-UNDO.
DEFINE OUTPUT PARAMETER PD_SOPI     AS DEC  NO-UNDO.

    DEF VAR LC_WORK  AS CHAR NO-UNDO.
    DEF VAR LC_LIST  AS CHAR NO-UNDO.
    DEF VAR LC_VALUE AS CHAR NO-UNDO.
    DEF VAR I        AS INT  NO-UNDO.
    DEF VAR LD_AMT   AS DEC  NO-UNDO.
    DEF VAR LD_DATE  AS DATE  NO-UNDO.
    DEF VAR LD_TMP   AS DATE  NO-UNDO.

    /* Get Cash Value */
    ASSIGN LC_WORK = TRIM(POLCOM.PRODUCT) + "/" + STRING(POLCOM.POLICY_NO)
           LD_TMP  = PD_SOPDATE
           LD_DATE = PD_SOPDATE - 1
           LD_DATE = MIN(LD_DATE,TODAY)
           PD_SOPI = 0.
    RUN lib\SUBMth.p (INPUT-OUTPUT LD_TMP, 12).
    RUN INSUR\FUNDS\GETCASHVALUE.P(POLCOM.PIN,LC_WORK,LD_DATE,POLCOM.CUR_CODE,OUTPUT LC_LIST,OUTPUT LC_VALUE).
    IF RETURN-VALUE <> "" THEN RETURN "Could not get the Contract Cash Value!".
    ASSIGN PD_SOP = DEC(LC_VALUE).

    IF LD_DATE < PD_SOPDATE THEN DO:
       ASSIGN PD_SOP = PD_SOP + (PD_SOP * ((T-STRALP.TchRate / 100) * (PD_SOPDATE - LD_DATE) / (PD_SOPDATE - LD_TMP))).
    END.

    /* Add Unapid and Not Invested amount */
    ASSIGN LC_WORK = "U,W".
    DO  I = 1 TO NUM-ENTRIES(LC_WORK):
        ASSIGN LC_LIST = ENTRY(I,LC_WORK).
        FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_LIST
                          AND UNPAID.PRODUCT    = POLCOM.PRODUCT
                          AND UNPAID.POLICY_NO  = POLCOM.POLICY_NO NO-LOCK,
            EACH SUBFYL  WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK,
            EACH ALPSUBS OF UNPAID WHERE ALPSUBS.Issu_Type = "P" 
                                     AND ALPSUBS.Cr_acc_done = FALSE NO-LOCK:
            IF  SUBFYL.Inception >= PD_SOPDATE THEN NEXT.
            ASSIGN LD_AMT =  ALPSUBS.Aloc_amt.
            IF  SUBFYL.Expiry > PD_SOPDATE THEN 
                ASSIGN LD_AMT =  ALPSUBS.Aloc_amt * (PD_SOPDATE - SUBFYL.Inception) / (SUBFYL.Expiry - SUBFYL.Inception).
            ASSIGN PD_SOP = PD_SOP + LD_AMT.   
        END.
    END.
    
    /* Add not issued and not invested amount*/
    ASSIGN LD_AMT = 0.
    IF PD_SOPDATE > polcom.Next_Premium THEN DO:
       ASSIGN LD_AMT = SMAALP.Aloc_amt * (PD_SOPDATE - polcom.Next_Premium ) / (PD_SOPDATE - LD_TMP)
              PD_SOP = PD_SOP + LD_AMT.
    END.

    ASSIGN PD_SOP = ROUND(PD_SOP,0).

    /* ATTENTION: STILL TO COMPUTE INVESTMENT SOP */

    RETURN "".
*/
END PROCEDURE.

