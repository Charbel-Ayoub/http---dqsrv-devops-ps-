/*
   Create New Image for ALP policy as Anniversary Amendment or Anniversary renewal record.
*/

{incl\sysvar.i}
{incl\GetNewDate.i}
{incl\getprog.i}
{INSUR\PROD\ALP\KYNCVRS.I}
{INSUR\PROD\ALP\ALPTCH.I "NEW"}
{INSUR\PROD\ALP\ALPTRN.I "NEW"}
{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}

DEF INPUT PARAMETER pi_newserno AS INT NO-UNDO.
DEF INPUT PARAMETER pi_oldserno AS INT NO-UNDO.
DEF INPUT PARAMETER Pc_type     AS CHAR NO-UNDO.
DEF INPUT PARAMETER ll_debug    AS LOG NO-UNDO.

DEF BUFFER b-polcom     FOR polcom.
DEF BUFFER Bb-polcom    FOR polcom.
DEF BUFFER R-polcom     FOR polcom.
DEF BUFFER b-smaalp     FOR smaalp.
DEF BUFFER b-alpdpnd    FOR alpdpnd.
DEF BUFFER b-Alpins     FOR Alpins.
DEF BUFFER b-Alpinscvr  FOR Alpinscvr.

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
DEF VAR ld_sopbst1  AS DEC              NO-UNDO.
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
DEF VAR LC_ALOC_T   AS CHAR             NO-UNDO.
DEF VAR ld_fstp     AS DEC              NO-UNDO.
DEF VAR ld_chg      AS DEC              NO-UNDO.
DEF VAR LC_ACCKEY   AS CHAR             NO-UNDO.
DEF VAR LC_TYPE     AS CHAR             NO-UNDO.
DEF VAR LD_CASHVALUE   AS DEC           NO-UNDO.
DEF VAR LD_CASHVALUE2  AS DEC           NO-UNDO.
DEF VAR LD_AVAILABLE   AS DEC           NO-UNDO.
DEF VAR LD_AVAILABLE1  AS DEC           NO-UNDO.
DEF VAR LC_Notes    AS CHAR             NO-UNDO. /* rk */
DEF VAR LI_Recno    AS INT              NO-UNDO. /* rk */

 IF LL_DEBUG THEN MESSAGE "in newimage.p".
 
 REPL-POL:
 DO TRANSACTION
     ON ERROR  UNDO REPL-POL, RETURN "ERROR-1"
     ON ENDKEY UNDO REPL-POL, RETURN "ERROR-2"
     ON STOP   UNDO REPL-POL, RETURN "ERROR-3"
     ON QUIT   UNDO REPL-POL, RETURN "ERROR-4":
         
            FIND POLCOM WHERE POLCOM.POL_SERNO = pi_newserno NO-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE POLCOM THEN DO:
              IF LOCKED POLCOM THEN UNDO REPL-POL, RETRY.
                                 ELSE UNDO REPL-POL, RETURN "NO-POLCOM".
            END.
            
            ASSIGN LL_ANIV = TRUE. /* Attention: should be changed when developping amendment any time */ 

            RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_prdalp,OUTPUT li_fltseq).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            CREATE T-STRALP.
            ASSIGN T-STRALP.Product = LC_prdalp
                   T-STRALP.Str_No  = li_fltseq
                   T-STRALP.LstCur  = polcom.cur_code.
            RELEASE T-STRALP.
            RUN INSUR\PROD\ALPFILLSTR.P.
            IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".
            FIND FIRST T-STRALP NO-LOCK NO-ERROR.
            
            FIND SMAALP WHERE SMAALP.POL_SERNO = pi_newserno NO-LOCK NO-ERROR.
            IF NOT AVAILABLE SMAALP THEN DO:
              IF LOCKED SMAALP THEN UNDO REPL-POL, RETRY.
                                 ELSE UNDO REPL-POL, RETURN "NO-SMAALP-ERROR".
            END.

            RUN insur\prod\alp\GetBstAmount.p(BUFFER SMAALP,POLCOM.PAY_FRQ,OUTPUT LD_WORK).
            ASSIGN LL_BST_ISS = (LD_WORK > 0).

            FIND Product WHERE Product.product = polcom.product NO-LOCK NO-ERROR.
            IF NOT AVAILABLE Product THEN DO:
              IF LOCKED Product THEN UNDO REPL-POL, RETRY.
                                ELSE UNDO REPL-POL, RETURN "PRODUCT-ERROR".
            END.
            FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
            FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAIL B-POLCOM OR NOT AVAIL B-SMAALP THEN DO:
               UNDO REPL-POL, RETURN "NO-POLCOM-2".
            END.

            IF B-POLCOM.EndInception = b-polcom.Expiry AND pc_type = "T" THEN DO:
               RUN lib\AddMth.p (INPUT-OUTPUT b-polcom.Expiry, 12). 
               ASSIGN B-SMAALP.PayPrd  = B-SMAALP.PayPrd  + 1
                      B-SMAALP.CntrPrd = B-SMAALP.CntrPrd + 1. 
               FIND POLCOM WHERE POLCOM.POL_SERNO = pi_newserno NO-LOCK NO-WAIT NO-ERROR.
               FIND SMAALP WHERE SMAALP.POL_SERNO = pi_newserno NO-LOCK NO-ERROR.
               IF NOT AVAIL POLCOM OR NOT AVAIL SMAALP THEN DO:
                  UNDO REPL-POL, RETURN "NO-POLCOM-3".
               END.

            END.
            IF LL_DEBUG THEN MESSAGE "FIND B-POLCOM".
              
            ASSIGN LD_nwDate = b-polcom.Expiry.
		    REPEAT WHILE LD_nwDate >= b-polcom.Next_Premium: 
		        RUN lib\SubMth.p (INPUT-OUTPUT LD_nwDate, 12).
		    end.
            ASSIGN LD_nwDate1 = LD_nwDate.
            RUN lib\AddMth.p (INPUT-OUTPUT LD_nwDate, 12).
            IF LD_NWDATE > B-POLCOM.EndInception AND PC_TYPE <> "R" THEN DO:
               /*ASSIGN B-POLCOM.Inception    = B-POLCOM.EndInception.*/
               ASSIGN B-POLCOM.Inception  = LD_nwDate1.
               /*IF T-STRALP.TermLifePlan THEN
                  ASSIGN B-POLCOM.Inception    = B-POLCOM.EndInception.*/
               RUN SAME_IMAGE(LD_nwDate1, LD_nwDate).
               IF RETURN-VALUE <> "" THEN UNDO REPL-POL, RETURN "ERROR-SAME-IMAGE".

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
           
               RUN FIX_AMND_DATA.
               /*IF RETURN-VALUE <> "" THEN UNDO REPL-POL, RETURN "ERROR".*/
               IF RETURN-VALUE <> "" THEN RETURN "FIX_AMND_DATA-ERROR: " + RETURN-VALUE.
               RETURN "".
            END.

            ASSIGN B-POLCOM.Inception    = ld_nwdate
                   LD_RIDATE             = ld_nwdate
                   B-POLCOM.EndInception = (IF pc_type = "T" THEN ld_nwdate ELSE B-POLCOM.Next_Premium).

            ASSIGN ld_SOPDAT = B-POLCOM.EndInception - 1.
            IF  Product.ULProduct THEN DO:
                ASSIGN LC_ACCKEY = TRIM(polcom.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/" 
                       LC_type   = "1".
                RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (pi_oldserno,LC_ACCKEY + "PRM", LC_TYPE, ld_SOPDAT, OUTPUT LD_SOPFOLIO, OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
                                         /*RUN INSUR\Prod\ALP\Transactions\GET_SOP.P (POLCOM.POL_SERNO,LC_ACCKEY + "PRM", LC_TYPE, ld_SOPDAT, OUTPUT LD_SOPFOLIO, OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).*/
                IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
                ASSIGN LC_type    = "0"
                       LD_SOPBST  = 0
                       LD_SOPBST1 = 0.
                 RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY + "BST", LC_TYPE, ld_SOPDAT, OUTPUT LD_SOPBST1, OUTPUT LD_CASHVALUE2, OUTPUT LD_AVAILABLE1). 
                 IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.                                                                                                                                                  
                 ASSIGN  LD_SOPBST  = LD_SOPBST1.
            END.

            RUN lib\AddMth.p (INPUT-OUTPUT LD_RIDATE, 12).
            ASSIGN B-POLCOM.NextRIPrem   = LD_RIDATE.
          
            IF pc_type = "R" THEN DO:
               run INSUR\PROD\ALP\getnewendno.P (PRODUCT.PolGenerator, "RNW", output B-POLCOM.endors_no).
               
            END.
            ELSE B-POLCOM.endors_no = 0.

            ASSIGN B-POLCOM.Next_Premium   = GetNewDate (B-POLCOM.Cur_Code,B-POLCOM.ENDInception,"1" + B-POLCOM.Pay_Frq ,NO,NO,NO).
            ASSIGN LC_WORK                 = STRING(POLCOM.Policy_Seq,"9999")
                                             /*INTEGER(SUBSTR(LC_WORK,1,2))*/
                   LI_Year                 = b-smaalp.pol_year - (IF NOT LL_ANIV THEN 1 ELSE 0)
                   LI_SEQ                  = (IF PC_TYPE = "T"  THEN (INTEGER(SUBSTR(LC_WORK,3,4)) + 1) ELSE 1)
                   B-POLCOM.POLICY_SEQ     = (LI_Year * 100) + LI_SEQ
                   B-POLCOM.USER_NO        = GI_USERNO
                   B-POLCOM.Charges        = 0
                   B-POLCOM.Fixed_Stamps   = 0.
            
                IF PC_TYPE = "T" THEN DO:       
                   REPEAT:
                       ASSIGN LI_SEQ = LI_SEQ - 1.
                       FIND BB-POLCOM WHERE BB-POLCOM.REC_TYPE   = "1" AND
                                            BB-POLCOM.PRODUCT    = B-POLCOM.PRODUCT AND
                                            BB-POLCOM.POLICY_NO  = B-POLCOM.POLICY_NO AND
                                            BB-POLCOM.POLICY_SEQ = (LI_Year * 100) + LI_SEQ
                                            NO-LOCK NO-ERROR.
                       IF NOT AVAILABLE BB-POLCOM THEN DO:
                          FIND BB-POLCOM WHERE BB-POLCOM.REC_TYPE   = "2" AND
                                               BB-POLCOM.PRODUCT    = B-POLCOM.PRODUCT AND
                                               BB-POLCOM.POLICY_NO  = B-POLCOM.POLICY_NO AND
                                               BB-POLCOM.POLICY_SEQ = (LI_Year * 100) + LI_SEQ
                                               NO-LOCK NO-ERROR.
                          IF NOT AVAILABLE BB-POLCOM THEN LEAVE.
                       END.
                       ASSIGN LI_SEQ  = LI_SEQ + 2
                              B-POLCOM.POLICY_SEQ     = (LI_Year * 100) + LI_SEQ.
                   END.
                END.
            
            IF LL_DEBUG THEN MESSAGE   pc_type SKIP B-POLCOM.EndInception SKIP  B-POLCOM.endors_no.

            IF PC_TYPE = "T" THEN ASSIGN B-SMAALP.PLAMD = TRUE.
            ASSIGN B-SMAALP.Pol_year       = B-SMAALP.Pol_year + 1
                   B-SMAALP.Trmp_prd       = MAX(B-SMAALP.Trmp_prd - 1,0)      /* R.K 18 April 06 */
                   B-SMAALP.PayPrd         = MAX(B-SMAALP.PayPrd  - 1,0) 
                   B-SMAALP.CntrPrd        = MAX(B-SMAALP.CntrPrd - 1,0) 
                   B-SMAALP.ComEntry       = MIN(B-SMAALP.ComEntry + 1,NUM-ENTRIES(B-SMAALP.ComRates))
                   B-SMAALP.AcqEntry       = MIN(B-SMAALP.AcqEntry + 1,NUM-ENTRIES(B-SMAALP.AcqRates))
                   B-SMAALP.Lstupd         = TODAY
                   B-SMAALP.Income         = round(B-SMAALP.Income  * (1 + (B-SMAALP.VarRate  / 100)),0).

            /*delete related records if trmp-period is zero (rima)*/
            IF  B-SMAALP.Trmp_prd = 0 THEN DO:
                RUN DELETE_TRMPLIN.
                /*edit smaalp*/
                ASSIGN B-SMAALP.Trmp_AnlPrm  = 0
                       B-SMAALP.Trmp_FRQPrm  = 0
                       B-SMAALP.Trmp_PIN     = 0
                       B-SMAALP.Trmp_Prd     = 0.
            END.

            if B-SMAALP.Income > 0  and B-SMAALP.PrmPct > 0 
               then assign B-POLCOM.Anl_Premium = ROUND( (B-SMAALP.PrmPct * B-SMAALP.Income / 100) + Lrndup,0).
               ELSE assign B-POLCOM.Anl_Premium = ROUND( (B-POLCOM.Anl_Premium * (1 + (B-SMAALP.VarRate  / 100)))  + Lrndup ,0).
            
            RUN insur\prod\alp\GET_frqprm.p(BUFFER t-stralp,B-POLCOM.Anl_Premium,B-POLCOM.Pay_Frq,
                                            "POL_SERNO=" + STRING(B-POLCOM.POL_SERNO) + "|",OUTPUT B-POLCOM.NET_FRQ).
            IF B-SMAALP.TRMP_PIN <> 0 THEN DO:
               assign B-POLCOM.Anl_Premium = B-POLCOM.Anl_Premium + B-SMAALP.Trmp_AnlPrm
                      B-POLCOM.NET_FRQ     = B-POLCOM.NET_FRQ     + B-SMAALP.Trmp_FRQPrm.
            END.
            IF t-stralp.prefix = {&SAFIR_PLAN} 
               THEN ASSIGN B-SMAALP.CvrA_Amt       = B-SMAALP.CvrA_Amt + B-POLCOM.Anl_Premium.
               ELSE ASSIGN B-SMAALP.CvrA_Amt       = round(B-SMAALP.CvrA_Amt * (1 + (B-SMAALP.CvrA_Var / 100)),0).

            ASSIGN B-SMAALP.Bst_Amt        = round(B-SMAALP.Bst_Amt  * (1 + (B-SMAALP.Bst_Var  / 100)),0)
                   B-SMAALP.CvrB_Amt       = round(B-SMAALP.CvrB_Amt * (1 + (B-SMAALP.CvrB_Var / 100)),0)
                   B-SMAALP.CvrC_Amt       = round(B-SMAALP.CvrC_Amt * (1 + (B-SMAALP.CvrC_Var / 100)),0)
                   B-SMAALP.CvrE_Amt       = round(B-SMAALP.CvrE_Amt * (1 + (B-SMAALP.CvrE_Var / 100)),0)
                   /*B-SMAALP.Acc_Amt        = round(B-SMAALP.Acc_Amt  * (1 + (B-SMAALP.Acc_Var  / 100)),0)*/ /*REQUEST#7782*/
                   B-SMAALP.Acc_Amt        = (IF NOT t-stralp.EducationPlan THEN round(B-SMAALP.Acc_Amt  * (1 + (B-SMAALP.Acc_Var  / 100)),0)
                                              ELSE MIN(round(B-SMAALP.Acc_Amt  * (1 + (B-SMAALP.Acc_Var  / 100)),0),T-STRALP.AccdMaxAmt)) /*REQUEST#7782*/
                   B-SMAALP.War_Amt        = round(B-SMAALP.War_Amt  * (1 + (B-SMAALP.War_Var  / 100)),0)
                   b-smaalp.Bst_Nbr        = MAX(b-smaalp.Bst_Nbr - (IF LL_BST_ISS THEN 1 ELSE 0),0).

            IF b-smaalp.Bst_Nbr = 0 THEN ASSIGN b-smaalp.bst_amt = 0
                                                b-smaalp.bst_var = 0
                                                b-smaalp.bst_startyr = 0
                                                b-smaalp.bst_eachyr = 0.

            ASSIGN LL_WORK = T-STRALP.CvrBExeedTrm.
            IF  NOT LL_WORK THEN DO:
                ASSIGN Li_WORK = B-SMAALP.CntrPrd. /*(B-SMAALP.CntrPrd - B-SMAALP.Pol_year + 1).*/
                if li_WORK < B-SMAALP.CvrB_Mth then assign B-SMAALP.CvrB_Mth = Li_WORK.
            END.

            IF ll_debug THEN  MESSAGE "for each alptrm".
            FIND alptrm WHERE alptrm.pol_serno = B-polcom.pol_serno EXCLUSIVE NO-WAIT NO-ERROR.
            IF AVAILABLE alptrm THEN DO:
               ASSIGN ALPTRM.Beg_Rsrv_dth =  ALPTRM.End_Rsrv_dth    
                      ALPTRM.Beg_Rsrv_Ptd =  ALPTRM.End_Rsrv_Ptd    
                      ALPTRM.Beg_Rsrv_Acc =  ALPTRM.End_Rsrv_Acc    
                      ALPTRM.Beg_Rsrv_War =  ALPTRM.End_Rsrv_War.
               IF PC_TYPE = "T" THEN 
                    ASSIGN ALPTRM.Min_Rate_Dth =  ALPTRM.EMin_Rate_Dth
                           ALPTRM.Min_Rate_Ptd =  ALPTRM.EMin_Rate_Ptd.
               ELSE ASSIGN ALPTRM.Min_Rate_Dth =  0
                           ALPTRM.Min_Rate_Ptd =  0.
            END.
            IF LL_DEBUG THEN MESSAGE "FOR EACH B-ALPINS".
            ASSIGN LI_MAXAGE = 0.
            FOR EACH B-ALPINS WHERE B-ALPINS.pol_serno = b-polcom.pol_serno:
                ASSIGN B-ALPINS.INSAGE = B-ALPINS.INSAGE + 1
                       LI_MAXAGE       = MAX(LI_MAXAGE,B-ALPINS.INSAGE).
                /*DEATH TRMPLIN*/
                IF B-ALPINS.PIN = B-SMAALP.TRMP_PIN AND B-ALPINS.INSAGE >= B-ALPINS.TrmAge
                THEN DO:
                    FIND B-ALPINSCVR WHERE B-ALPINSCVR.Pol_SerNo = B-ALPINS.Pol_SerNo AND
                                           B-ALPINSCVR.PIN       = B-ALPINS.PIN AND
                                           B-ALPINSCVR.Cover     = {&DEATH_CVR_CODE}
                                           EXCLUSIVE NO-WAIT no-error.
                    if available B-ALPINSCVR THEN DELETE B-ALPINSCVR.
                END.
                /*  Get PTD Cover per Insured */
                IF  B-ALPINS.INSAGE >= (IF B-ALPINS.PIN <> B-SMAALP.TRMP_PIN THEN T-STRALP.DisabilityMaxTermAge ELSE T-STRALP.TrmpMaxTrmPTDAge)
                THEN DO:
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
           IF LL_DEBUG THEN MESSAGE "FOR EACH B-ALPDPND".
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
                      ELSE DO:
                          ASSIGN B-ALPDPND.Dp_Schooling  = ROUND(((B-ALPDPND.Dp_CvrC_pct / B-SMAALP.CVRC_PCT) * B-SMAALP.CvrC_amt),0).
                          IF B-SMAALP.CVRC_PCT = 0 THEN ASSIGN B-ALPDPND.Dp_Schooling  = 0
                                                               B-ALPDPND.Dp_CvrC_pct   = 0.
                      END.

               END.
               ASSIGN LD_WORK = LD_WORK + B-ALPDPND.Dp_Schooling
                      LI_WORK = LI_WORK + B-ALPDPND.Dp_CvrC_pct.

               IF T-STRALP.EducationPlan THEN DO:
                   
                  ASSIGN B-ALPDPND.Dp_UNIVERSITY = round(B-ALPDPND.Dp_UNIVERSITY * (1 + (B-ALPDPND.Dp_unv_Var / 100)),0).
                  IF  B-ALPDPND.Dp_Age >= (B-ALPDPND.Dp_unv_st_age + B-ALPDPND.Dp_unv_yr) THEN DO:
                      ASSIGN B-ALPDPND.Dp_UNIVERSITY = 0.
                  END.

                  /* r.k 24 02 06 */
                  IF  B-ALPDPND.Dp_Age >= B-ALPDPND.Dp_unv_st_age AND B-ALPDPND.Dp_UNIVERSITY > 0 THEN DO:
                      LC_Notes = LC_Notes + B-ALPDPND.Dp_NAME + "  " + STRING(B-ALPDPND.Dp_Age) + CHR(13).
                  END.
               END.
           END.
           IF LC_Notes <> "" THEN DO:

              FIND LAST POLSPCL WHERE POLSPCL.Pol_SerNo = B-POLCOM.Pol_SerNo
                                  AND POLSPCL.RecType   = "4"
                                  NO-LOCK NO-ERROR.
              IF NOT AVAILABLE POLSPCL 
                 THEN LI_RecNo = 1.
                 ELSE LI_RecNo = INTEGER(POLSPCL.RecNo) + 1.

              FIND R-polcom WHERE R-polcom.pol_serno = pi_oldserno NO-LOCK NO-ERROR. /*R.S*/
              IF NOT AVAIL R-polcom THEN RETURN "ERROR-R-POLCOM".
                  
                  CREATE POLSPCL.
                  ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                         POLSPCL.RecType     = '4'
                         POLSPCL.RecNo       = LI_RecNo
                         POLSPCL.UserDefined = YES
                         POLSPCL.Details     = "Extract-Date=" + STRING(R-POLCOM.Next_Premium,"99/99/9999") + "|" + CHR(13) +   /*R.S*/
                                               "University tuition fee should be paid for child(ren)" + CHR(13) + LC_Notes. 
                 
           END.
           /* rk-end  */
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
                  B-SMAALP.SoPortFolio  = LD_SOPFOLIO /*+ LD_SOPBST1 error a.j.*/
                  B-SMAALP.Sop_Inv      = ld_sopbst
                  B-SMAALP.ManagFees    = ROUND((LD_SOPFOLIO + ld_sopbst1)* LD_WORK / 100,2)
                  B-SMAALP.PREM_NO      = 0
                  B-SMAALP.Frq_Sop      = 0.

           
           IF pc_type = "T" AND 
              B-SMAALP.War_max <> T-STRALP.WarMaxAmt AND 
              T-STRALP.WarMaxAmt <> 0 AND B-SMAALP.War_max <> 0 THEN DO:
              
              MESSAGE "Difference in WAR Maximum Amount between Contract (" + STRING(B-SMAALP.War_max) + ")" SKIP
                      " and Strategy (" + STRING(T-STRALP.WarMaxAmt) + ")" SKIP(1)
                      "Do you want to apply The Startegy Limit? "
                      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                                    TITLE "ATTENTION!" UPDATE ll_choice AS LOGICAL.
              IF ll_choice THEN ASSIGN B-SMAALP.War_max = T-STRALP.WarMaxAmt.
           END.
           IF LL_DEBUG THEN MESSAGE "B4 FIX AMND DATA".
           RUN FIX_AMND_DATA.
           /*IF RETURN-VALUE <> "" THEN UNDO REPL-POL, RETURN "ERROR".*/
           IF RETURN-VALUE <> "" THEN RETURN "2-FIX_AMND_DATA: " + RETURN-VALUE.
 END.
IF LL_DEBUG THEN MESSAGE "B4 RETURN ".
RETURN "".

PROCEDURE SAME_IMAGE:
    DEF INPUT PARAMETER LD_prvanv AS DATE NO-UNDO.
    DEF INPUT PARAMETER LD_nxtanv AS DATE NO-UNDO.
    DEF VAR LRATIO AS DEC NO-UNDO.

    ASSIGN LC_WORK                 = STRING(POLCOM.Policy_Seq,"9999")
           LI_Year                 = INTEGER(SUBSTR(LC_WORK,1,2))
           LI_SEQ                  = INTEGER(SUBSTR(LC_WORK,3,4)) + 1
           B-POLCOM.POLICY_SEQ     = (LI_Year * 100) + LI_SEQ
           B-POLCOM.USER_NO        = GI_USERNO
           B-POLCOM.Charges        = 0
           B-POLCOM.Fixed_Stamps   = 0
           B-SMAALP.PLAMD          = TRUE
           B-SMAALP.Lstupd         = TODAY.

    FIND alptrm WHERE alptrm.pol_serno = B-polcom.pol_serno 
         EXCLUSIVE NO-WAIT NO-ERROR.
    IF AVAILABLE alptrm THEN DO:
       ASSIGN Lratio = (b-polcom.endinception - ld_prvanv) / (ld_nxtanv - ld_prvanv)
              /*ALPTRM.Beg_Rsrv_dth =  ALPTRM.Beg_Rsrv_dth + ROUND((ALPTRM.End_Rsrv_dth - ALPTRM.Beg_Rsrv_dth) * lratio,0)
              ALPTRM.Beg_Rsrv_Ptd =  ALPTRM.Beg_Rsrv_Ptd + ROUND((ALPTRM.End_Rsrv_ptd - ALPTRM.Beg_Rsrv_ptd) * lratio,0)
              ALPTRM.Beg_Rsrv_Acc =  ALPTRM.Beg_Rsrv_Acc + ROUND((ALPTRM.End_Rsrv_acc - ALPTRM.Beg_Rsrv_acc) * lratio,0) 
              ALPTRM.Beg_Rsrv_War =  ALPTRM.Beg_Rsrv_War + ROUND((ALPTRM.End_Rsrv_war - ALPTRM.Beg_Rsrv_war) * lratio,0)*/
              ALPTRM.Min_Rate_Dth =  ALPTRM.EMin_Rate_Dth
              ALPTRM.Min_Rate_Ptd =  ALPTRM.EMin_Rate_Ptd.
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE FIX_AMND_DATA:
   DEF VAR LC_RFNDCOM AS CHAR NO-UNDO.
   DEF VAR LC_csr_str AS CHAR NO-UNDO.
   DEF VAR LC_ERR     AS CHAR NO-UNDO.

   ASSIGN LL_UPDAT              = TRUE
          LC_OPTION             = (IF PC_TYPE <> "R" THEN "" ELSE "ONE")
          LC_METHOD             = "2".   

   FIND POLCOM WHERE POLCOM.POL_SERNO = PI_NewSerno NO-LOCK  NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM-ERROR".
   FIND SMAALP WHERE SMAALP.POL_SERNO = Pi_NewSerno EXCLUSIVE NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SMAALP THEN DO:
      RETURN "NO-SMAALP-ERROR".
   END.
   ASSIGN LC_WORK = "ORG_POL="     + STRING(pi_oldserno)         + "|" +
                    "ORG_PRM="     + STRING(POLCOM.Anl_Premium)  + "|" +
                    "ORG_ACQY="    + STRING(SMAALP.AcqEntry)     + "|" +
                    "ORG_ACQ="     + SMAALP.AcqRates             + "|" +
                    "ORG_COMY="    + STRING(SMAALP.ComEntry)     + "|" +
                    "ORG_COM="     + SMAALP.ComRates             + "|" +
                    "ORG_INCOME="  + STRING(SMAALP.INCOME)       + "|" +
                    "ORG_CVRA_AMT=" + STRING(SMAALP.CVRA_AMT)    + "|" +
                    "ORG_CVRA_PCT=" + STRING(SMAALP.CVRA_PCT)    + "|" +
                    "ORG_CVRB_AMT=" + STRING(SMAALP.CVRB_AMT)    + "|" +
                    "ORG_CVRB_PCT=" + STRING(SMAALP.CVRB_PCT)    + "|" +
                    "ORG_CVRC_AMT=" + STRING(SMAALP.CVRC_AMT)    + "|" +
                    "ORG_CVRC_PCT=" + STRING(SMAALP.CVRC_PCT)    + "|" +
                    "ORG_ACC_AMT="  + STRING(SMAALP.ACC_AMT).

   FIND ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo
                 AND ALPINS.PIN       = POLCOM.InsPin   NO-LOCK NO-ERROR.
   if available ALPINS THEN DO:
      LC_WORK = LC_WORK + "|" + "ORG_TAG=" + STRING(ALPINS.Trmage).
   end.

   IF PC_TYPE = "T" THEN do:
      RUN GET_RFND_COM(OUTPUT LC_RFNDCOM).
      ASSIGN LC_WORK = LC_WORK + "|" + "RFND_COM=" + LC_RFNDCOM.
   END.
   ASSIGN SMAALP.AMND_DATA = LC_WORK.
   IF LL_DEBUG THEN MESSAGE "B4 PRECOMPUTE".
   run value(getprogram("INSUR\PROD\ALP\PRECOMPUT.P",gl_develop))(b-POLCOM.pol_serno, LL_UPDAT, LC_OPTION, LC_METHOD).
   ASSIGN LC_ERR = RETURN-VALUE.
   IF LC_ERR = "" AND T-STRALP.TermLifePlan THEN DO:
      FIND FIRST T-TCHTBL WHERE T-TCHTBL.Station_No  = GC_STATION 
                            AND T-TCHTBL.Tch_Option  = LC_OPTION
                            AND T-TCHTBL.Year_Seq    = 1
                            NO-LOCK NO-ERROR.
      IF NOT AVAIL T-TCHTBL THEN LC_ERR = "Error difference between original premium and computed premium".
      IF AVAIL T-TCHTBL AND T-TCHTBL.PREMIUM <> B-POLCOM.ANL_PREMIUM THEN DO:
         ASSIGN LC_ERR = "Error difference between original premium and computed premium - " + trim(STRING(B-POLCOM.ANL_PREMIUM)) + " - " + trim(STRING(T-TCHTBL.PREMIUM)).
      END.
   END.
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
   ELSE DO:
IF LL_DEBUG THEN MESSAGE "B4 CmpAlpStamps".
       ASSIGN B-POLCOM.ENDPREM  = TRIM(STRING(B-POLCOM.NETFIRST, "->>>>>>>>>>>9.99<")) + "," + STRING(B-POLCOM.EndInception)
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
       LC_ACQ_T = "".
       LC_ALOC_T = "".
       LC_csr_str = "".
       DO LI_WORK = 1 TO NUM-ENTRIES(SMAALP.AcqRates):
          FIND FIRST T-TCHTBL WHERE T-TCHTBL.Station_No  = GC_STATION 
                                AND T-TCHTBL.Tch_Option  = LC_OPTION
                                AND T-TCHTBL.Year_Seq    = LI_WORK
                                NO-LOCK NO-ERROR.
          IF NOT AVAILABLE t-tchtbl THEN 
             ASSIGN LC_ACQ_T  = LC_ACQ_T  + "," + STRING(0)
                    LC_ALOC_T = LC_ALOC_T + "," + STRING(0).
          ELSE DO:
               /*ASSIGN LD_WORK  = ROUND(t-tchtbl.Acquisition * 100 / t-tchtbl.Premium , 2) * 100
                      LC_ACQ_T = LC_ACQ_T + "," + STRING(LD_WORK).*/
               ASSIGN LD_WORK   = ROUND(t-tchtbl.Acquisition * 100 , 2)
                      LC_ACQ_T  = LC_ACQ_T + "," + STRING(LD_WORK)
                      LD_WORK   = ROUND(t-tchtbl.Allocation * 100 , 2)
                      LC_ALOC_T = LC_ALOC_T + "," + STRING(LD_WORK).

               IF LI_WORK = 1 THEN DO:
                  ASSIGN LC_CSR_STR = "ORG_SAR1=" + STRING(T-TCHTBL.SumAtRiskDth[1]) + "|" +
                                      "ORG_SAR2=" + STRING(T-TCHTBL.SumAtRiskDth[2]) + "|".
               END.
          END.
       END.
       ASSIGN LC_ACQ_T  = SUBSTR(LC_ACQ_T,2)
              SMAALP.AMND_DATA = SMAALP.AMND_DATA + "|" + LC_CSR_STR + "ORG_ACQT=" + LC_ACQ_T.
       ASSIGN LC_ALOC_T = SUBSTR(LC_ALOC_T,2)
              SMAALP.AMND_DATA = SMAALP.AMND_DATA + "|" + LC_CSR_STR + "ORG_ALOCT=" + LC_ALOC_T.
   END.

   RETURN lc_err.
END PROCEDURE.

PROCEDURE GET_RFND_COM:
DEF OUTPUT PARAMETER PC_RFNDCOM AS CHAR NO-UNDO.

DEF VAR LI AS INT NO-UNDO.
DEF VAR LD AS DEC NO-UNDO.
DEF VAR LC_W AS CHAR NO-UNDO.
DEF VAR LC_C AS CHAR NO-UNDO.

PC_RFNDCOM = "".

FOR EACH SUBFYL WHERE SUBFYL.PRODUCT = B-POLCOM.PRODUCT 
                  AND SUBFYL.POLICY_NO = B-POLCOM.POLICY_NO
                  AND SUBFYL.INCEPTION >= B-POLCOM.ENDINCEPTION NO-LOCK:

    FIND ALPSUBS WHERE ALPSUBS.REFERCODE = "POL#"
                   AND ALPSUBS.SERIALNO = SUBFYL.SUB_SERNO NO-LOCK NO-ERROR.
    IF AVAILABLE ALPSUBS AND ALPSUBS.Issu_Type = "A" 
       THEN LC_C = ALPSUBS.POL_ACC_NO.
       ELSE DO:
            ASSIGN LI   = INTEGER(SUBSTR(STRING(B-POLCOM.Policy_Seq,"9999"),1,2)) + 1
                   LD   = ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100,2)
                   LC_C = STRING(LI) + ":" + STRING(LD) + "|".
       END.

    DO LI = 1 TO NUM-ENTRIES(LC_C,"|"):
       LC_W = ENTRY(LI,LC_C,"|").
       IF NUM-ENTRIES(LC_W,":") > 1 THEN DO:
          PC_RFNDCOM = PC_RFNDCOM + ENTRY(1,LC_W,":") + ":" +
                       STRING((DECIMAL(ENTRY(2,LC_W,":")) * -1)) + "^".
       END.
    END.
END.
END PROCEDURE.

PROCEDURE DELETE_TRMPLIN:
    /*this procedure is dedicated to delete corresponding records in tables that relate to tremplin by rima*/
    /*edit ALPINS*/
    FIND ALPINS WHERE ALPINS.POL_SERNO = B-polcom.Pol_serno
                      AND ALPINS.PIN   = B-SMAALP.TRMP_PIN    EXCLUSIVE-LOCK NO-ERROR.
    IF AVAIL ALPINS THEN DELETE ALPINS.

   
    /*IF AVAIL INSURED THEN DELETE insured.*/
    FIND INSURED WHERE INSURED.Product   = B-polcom.Product  
                   AND INSURED.Policy_No = B-polcom.Policy_No
                   AND INSURED.PIN       = B-SMAALP.TRMP_PIN  EXCLUSIVE-LOCK NO-ERROR.
    IF AVAIL INSURED THEN DELETE INSURED.


END PROCEDURE.
