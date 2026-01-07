/*  
      Compute formula C1 as classic kynetic plans 
      
      Parameter Pc_opt = "0" Compute one run only on technical
                       = "9" Same as "0" with out annuities 
                       = other three passes with annuities but for education 
*/

&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

DEF input  PARAMETER Pc_opt AS char NO-UNDO.
DEF OUTPUT PARAMETER Pc_ret AS char NO-UNDO.

{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\PROD\ALP\ALPCMPTMP.I}
{INSUR\PROD\ALP\ALPTCH.I}
{INSUR\PROD\ALP\KYNCVRS.I}
{INCL\SYSVAR.I}

DEFINE BUFFER B-TCHTBL  FOR T-TCHTBL.
DEFINE BUFFER B-TCHDPND FOR T-TCHDPND.

DEF VAR LH_MSG          AS WIDGET-HANDLE         NO-UNDO.
DEF VAR LC_MSG          AS CHAR NO-UNDO.
DEF VAR MAIN-WIN        AS WIDGET-HANDLE NO-UNDO.

MAIN-WIN = CURRENT-WINDOW:HANDLE.


DEF VAR Lyr         AS INT              NO-UNDO.
DEF VAR Lpyr        AS INT              NO-UNDO.
DEF VAR Lrndup      AS dec  init 0.40   NO-UNDO.
DEF VAR Lfrqrat0    AS dec  init 1.00   NO-UNDO.
DEF VAR Lfrqrat1    AS dec  init 1.00   NO-UNDO.
DEF VAR Lfrqrat2    AS dec  init 1.00   NO-UNDO.
DEF VAR Lvardisc    AS dec              NO-UNDO.
DEF VAR Lcvrdisc    AS dec              NO-UNDO.
DEF VAR Lcvrtot     AS dec              NO-UNDO.
DEF VAR Lcvracc     AS dec  init 0.00   NO-UNDO.
DEF VAR Lcvrwar     AS dec  init 0.00   NO-UNDO.
DEF VAR Li_frq      AS INT              NO-UNDO.
DEF VAR Lbstramt    AS DEC              NO-UNDO.
DEF VAR Lbstrnbr    AS DEC              NO-UNDO.
DEF VAR Lp          AS INT              NO-UNDO.
DEF VAR Lj          AS INT              NO-UNDO.
DEF VAR Ld_work     AS dec              NO-UNDO.
DEF VAR Ld_savtc    AS dec              NO-UNDO.
DEF VAR Ld_tcrat    AS dec              NO-UNDO.
DEF VAR Ld_alloc    AS dec              NO-UNDO.
DEF VAR Li          AS INT              NO-UNDO.
def var lrun        as int              NO-UNDO.
def var ltm         as char             NO-UNDO.
def var lreturn     as char             NO-UNDO.
DEF VAR Ld_frqrat   AS dec EXTENT 4     NO-UNDO.
DEF VAR Lcvrc       AS LOG              NO-UNDO.
DEF VAR Lcmpall     AS LOG              NO-UNDO.
DEF VAR Lmang_fees  AS dec              NO-UNDO.

for each t-tchtbl:
    delete t-tchtbl.
end.
for each t-tchdpnd:
    delete t-tchdpnd.
end.

FIND FIRST T-CMPDATA NO-LOCK NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

/*
ASSIGN Li_frq       = INDEX("YH Q       M",T-CMPDATA.Pay_Frq)
       Ld_work      = exp((1 + (T-STRALP.TchRate / 100)),(1 / Li_frq))
       Lfrqrat0     = (Ld_work * (T-STRALP.TchRate / 100) / (Ld_work - 1)) / Li_frq
       Ld_work      = exp((1 + (T-STRALP.Proj1Rate / 100)),(1 / Li_frq))
       Lfrqrat1     = (Ld_work * (T-STRALP.Proj1Rate / 100) / (Ld_work - 1)) / Li_frq
       Ld_work      = exp((1 + (T-STRALP.Proj2Rate / 100)),(1 / Li_frq))
       Lfrqrat2     = (Ld_work * (T-STRALP.Proj2Rate / 100) / (Ld_work - 1)) / Li_frq.


IF Li_frq = 1 THEN ASSIGN   Lfrqrat0 = (1 + (T-STRALP.TchRate   / 100))
                            Lfrqrat1 = (1 + (T-STRALP.Proj1Rate / 100))
                            Lfrqrat2 = (1 + (T-STRALP.Proj2Rate / 100)).
*/

ASSIGN Li_frq       = INDEX("YH Q       M",T-CMPDATA.Pay_Frq)
       Li           = INDEX("MQHY",T-CMPDATA.Pay_Frq)
       Ld_frqrat[1] = (IF t-stralp.FrqChargesMonthly <> "" AND NOT T-CMPDATA.CMP_FRQINT THEN 1 ELSE 0.5417)
       Ld_frqrat[2] = (IF t-stralp.FrqChargesQuarterly <> ""  AND NOT T-CMPDATA.CMP_FRQINT THEN 1 ELSE 0.625)
       Ld_frqrat[3] = (IF t-stralp.FrqChargesHalfYearly <> "" AND NOT T-CMPDATA.CMP_FRQINT THEN 1 ELSE 0.75)
       Ld_frqrat[4] = 1.

ASSIGN Lfrqrat0     = (1 + ((T-STRALP.TchRate   / 100) * Ld_frqrat[li]))
       Lfrqrat1     = (1 + ((T-STRALP.Proj1Rate / 100) * Ld_frqrat[li]))
       Lfrqrat2     = (1 + ((T-STRALP.Proj2Rate / 100) * Ld_frqrat[li])).

if T-STRALP.TchRate   = 0 then Lfrqrat0 = 1.
if T-STRALP.Proj1Rate = 0 then Lfrqrat1 = 1.
if T-STRALP.Proj2Rate = 0 then Lfrqrat2 = 1.

assign Ld_savtc = Lfrqrat0
       Lcmpall  = (Pc_opt <> "9" AND T-CMPDATA.CMP_OPT <> "ONE")
       Pc_opt   = (IF Pc_opt = "9" THEN "0" ELSE Pc_opt).

IF T-STRALP.ComputationCode = {&WAIVER_PRM} OR T-CMPDATA.CMP_OPT = "ONE" 
   THEN Pc_opt = "0".

/* Pc_opt = " ".*/ 
FirstIteration:
DO  Lrun = 2 to 0 by -1:

  IF Pc_opt = "0" THEN Lrun = 0.
  
  If Lrun = 2 then assign Lfrqrat0 = Lfrqrat2
                          Ld_tcrat = T-STRALP.Proj2Rate.
  If Lrun = 1 then assign Lfrqrat0 = Lfrqrat1
                          Ld_tcrat = T-STRALP.Proj1Rate.
  If Lrun = 0 then assign Lfrqrat0 = Ld_savtc
                          Ld_tcrat = T-STRALP.TchRate.
  
  UntilCtrPrd:
  DO  Lyr = 1 to CntrPrd:

    assign Lpyr = Lyr - 1
           Lmang_fees = (IF lyr = 1 THEN t-cmpdata.ManagFees ELSE 0).

    FIND FIRST B-TCHTBL WHERE b-tchtbl.Station_No = GC_STATION
                          AND b-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                          AND b-tchtbl.Year_Seq   = Lpyr no-lock no-error.

    FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                          AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                          AND t-tchtbl.Year_Seq   = Lyr no-lock no-error.

    if not available t-tchtbl then Create  t-tchtbl.

    ASSIGN  t-tchtbl.Station_No = GC_STATION
            t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT  
            t-tchtbl.Year_Seq   = Lyr
            t-tchtbl.Frq_Seq    = 0
            t-tchtbl.Age[1]     = T-CMPDATA.InsAge[1] + Lyr - 1
            t-tchtbl.Age[2]     = T-CMPDATA.InsAge[2] + Lyr - 1.
            

    LC_MSG = "Computing <<" + string(Lyr) + ">> : Year " + string(t-tchtbl.Year_Seq) + "  Age " + string(t-tchtbl.Age[1]).
    /*RUN lib\Message.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_MSG).*/
    
        IF T-CMPDATA.InsAge[1] = 0 OR t-tchtbl.Age[1] >= T-CMPDATA.TrmAge[1] or
             t-tchtbl.Age[1] >= T-STRALP.MaxTermAge      then t-tchtbl.Age[1] = 0.
             
        IF T-CMPDATA.InsAge[2] = 0 OR t-tchtbl.Age[2] >= T-CMPDATA.TrmAge[2] or
             t-tchtbl.Age[2] >= T-STRALP.MaxTermAge      then t-tchtbl.Age[2] = 0.
             
    /*  Cover A , Premium and Cover B */
    /*  Cover Accident and WAR */

    If NOT AVAILABLE B-TCHTBL then do:
       ASSIGN  t-tchtbl.CvrA_Amt     = T-CMPDATA.CvrA_Amt
               t-tchtbl.Income       = T-CMPDATA.Income
               t-tchtbl.FrqPrm       = T-CMPDATA.Frq_Premium
               t-tchtbl.Premium      = T-CMPDATA.Anl_Premium /*t-tchtbl.FrqPrm * Li_frq */
               t-tchtbl.CumulPrm     = T-tchtbl.Premium
               t-tchtbl.CvrB_Amt     = T-CMPDATA.CvrB_Amt
               t-tchtbl.CvrB_Mth     = T-CMPDATA.CvrB_Mth
               t-tchtbl.CvrC_Amt     = T-CMPDATA.CvrC_Amt
               t-tchtbl.CvrE_Amt     = T-CMPDATA.CvrE_Amt
               t-TCHTBL.MinCashValue = T-CMPDATA.SoPortFolio
               T-TCHTBL.InvMinCashValue = T-CMPDATA.Sop_Inv
               t-TCHTBL.P1_CashValue = (If Lrun = 1 OR Pc_opt = "0" then T-CMPDATA.SoPortFolio else t-TCHTBL.P1_CashValue)
               T-TCHTBL.InvP1_CashValue = (If Lrun = 1 OR Pc_opt = "0" then T-CMPDATA.Sop_Inv else T-TCHTBL.InvP1_CashValue)
               t-TCHTBL.P2_CashValue = (If Lrun = 2 OR Pc_opt = "0" then T-CMPDATA.SoPortFolio else t-TCHTBL.P2_CashValue)
               T-TCHTBL.InvP2_CashValue = (If Lrun = 2 OR Pc_opt = "0" then T-CMPDATA.Sop_Inv else T-TCHTBL.InvP2_CashValue)
               Lcvracc               = T-CMPDATA.Acc_Amt
               Lcvrwar               = T-CMPDATA.War_Amt
               Lbstramt              = T-CMPDATA.Bst_amt
               Lbstrnbr              = T-CMPDATA.Bst_nbr
               t-tchtbl.CvrC_Disc    = 0
               t-tchtbl.CvrC_Tot     = 0.
       
     /*if t-tchtbl.Income > 0  THEN  
          ASSIGN  t-tchtbl.Income = round( (t-tchtbl.Premium * 100 / T-CMPDATA.PrmPct) , 0).*/
               
    end.
    else do:
       ASSIGN  t-tchtbl.Income       = round(b-tchtbl.Income  * (1 + (T-CMPDATA.VarRate  / 100)),0).

       if t-tchtbl.Income > 0  and T-CMPDATA.PrmPct > 0 
          then assign t-tchtbl.Premium = ROUND( (T-CMPDATA.PrmPct * t-tchtbl.Income / 100) + Lrndup,0)
                      t-tchtbl.FrqPrm  = ROUND( (t-tchtbl.Premium / Li_frq)  + Lrndup,0).
          else assign t-tchtbl.FrqPrm  = round(b-tchtbl.FrqPrm  * (1 + (T-CMPDATA.VarRate  / 100)) + Lrndup,0)
                      t-tchtbl.Premium = t-tchtbl.FrqPrm * Li_frq.


          /*ELSE assign t-tchtbl.Premium = ROUND( (b-tchtbl.Premium * (1 + (T-CMPDATA.VarRate  / 100)))  + Lrndup ,0).*/

       /*ASSIGN t-tchtbl.FrqPrm  = ROUND( (t-tchtbl.Premium / Li_frq)  + Lrndup,0).*/
          /*
          else assign t-tchtbl.FrqPrm  = round(b-tchtbl.FrqPrm  * (1 + (T-CMPDATA.VarRate  / 100)) + Lrndup,0)
                      t-tchtbl.Premium = t-tchtbl.FrqPrm * Li_frq.
          */

       /*ASSIGN t-tchtbl.Premium = t-tchtbl.FrqPrm * Li_frq.*/

       /*if t-tchtbl.Income > 0  THEN  
          ASSIGN  t-tchtbl.Income = round( (t-tchtbl.Premium * 100 / T-CMPDATA.PrmPct) , 0).*/

       IF t-stralp.prefix = {&SAFIR_PLAN} 
          THEN ASSIGN  t-tchtbl.CvrA_Amt  = b-tchtbl.CvrA_Amt + t-tchtbl.Premium.
          ELSE ASSIGN  t-tchtbl.CvrA_Amt     = round(b-tchtbl.CvrA_Amt * (1 + (T-CMPDATA.CvrA_Var / 100)),0).


        ASSIGN t-tchtbl.CvrB_Amt     = b-tchtbl.CvrB_Amt * (1 + (T-CMPDATA.CvrB_Var / 100))
               t-tchtbl.CvrC_Amt     = b-tchtbl.CvrC_Amt * (1 + (T-CMPDATA.CvrC_Var / 100))
               t-tchtbl.CumulPrm     = b-tchtbl.CumulPrm + t-tchtbl.Premium
               t-tchtbl.CvrB_Mth     = b-tchtbl.CvrB_Mth
               t-tchtbl.CvrE_Amt     = round(b-tchtbl.CvrE_Amt * (1 + (T-CMPDATA.CvrE_Var / 100)),0)
               t-TCHTBL.MinCashValue = b-TCHTBL.MinCashValue
               T-TCHTBL.InvMinCashValue = B-TCHTBL.InvMinCashValue
               t-TCHTBL.P1_CashValue = (If Lrun = 1 OR Pc_opt = "0" then b-TCHTBL.P1_CashValue else t-TCHTBL.P1_CashValue)
               T-TCHTBL.InvP1_CashValue = (If Lrun = 1 OR Pc_opt = "0" then B-TCHTBL.InvP1_CashValue else T-TCHTBL.InvP1_CashValue)
               t-TCHTBL.P2_CashValue = (If Lrun = 2 OR Pc_opt = "0" then b-TCHTBL.P2_CashValue else t-TCHTBL.P2_CashValue)
               T-TCHTBL.InvP2_CashValue = (If Lrun = 2 OR Pc_opt = "0" then B-TCHTBL.InvP2_CashValue else T-TCHTBL.InvP2_CashValue)
               /*Lcvracc               =  round(Lcvracc * (1 + (T-CMPDATA.Acc_Var / 100)),0) */ /*request#6930*/
               Lcvracc               = (IF NOT t-stralp.EducationPlan THEN round(Lcvracc * (1 + (T-CMPDATA.Acc_Var / 100)),0)
                                        ELSE MIN(round(Lcvracc * (1 + (T-CMPDATA.Acc_Var / 100)),0),T-STRALP.AccdMaxAmt)) /*request#6930*/
               Lcvrwar               = round(Lcvrwar * (1 + (T-CMPDATA.War_Var / 100)),0)
               t-tchtbl.CvrC_Disc    = 0
               t-tchtbl.CvrC_Tot     = 0.
        
        /*IF t-stralp.EducationPlan AND Lcvracc <> 0 AND Lcvracc > T-STRALP.AccdMaxAmt THEN DO:
            ASSIGN lreturn = "Accident Sum Insured Exceeded the Maximum Allowed:".
            LEAVE UntilCtrPrd.
        END.*/

    end.
    
    /*IF t-stralp.EducationPlan AND lreturn <> "" THEN LEAVE FirstIteration.*/
    
    IF t-tchtbl.Age[1] >= T-STRALP.CoverBMaxTermAge OR 
       t-tchtbl.Age[2] >= T-STRALP.CoverBMaxTermAge THEN 
       ASSIGN t-tchtbl.CvrB_Amt = 0.

    IF t-tchtbl.Age[1] >= T-STRALP.CoverCMaxTermAge OR 
       t-tchtbl.Age[2] >= T-STRALP.CoverCMaxTermAge THEN 
       ASSIGN t-tchtbl.CvrC_Amt = 0.
    
    IF Lbstrnbr > 0 AND Lyr >= T-CMPDATA.Bst_Startyr THEN DO:
       IF Lyr > T-CMPDATA.Bst_Startyr THEN 
          ASSIGN Lbstramt = round(Lbstramt * (1 + (T-CMPDATA.Bst_var / 100)),0).
       ASSIGN Li = Lyr - T-CMPDATA.Bst_Startyr
              Li = Li MODULO T-CMPDATA.Bst_Eachyr.
       IF Lyr = T-CMPDATA.Bst_Startyr OR Li = 0 THEN DO:
          ASSIGN Lbstrnbr            = Lbstrnbr - 1
                 t-TCHTBL.InvFees    = round(Lbstramt * (t-stralp.AcqIrregularRates / 100),0)
                 t-TCHTBL.InvAmount  = Lbstramt - t-TCHTBL.InvFees.
       END.
    END.

    IF  NOT T-STRALP.CvrBExeedTrm THEN DO:
        ASSIGN Li = (CntrPrd - Lyr + 1).
        if li < t-tchtbl.CvrB_Mth then assign t-tchtbl.CvrB_Mth = Li.
    END.

    assign Lvardisc = ((1 + (T-CMPDATA.CvrB_Var / 100)) / (1 + (T-STRALP.DiscRate / 100))) - 1.
    if Lvardisc = 0 then 
       assign Lvardisc = ((1 + (T-CMPDATA.CvrB_Var / 100) - 0.001) / (1 + (T-STRALP.DiscRate / 100))) - 1.

    assign Ld_work   = exp((1 + Lvardisc),0.5) * (exp((1 + Lvardisc),(t-tchtbl.CvrB_Mth)) - 1)
           Lcvrdisc  = round((t-tchtbl.CvrB_Amt * Ld_work) / Lvardisc,0).

    if T-CMPDATA.CvrB_Var > 0 
       then assign Ld_work = (exp((1 + (T-CMPDATA.CvrB_Var / 100)),(t-tchtbl.CvrB_Mth)) - 1) / (T-CMPDATA.CvrB_Var / 100).
       else assign Ld_work = (t-tchtbl.CvrB_Mth ).
    assign Lcvrtot  = round(t-tchtbl.CvrB_Amt * Ld_work, 0).
           
    ASSIGN  t-tchtbl.CvrB_Disc = Lcvrdisc
            t-tchtbl.CvrB_Tot  = Lcvrtot
            Lcvrdisc           = 0
            Lcvrtot            = 0
            Lj                 = (if T-STRALP.CvrCStartCvrB then 0 else (t-tchtbl.CvrB_Mth)).

    /*  Cover C */

    Assign Lvardisc           = ((1 + (T-CMPDATA.CvrC_Var / 100)) / (1 + (T-STRALP.DiscRate / 100))) - 1.
    IF Lvardisc = 0 then 
       assign Lvardisc = ((1 + (T-CMPDATA.CvrC_Var / 100) - 0.001) / (1 + (T-STRALP.DiscRate / 100))) - 1.
    
    ASSIGN  t-tchtbl.CvrC_Disc = 0
            t-tchtbl.CvrC_Tot  = 0
            Lcvrc = FALSE.
    FOR EACH T-CMPDPND NO-LOCK:
        
        assign Li = T-CMPDPND.DP_Age + Lyr - 1 + Lj.
        IF Li >= T-CMPDPND.DP_Schl_Term_Age THEN NEXT.
        
        FIND FIRST B-TCHDPND WHERE b-TCHDPND.Station_No = t-tchtbl.Station_No
                         AND b-TCHDPND.Tch_Option = t-tchtbl.Tch_Option
                         AND b-TCHDPND.Year_Seq   = (t-tchtbl.Year_Seq - 1)
                         AND b-TCHDPND.DP_Seq     = T-CMPDPND.DP_Seq no-lock no-error.
        
        FIND FIRST T-TCHDPND WHERE T-TCHDPND.Station_No = t-tchtbl.Station_No
                         AND T-TCHDPND.Tch_Option = t-tchtbl.Tch_Option
                         AND T-TCHDPND.Year_Seq   = (t-tchtbl.Year_Seq)
                         AND T-TCHDPND.DP_Seq     = T-CMPDPND.DP_Seq no-lock no-error.
        IF NOT AVAILABLE T-TCHDPND THEN Create  T-TCHDPND.

        ASSIGN  t-tchdpnd.Station_No = t-tchtbl.Station_No
                t-tchdpnd.Tch_Option = t-tchtbl.Tch_Option
                t-tchdpnd.Year_Seq   = t-tchtbl.Year_Seq
                t-tchdpnd.Dp_Seq     = T-CMPDPND.DP_Seq
                t-tchdpnd.Dp_Age     = Li
                Lp                   = T-CMPDPND.DP_Schl_Term_Age - Li.

       
        IF  T-CMPDPND.dp_cvrc_pct = 0 THEN DO:
            IF NOT Lcvrc THEN ASSIGN t-tchtbl.CvrC_Amt = 0
                                                 Lcvrc = TRUE.
            if not available B-TCHDPND 
               THEN assign t-tchdpnd.Dp_Schooling = T-CMPDPND.DP_Schooling * exp((1 + (T-CMPDATA.CvrC_Var / 100)),Lj).
               ELSE assign t-tchdpnd.Dp_Schooling = B-tchdpnd.Dp_Schooling *     (1 + (T-CMPDATA.CvrC_Var / 100)).
        END.
        ELSE assign t-tchdpnd.Dp_Schooling = t-tchtbl.CvrC_Amt * (T-CMPDPND.dp_cvrc_pct / T-CMPDATA.CvrC_PCT).

        IF t-tchtbl.Age[1] >= T-STRALP.CoverCMaxTermAge OR 
           t-tchtbl.Age[2] >= T-STRALP.CoverCMaxTermAge THEN
           ASSIGN t-tchdpnd.Dp_Schooling = 0.
        

        assign Ld_work  = exp((1 + Lvardisc),Lp) - 1.
        IF Lj > 0 THEN ASSIGN Ld_work  = ld_work * exp((1 + Lvardisc),(Lj + 0.5)).
        ASSIGN Lcvrdisc = round((t-tchdpnd.Dp_Schooling * Ld_work) / Lvardisc,0).
        
        if T-CMPDATA.CvrC_Var > 0
           /*then assign Ld_work = (exp((1 + (T-CMPDATA.CvrC_Var / 100)),(Lp + (IF Lj > 0 THEN 0.5 ELSE 0))) - 1) / (T-CMPDATA.CvrC_Var / 100).*/
           then assign Ld_work = (exp((1 + (T-CMPDATA.CvrC_Var / 100)),Lp) - 1) / (T-CMPDATA.CvrC_Var / 100)
                       ld_work = ld_work * exp((1 + (T-CMPDATA.CvrC_Var / 100)),(IF Lj > 0 THEN lj ELSE 0)) .
           else assign Ld_work = Lp.
        
        assign Lcvrtot  = round(t-tchdpnd.Dp_Schooling * Ld_work, 0).
        ASSIGN  t-tchtbl.CvrC_Disc          = t-tchtbl.CvrC_Disc + Lcvrdisc
                t-tchtbl.CvrC_Tot           = t-tchtbl.CvrC_Tot + Lcvrtot
                t-tchdpnd.Dp_TotSchooling   = Lcvrtot
                t-tchdpnd.Dp_SchoolTrm      = Lp
                t-tchtbl.CvrC_Period        = max(t-tchtbl.CvrC_Period,Lp).

/*MESSAGE t-tchtbl.CvrC_Tot SKIP LcvrtoT.*/

        IF  T-CMPDPND.dp_cvrc_pct = 0 THEN ASSIGN t-tchtbl.CvrC_Amt = t-tchtbl.CvrC_Amt + t-tchdpnd.Dp_Schooling.

    END.
    IF t-tchtbl.CvrC_Period = 0 THEN ASSIGN t-tchtbl.CvrC_Amt = 0.

    /*  Administration and Collection Fees  */

    assign Li = MAXIMUM(t-tchtbl.Age[1], t-tchtbl.Age[2]).
    IF LI = 0 THEN ASSIGN Li = (IF t-tchtbl.Age[1] > 0 THEN t-tchtbl.Age[1] ELSE t-tchtbl.Age[2]).
    run insur\computerate.p(Li,t-tchtbl.Premium,T-STRALP.CollectFee,2, output ld_work).
    If Return-value <> "" then assign ld_work = 0.
    ASSIGN T-TCHTBL.FEES = ld_work.
    run insur\computeFees.p(t-tchtbl.Premium,T-STRALP.AddCollecFees,2, output ld_work).
    If Return-value <> "" then assign ld_work = 0.
    ASSIGN T-TCHTBL.FEES = T-TCHTBL.FEES + ld_work
           T-TCHTBL.FEES = round(T-TCHTBL.FEES,0).  /*request # 3313 the request was to make the rounding once, then this request was cancelled by SNA*/
    
    assign Li = Lyr + T-CMPDATA.Pol_year - 1.
    run insur\computerate.p(Li,t-tchtbl.Premium,T-STRALP.AdmnFee,0 , output ld_work).
    If RETURN-VALUE <> "" then assign ld_work = 0.

    ASSIGN T-TCHTBL.FEES = (T-TCHTBL.FEES + ld_work).
    
    /* Death Ptd and other Rates   */

    run comp_rates(1).    
    IF RETURN-VALUE <> "" THEN DO:
       lreturn = RETURN-VALUE.
       RUN CLEAR_screen.
       RETURN lreturn.
    END.
    run comp_rates(2).
    IF RETURN-VALUE <> "" THEN DO:
       lreturn = RETURN-VALUE.
       RUN CLEAR_screen.
       RETURN lreturn.
    END.

    /* Risk Premium */

    Assign Ld_work  =           (MAX(T-TCHTBL.SumAtRiskDTH[1],T-TCHTBL.SumAtRiskDTH[2]) * T-TCHTBL.DTH_Rate / 1000)
           Ld_work  = Ld_work + (MAX(T-TCHTBL.SumAtRiskPTD[1],T-TCHTBL.SumAtRiskPTD[2]) * T-TCHTBL.PTD_Rate / 1000)
           Ld_work  = Ld_work + (MAX(T-TCHTBL.SumAtRiskACC[1],T-TCHTBL.SumAtRiskACC[2]) * T-TCHTBL.ACC_Rate / 1000)
           Ld_work  = Ld_work + (MAX(T-TCHTBL.SumAtRiskWAR[1],T-TCHTBL.SumAtRiskWAR[2]) * T-TCHTBL.WAR_Rate / 1000)
           T-TCHTBL.RiskPrem = round(Ld_Work + Lrndup,0)
           Ld_alloc = t-tchtbl.Premium - T-TCHTBL.RiskPrem - T-TCHTBL.FEES.

    /*MESSAGE "Ld_work: " Ld_work SKIP "Lrndup: " Lrndup SKIP "T-TCHTBL.RiskPrem: " T-TCHTBL.RiskPrem SKIP "t-tchtbl.Premium: " t-tchtbl.Premium.*/

    /* Control results */ 

    IF T-CMPDATA.CMP_OPT <> "ONE" and (Lyr + T-CMPDATA.Pol_year - 1) = 1 THEN DO:
       assign Ld_work = MAX(T-CMPDATA.DthSubr[1],T-CMPDATA.DthSubr[2])
              Ld_work = MAX(Ld_work,T-CMPDATA.PTDSubr[1])
              Ld_work = MAX(Ld_work,T-CMPDATA.PTDSubr[2])
              Li      = Truncate(Ld_work,0).
    
       run insur\computeRatio.p(Li,T-STRALP.BreakevenRatio, output Lj).
       if return-value <> "" OR lj = 0 then assign Lj = 100.
       Assign Ld_work = truncate((T-TCHTBL.RiskPrem / t-tchtbl.Premium) * 100 ,0).
       if ld_work > Lj then DO:
           lreturn = "Risk Premium / Premium Limit is not respected".
           RUN CLEAR_screen.
           RETURN lreturn.
       END.
    END.
    IF T-CMPDATA.CMP_OPT <> "ONE" THEN DO:
       ASSIGN LD_Work = truncate(t-tchtbl.Premium * T-STRALP.MinAllocVsPrm / 100,0).
       if ld_work > Ld_alloc AND (LD_WORK > LD_ALLOC + 1) then DO:
          /*IF GL_DEVELOP THEN MESSAGE LD_WORK SKIP LD_ALLOC SKIP T-CMPDATA.SoPortFolio
              SKIP t-tchtbl.Premium SKIP T-STRALP.MinAllocVsPrm SKIP
                  "t-tchtbl.Premium - T-TCHTBL.RiskPrem - T-TCHTBL.FEES: " SKIP
                   t-tchtbl.Premium SKIP T-TCHTBL.RiskPrem SKIP T-TCHTBL.FEES.*/
          lreturn = "Minimum Allocation over premium not respected in year: " + STRING(Lyr,">>9").
          RUN CLEAR_screen.
          RETURN lreturn.
       END.
    end.
    
    /* Acquisitions and Allocation  */    

    Assign Li = T-CMPDATA.AcqEntry + Lyr - 1.
    /*
    /* to keep compatibility with old sna products, number of decimals sent is 99 instead of 0 */
    */
    run insur\computeAcr.p(Li,t-tchtbl.Premium,Ld_alloc,T-CMPDATA.AcqRates,0, output ld_work).
    If Return-value <> "" then DO:
       lreturn = "Invalid Acquisition Structure in Acquisition year: " + STRING(Li,">>9") + " " + Return-value.
       RUN CLEAR_screen.
       RETURN lreturn.
    END.
    
    assign t-tchtbl.Acquisition = Ld_work
           Ld_work              = Ld_alloc - ld_work 
           Ld_alloc             = Round(Ld_work / ( 1 + (t-stralp.AllocCostRate / 100)),0)
           T-TCHTBL.FEES        = T-TCHTBL.FEES + (Ld_work - Ld_alloc)
           /*t-tchtbl.Acquisition = t-tchtbl.Acquisition + (Ld_work - Ld_alloc)*/
           Ld_Work              = ROUND(Ld_alloc * t-stralp.MgtFeeMaxAlloc / 100, 0)
           Ld_Work              = minimum(Ld_work,Lmang_fees)
           Ld_Work              = truncate(Ld_work,0)
           Ld_alloc             = Ld_alloc - Ld_Work
           T-TCHTBL.FEES        = T-TCHTBL.FEES + ld_work.
    
    IF Ld_alloc < 0 then DO:
        lreturn = "Negative Allocation not allowed, year: " + STRING(LYR,">>9").
        RUN CLEAR_screen.
        RETURN lreturn.
    END.

    assign T-TCHTBL.Allocation = ld_alloc.
    
    /* Cash Values   */    
    assign Ld_alloc                 = t-tchtbl.Allocation   * Lfrqrat0
           Ld_work                  = t-tchtbl.MinCashValue * (1 + (Ld_tcrat / 100))
           t-tchtbl.MinCashValue    = round(Ld_work + Ld_alloc,0).

    assign Ld_alloc                 = t-TCHTBL.InvAmount       * (IF T-CMPDATA.Bst_frqyrly THEN (1 + (Ld_tcrat / 100)) ELSE Lfrqrat0)
           Ld_work                  = T-TCHTBL.InvMinCashValue * (1 + (Ld_tcrat / 100))
           T-TCHTBL.InvMinCashValue = round(Ld_work + Ld_alloc,0).

    If Lrun = 1 or Pc_opt = "0" then do:
        assign Ld_alloc                 = t-tchtbl.Allocation   * Lfrqrat1
               Ld_work                  = t-tchtbl.P1_CashValue * (1 + (T-STRALP.Proj1Rate / 100))
               t-tchtbl.P1_CashValue    = round(Ld_work + Ld_alloc,0).

        assign Ld_alloc                 = t-TCHTBL.InvAmount       * (IF T-CMPDATA.Bst_frqyrly THEN (1 + (T-STRALP.Proj1Rate / 100)) ELSE Lfrqrat1)
               Ld_work                  = T-TCHTBL.InvP1_CashValue * (1 + (T-STRALP.Proj1Rate / 100))
               T-TCHTBL.InvP1_CashValue = round(Ld_work + Ld_alloc,0).
    END.

    If Lrun = 2 or Pc_opt = "0" then do:
        assign Ld_alloc                 = t-tchtbl.Allocation   * Lfrqrat2
               Ld_work                  = t-tchtbl.P2_CashValue * (1 + (T-STRALP.Proj2Rate / 100))
               t-tchtbl.P2_CashValue    = round(Ld_work + Ld_alloc,0).
        
        assign Ld_alloc                 = t-TCHTBL.InvAmount       * (IF T-CMPDATA.Bst_frqyrly THEN (1 + (T-STRALP.Proj2Rate / 100)) ELSE Lfrqrat2)
               Ld_work                  = T-TCHTBL.InvP2_CashValue * (1 + (T-STRALP.Proj2Rate / 100))
               T-TCHTBL.InvP2_CashValue = round(Ld_work + Ld_alloc,0).
    END.
    IF T-CMPDATA.CMP_OPT = "ONE" THEN LEAVE.
  END. /* END Lyr */
  
  if Pc_opt = "0" then leave.
  
END. /* END Lrun */

/*IF t-stralp.EducationPlan AND lreturn <> "" THEN do:
    RUN CLEAR_screen.
    RETURN lreturn.
END.*/

IF Lcmpall THEN DO:
    FOR EACH t-tchtbl:
        RUN insur\prod\alp\GET_frqprm.p(BUFFER t-stralp,t-tchtbl.Premium,T-CMPDATA.Pay_Frq,"POL_SERNO=" + STRING(T-CMPDATA.POL_SERNO) + "|",OUTPUT t-tchtbl.FrqPrm).
        IF T-CMPDATA.CMP_OPT <> "PRINT" THEN
            ASSIGN t-tchtbl.MinCashValue = t-tchtbl.MinCashValue + T-TCHTBL.InvMinCashValue
                   t-tchtbl.P1_CashValue = t-tchtbl.P1_CashValue + t-tchtbl.InvP1_CashValue
                   t-tchtbl.P2_CashValue = t-tchtbl.P2_CashValue + t-tchtbl.InvP2_CashValue.
    END.
END.

IF T-CMPDATA.CvrE_Amt > 0 AND Lcmpall then do:
   run Cmp_Waiver.
   if return-value <> "" then DO:
       lreturn = RETURN-VALUE.
       RUN CLEAR_screen.
       RETURN lreturn.
   END.
end.

IF T-CMPDATA.CvrE_Amt = 0 AND Lcmpall THEN do:
   IF (T-CMPDATA.Retir_opt = "A" and t-cmpdata.Annuity_Year > 0)  OR 
      (T-CMPDATA.CMP_OPT = "PRINT" AND T-STRALP.CmpAnnuityGuarYear) then do:
      run Cmp_Annuity.
      if return-value <> "" then DO:
          Lreturn = "Could Not Compute Annuity Amounts".
          RUN CLEAR_screen.
          RETURN lreturn.
      END.
   END.
end.

IF T-CMPDATA.CvrE_Amt = 0 AND Lcmpall THEN do:
   IF T-CMPDATA.Retir_opt = "H" OR 
     (T-CMPDATA.CMP_OPT = "PRINT" AND T-STRALP.CmpAnnuityWholeLife) then do:
      run Cmp_Whole_Life.
      if return-value <> "" then DO:
          Lreturn = "Could Not Compute Whole Life Annuity Amounts".
          RUN CLEAR_screen.
          RETURN lreturn.
      END.
   END.
end.
RUN CLEAR_screen.

RETURN "".

PROCEDURE CLEAR_screen:
    LC_MSG = "".
    /*RUN lib\Message.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_MSG).*/
END PROCEDURE.

procedure comp_rates:
    define input parameter Lins as int no-undo.
    
    define var ld_dth as dec no-undo.
    define var ld_ptd as dec no-undo.
    define var ld_acc as dec no-undo.
    define var ld_war as dec no-undo.
    define var ld_rat as dec no-undo.
    
    if t-tchtbl.Age[lins] = 0 then RETURN "".
    
    assign ld_acc = T-CMPDATA.AccRate[Lins]
           ld_war = T-CMPDATA.WarRate[Lins]
           ld_dth = 0
           ld_ptd = 0.
                                                    
    run insur\PROD\ALP\getqxrat1.p("1",t-stralp.QxDxRateTbl,t-tchtbl.Age[lins],T-CMPDATA.Gender[Lins],1,OUTPUT Ld_dth).
    if return-value <> "" then return "Error in death Rates".

    assign Ld_PTD = 0.
    if T-CMPDATA.ptd_cvr[lins] <> "" AND T-CMPDATA.ptd_cvr[lins] <> t-stralp.CILLCoverCode then do:
       run insur\PROD\ALP\getqxrat1.p("2",t-stralp.QxDxRateTbl,t-tchtbl.Age[lins],T-CMPDATA.Gender[Lins],1,OUTPUT Ld_PTD).
       if return-value <> "" then return "Error in PTD Rates".
    end.
    if T-CMPDATA.ptd_cvr[lins] <> "" AND T-CMPDATA.ptd_cvr[lins] = t-stralp.CILLCoverCode then do:
       run insur\PROD\ALP\getqxrat1.p("3",t-stralp.QxDxRateTbl,t-tchtbl.Age[lins],T-CMPDATA.Gender[Lins],1,OUTPUT Ld_PTD).
       if return-value <> "" then return "Error in Critical Illness Rates".
    end.
    
    if T-STRALP.MedimLoading THEN DO:
       run insur\PROD\ALP\getqxrat1.p("1",t-stralp.QxDxRateTbl,(t-tchtbl.Age[lins] + 1),T-CMPDATA.Gender[Lins],1,OUTPUT Ld_rat).
       if return-value <> "" or ld_rat = 0 then Ld_rat = Ld_dth.
       assign ld_dth = (ld_dth + ld_rat) / 2.
    END.

    assign ld_dth = ld_dth * (1 + (T-STRALP.DeathLoadingRate / 100))
           ld_ptd = ld_ptd * (1 + (T-STRALP.PTDLoadingRate   / 100))
           ld_dth = ld_dth * (1 + (T-CMPDATA.DthSubr[Lins]   / 100))
           ld_ptd = ld_ptd * (1 + (T-CMPDATA.PtdSubr[Lins]   / 100))
           ld_Acc = ld_acc + T-CMPDATA.AccSubr[Lins]
           ld_war = ld_war + T-CMPDATA.WarSubr[Lins]
           ld_dth = ld_dth + (if (Lyr + T-CMPDATA.Pol_year - 1) <= T-CMPDATA.AddSubryr[Lins] then T-CMPDATA.AddSubr[Lins] else 0).

    if t-tchtbl.Age[lins] >= T-STRALP.DisabilityMaxTermAge then assign ld_ptd = 0.
    if t-tchtbl.Age[lins] >= T-STRALP.AccdMaxTermAge       then assign ld_acc = 0.   
    if t-tchtbl.Age[lins] >= T-STRALP.WarMaxTermAge        then assign ld_war = 0.   




    assign T-TCHTBL.SumAtRiskDth[Lins] = T-TCHTBL.CvrA_Amt + T-TCHTBL.CvrB_Disc + T-TCHTBL.CvrC_Disc + t-tchtbl.CvrE_Amt.
    IF t-cmpdata.SAR_Type <> "S" THEN 
       ASSIGN T-TCHTBL.SumAtRiskDth[Lins] = ROUND(T-TCHTBL.SumAtRiskDth[Lins] - t-TCHTBL.MinCashValue  + Lrndup,0).

    ASSIGN T-TCHTBL.SumAtRiskDth[Lins] = MAX(T-TCHTBL.SumAtRiskDth[Lins],0)
           T-TCHTBL.SumAtRiskPTD[Lins] = ROUND(T-TCHTBL.SumAtRiskDth[Lins] * T-CMPDATA.PTD_Pct_DTH / 100 , 0)
           Lcvrwar = (IF T-STRALP.EducationPlan AND T-CMPDATA.War_Amt > 0 THEN T-TCHTBL.SumAtRiskDth[Lins] ELSE Lcvrwar) /*for war*/
           T-TCHTBL.SumAtRiskACC[Lins] = Lcvracc
           T-TCHTBL.SumAtRiskWAR[Lins] = MINIMUM(Lcvrwar,T-CMPDATA.War_max).

    if ld_dth = 0 THEN T-TCHTBL.SumAtRiskDth[Lins] = 0.
    if ld_ptd = 0 THEN T-TCHTBL.SumAtRiskPTD[Lins] = 0.    
    if ld_acc = 0 THEN T-TCHTBL.SumAtRiskACC[Lins] = 0.
    if ld_war = 0 THEN T-TCHTBL.SumAtRiskWAR[Lins] = 0.
    if T-TCHTBL.SumAtRiskDth[Lins] = 0 THEN ld_dth = 0.
    if T-TCHTBL.SumAtRiskPTD[Lins] = 0 THEN ld_ptd = 0.    
    if T-TCHTBL.SumAtRiskACC[Lins] = 0 THEN ld_acc = 0.
    if T-TCHTBL.SumAtRiskWAR[Lins] = 0 THEN ld_war = 0.

    if ld_dth <> 0 then T-TCHTBL.DTH_Covr[Lins] = "Y". 
    if ld_ptd <> 0 then T-TCHTBL.PTD_Covr[Lins] = "Y". 
    if ld_acc <> 0 then T-TCHTBL.ACC_Covr[Lins] = "Y". 
    if ld_war <> 0 then T-TCHTBL.WAR_Covr[Lins] = "Y". 
    
    if  Lins = 1 then 
        assign T-TCHTBL.DTH_Rate     = ROUND(ld_dth,4)
               T-TCHTBL.PTD_Rate     = ROUND(ld_ptd,4)
               T-TCHTBL.ACC_Rate     = ROUND(ld_acc,4)
               T-TCHTBL.WAR_Rate     = ROUND(ld_war,4)
               T-TCHTBL.Rates_DTH[1] = ROUND(ld_dth,4)
               T-TCHTBL.Rates_PTD[1] = ROUND(ld_ptd,4)
               T-TCHTBL.Rates_ACC[1] = ROUND(ld_acc,4)
               T-TCHTBL.Rates_WAR[1] = ROUND(ld_war,4).
    else do:
       assign T-TCHTBL.DTH_Rate = round(T-TCHTBL.DTH_Rate + ld_dth - ((T-TCHTBL.DTH_Rate * ld_dth / 1000)),4)
              T-TCHTBL.PTD_Rate = round(T-TCHTBL.PTD_Rate + ld_ptd - ((T-TCHTBL.PTD_Rate * ld_ptd / 1000)),4)
              T-TCHTBL.ACC_Rate = round(T-TCHTBL.ACC_Rate + ld_acc - ((T-TCHTBL.ACC_Rate * ld_acc / 1000)),4)
              T-TCHTBL.WAR_Rate = round(T-TCHTBL.WAR_Rate + ld_war - ((T-TCHTBL.WAR_Rate * ld_war / 1000)),4).
       
       ASSIGN T-TCHTBL.Rates_DTH[1] = T-TCHTBL.Rates_DTH[1] - ((T-TCHTBL.Rates_DTH[1] * ld_dth / 1000) / 2)
              T-TCHTBL.Rates_DTH[2] = T-TCHTBL.DTH_Rate - T-TCHTBL.Rates_DTH[1]
              T-TCHTBL.Rates_PTD[1] = T-TCHTBL.Rates_PTD[1] - ((T-TCHTBL.Rates_PTD[1] * ld_ptd / 1000) / 2)
              T-TCHTBL.Rates_PTD[2] = T-TCHTBL.PTD_Rate - T-TCHTBL.Rates_PTD[1]
              T-TCHTBL.Rates_ACC[1] = T-TCHTBL.Rates_ACC[1] - ((T-TCHTBL.Rates_ACC[1] * ld_ACC / 1000) / 2)
              T-TCHTBL.Rates_ACC[2] = T-TCHTBL.ACC_Rate - T-TCHTBL.Rates_ACC[1]
              T-TCHTBL.Rates_WAR[1] = T-TCHTBL.Rates_WAR[1] - ((T-TCHTBL.Rates_WAR[1] * ld_WAR / 1000) / 2)
              T-TCHTBL.Rates_WAR[2] = T-TCHTBL.WAR_Rate - T-TCHTBL.Rates_WAR[1].
    END.
    
return "".

end procedure.

procedure Cmp_Annuity:
    define var Ld_ratio  as dec no-undo.
    define var Ld_amt    as dec no-undo.
    define var Ld_amt1   as dec no-undo.
    define var Ld_amt2   as dec no-undo.
    define var li        as int no-undo.
    define var LANYEAR   as int no-undo.
    define var Ld_cvamt  as dec no-undo.
    define var Ld_p1amt  as dec no-undo.
    define var Ld_p2amt  as dec no-undo.

    ASSIGN LANYEAR = t-cmpdata.Annuity_Year.
    IF t-cmpdata.Annuity_Year = 0 AND T-CMPDATA.CMP_OPT = "PRINT" THEN 
       ASSIGN LANYEAR = t-STRALP.MaxAnnuityPrd.
    IF LANYEAR = 0  THEN RETURN "".

    FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                          AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                          AND t-tchtbl.Year_Seq   = CntrPrd
                          no-lock no-error.
    IF NOT AVAILABLE t-tchtbl THEN RETURN "".
    /* if variation is to be used replace 0 by t-cmpdata.VarRate */
    run INSUR\PROD\ALP\Cmp_Ann_Rate.P(0,T-STRALP.TchRate,LANYEAR,T-STRALP.PayFeeOnAnnuity,output ld_ratio).
    if return-value <> "" then return "Error".
    assign Ld_amt                = round(t-tchtbl.MinCashValue * Ld_ratio,0).

    run INSUR\PROD\ALP\Cmp_Ann_Rate.P(0,T-STRALP.Proj1Rate,LANYEAR,T-STRALP.PayFeeOnAnnuity,output ld_ratio).
    if return-value <> "" then return "Error".
    assign Ld_amt1               = round(t-tchtbl.P1_CashValue * Ld_ratio,0).

    run INSUR\PROD\ALP\Cmp_Ann_Rate.P(0,T-STRALP.Proj2Rate,LANYEAR,T-STRALP.PayFeeOnAnnuity,output ld_ratio).
    if return-value <> "" then return "Error".
    assign Ld_amt2      = round(t-tchtbl.P2_CashValue * Ld_ratio,0).
    
    assign  Ld_cvamt    = t-TCHTBL.MinCashValue  * (1 - (T-STRALP.PayFeeOnAnnuity / 100))
            Ld_p1amt    = t-TCHTBL.P1_CashValue  * (1 - (T-STRALP.PayFeeOnAnnuity / 100))
            Ld_p2amt    = t-TCHTBL.P2_CashValue  * (1 - (T-STRALP.PayFeeOnAnnuity / 100)).
    
    do li = 1 to LANYEAR:
        if  li = LANYEAR then do: 
            if ld_amt  <> t-tchtbl.MinCashValue then ld_amt  = t-tchtbl.MinCashValue.
            if ld_amt1 <> t-tchtbl.P1_CashValue then ld_amt1 = t-tchtbl.P1_CashValue.
            if ld_amt2 <> t-tchtbl.P2_CashValue then ld_amt2 = t-tchtbl.P2_CashValue.
        end.    
        assign  Ld_cvamt                      = Ld_cvamt  - Ld_amt
                Ld_p1amt                      = Ld_p1amt  - Ld_amt1
                Ld_p2amt                      = Ld_p2amt  - Ld_amt2.
        Create  t-tchtbl.
        ASSIGN  t-tchtbl.Station_No           = GC_STATION
                t-tchtbl.Tch_Option           = T-CMPDATA.CMP_OPT  
                t-tchtbl.Year_Seq             = CntrPrd + li
                t-tchtbl.Age[1]               = T-CMPDATA.InsAge[1] + CntrPrd + li - 1
                t-tchtbl.Age[2]               = T-CMPDATA.InsAge[2] + CntrPrd + li - 1
                t-tchtbl.Annuity_MinCashValue = Ld_amt
                t-tchtbl.Annuity_P1CashValue  = Ld_amt1
                t-tchtbl.Annuity_P2CashValue  = Ld_amt2
                t-tchtbl.Annuity_Period       = LANYEAR.
         ASSIGN t-TCHTBL.MinCashValue         = round(ld_cvamt * (1 + (T-STRALP.TchRate / 100)),0)
                t-TCHTBL.P1_CashValue         = round(ld_p1amt * (1 + (T-STRALP.Proj1Rate / 100)),0)
                t-TCHTBL.P2_CashValue         = round(ld_p2amt * (1 + (T-STRALP.Proj2Rate / 100)),0).
         assign Ld_cvamt                      = t-TCHTBL.MinCashValue
                Ld_p1amt                      = t-TCHTBL.P1_CashValue
                Ld_p2amt                      = t-TCHTBL.P2_CashValue.
                
        IF T-CMPDATA.InsAge[1] = 0 then t-tchtbl.Age[1] = 0.
        IF T-CMPDATA.InsAge[2] = 0 then t-tchtbl.Age[2] = 0.
    end.
    
end procedure.

Procedure Cmp_Whole_Life:
        
    DEFINE VAR Ld_ratio AS DEC  NO-UNDO.
    DEFINE VAR Ld_amt   AS DEC  NO-UNDO.
    DEFINE VAR Ld_amt1  AS DEC  NO-UNDO.
    DEFINE VAR Ld_amt2  AS DEC  NO-UNDO.

    FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                          AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                          AND t-tchtbl.Year_Seq   = CntrPrd
                          no-lock no-error.
    IF NOT AVAILABLE t-tchtbl THEN RETURN "".
    /*
    MESSAGE "t-stralp.QxDxRateTbl: " t-stralp.QxDxRateTbl SKIP
            "T-CMPDATA.Trmage[1]: " T-CMPDATA.Trmage[1] SKIP 
            "T-CMPDATA.Gender[1]: " T-CMPDATA.Gender[1] SKIP
            "T-CMPDATA.Trmage[2]: " T-CMPDATA.Trmage[2] SKIP 
            "T-CMPDATA.Gender[2]: " T-CMPDATA.Gender[2] SKIP 
            "T-STRALP.TchRate: " T-STRALP.TchRate       SKIP 
            "T-STRALP.PayFeeOnAnnuity: " T-STRALP.PayFeeOnAnnuity.
            */
    run INSUR\PROD\ALP\Cmp_Life_Rate.P(t-stralp.QxDxRateTbl,T-CMPDATA.Trmage[1],T-CMPDATA.Gender[1],
                                         T-CMPDATA.Trmage[2],T-CMPDATA.Gender[2],0,T-STRALP.TchRate,
                                         0 /*t-cmpdata.Annuity_Year*/,T-STRALP.PayFeeOnAnnuity,120,OUTPUT Ld_ratio).
    if return-value <> "" then return "Error Whole Life Annuity".
    assign Ld_amt  = round(t-tchtbl.MinCashValue * Ld_ratio,0).
    
    /*MESSAGE "Ld_amt in whole life: " Ld_amt. */

    run INSUR\PROD\ALP\Cmp_Life_Rate.P(t-stralp.QxDxRateTbl,T-CMPDATA.Trmage[1],T-CMPDATA.Gender[1],
                                         T-CMPDATA.Trmage[2],T-CMPDATA.Gender[2],0,T-STRALP.Proj1Rate,
                                         0 /*t-cmpdata.Annuity_Year*/,T-STRALP.PayFeeOnAnnuity,120,OUTPUT Ld_ratio).
    if return-value <> "" then return "Error Whole Life Annuity".
    assign Ld_amt1 = round(t-tchtbl.P1_CashValue * Ld_ratio,0).
    
    run INSUR\PROD\ALP\Cmp_Life_Rate.P(t-stralp.QxDxRateTbl,T-CMPDATA.Trmage[1],T-CMPDATA.Gender[1],
                                         T-CMPDATA.Trmage[2],T-CMPDATA.Gender[2],0,T-STRALP.Proj2Rate,
                                         0 /*t-cmpdata.Annuity_Year*/,T-STRALP.PayFeeOnAnnuity,120,OUTPUT Ld_ratio).
    if return-value <> "" then return "Error Whole Life Annuity".
    assign Ld_amt2 = round(t-tchtbl.P2_CashValue * Ld_ratio,0).

    FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                          AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                          AND t-tchtbl.Year_Seq   = CntrPrd + 1
                          no-lock no-error.
    IF NOT AVAILABLE t-tchtbl THEN CREATE T-TCHTBL.
    
    ASSIGN  t-tchtbl.Station_No           = GC_STATION
            t-tchtbl.Tch_Option           = T-CMPDATA.CMP_OPT  
            t-tchtbl.Year_Seq             = CntrPrd + 1
            t-tchtbl.Age[1]               = T-CMPDATA.InsAge[1] + CntrPrd
            t-tchtbl.Age[2]               = T-CMPDATA.InsAge[2] + CntrPrd
            t-TCHTBL.WL_Min_Amt           = Ld_amt
            t-tchtbl.WL_P1_Amt            = Ld_amt1
            t-tchtbl.WL_P2_Amt            = Ld_amt2.
end procedure.

procedure Cmp_Waiver:
    
    define var  Li              as INT  no-undo.
    define var  Lj              as INT  no-undo.
    define var  Ldrun_CV        as dec  no-undo.
    define var  Ldrun_P1        as dec  no-undo.
    define var  Ldrun_P2        as dec  no-undo.
    define var  Ld_amt0         as dec  no-undo.
    define var  Ld_amt          as dec  no-undo.
    define var  Ld_amt1         as dec  no-undo.
    define var  Ld_amt2         as dec  no-undo.
    define var  ld_totcvre      as dec  no-undo.
    define var  li_totyr        as dec  no-undo.
    define var  Ldn_CV          as dec  no-undo.
    define var  Ldn_P1          as dec  no-undo.
    define var  Ldn_P2          as dec  no-undo.
    define var  Ld_ratio        as dec  no-undo.
    define var  Ld_savcv        as dec  no-undo.
    define var  Ld_savp1cv      as dec  no-undo.
    define var  Ld_savp2cv      as dec  no-undo.
    define var  Ld_savcvre      as dec  no-undo.

    FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                          AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                          AND t-tchtbl.Year_Seq   = T-CMPDATA.CntrPrd
                          no-lock no-error.
    IF NOT AVAILABLE t-tchtbl THEN RETURN "Tchbl Record Not found".

    ASSIGN Ldrun_CV     = T-TCHTBL.MinCashValue
           Ldrun_P1     = T-TCHTBL.P1_CashValue
           Ldrun_P2     = T-TCHTBL.P2_CashValue
           Ld_savcvre   = T-TCHTBL.CvrE_Amt.

    DO Li = T-CMPDATA.CntrPrd To 99:
        FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                              AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                              AND t-tchtbl.Year_Seq   = Li
                              no-lock no-error.
        IF NOT AVAILABLE t-tchtbl THEN DO:
           CREATE T-TCHTBL.
           ASSIGN T-TCHTBL.Station_No = GC_STATION
                  T-TCHTBL.Tch_Option = T-CMPDATA.CMP_OPT
                  T-TCHTBL.Year_Seq   = Li.
                  /*T-TCHTBL.Age[1]     = T-CMPDATA.InsAge[1] + Li - 1
                  T-TCHTBL.Age[2]     = T-CMPDATA.InsAge[2] + Li - 1.
           If T-CMPDATA.InsAge[1] = 0 Then T-TCHTBL.Age[1] = 0.
           If T-CMPDATA.InsAge[2] = 0 Then T-TCHTBL.Age[2] = 0.*/
           ASSIGN Ldrun_CV   = ROUND(Ldrun_CV * (1 + (T-STRALP.TchRate / 100)), 0)
                  Ldrun_P1   = ROUND(Ldrun_P1 * (1 + (T-STRALP.Proj1Rate / 100)), 0)
                  Ldrun_P2   = ROUND(Ldrun_P2 * (1 + (T-STRALP.Proj2Rate / 100)), 0)
                  Ld_savcvre = ROUND(Ld_savcvre * (1 + (T-CMPDATA.CvrE_var / 100)), 0)
                  T-TCHTBL.MinCashValue = Ldrun_CV
                  T-TCHTBL.P1_CashValue = Ldrun_P1
                  T-TCHTBL.P2_CashValue = Ldrun_P2
                  T-TCHTBL.CvrE_Amt     = Ld_savcvre.
        END.
    END.

    FOR EACH t-cmpdpnd NO-LOCK:

        ASSIGN Lj      = T-CMPDPND.Dp_unv_st_age - T-CMPDPND.Dp_Age
               Ld_amt0 = ROUND(T-CMPDPND.Dp_university * (EXP((1 + (T-CMPDPND.Dp_unv_var / 100)), Lj)), 0).

        DO Li = 1 To T-CMPDPND.Dp_unv_yr:
            FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                                  AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                                  AND t-tchtbl.Year_Seq   = (Lj + Li)
                                  EXCLUSIVE NO-WAIT no-error.
            IF NOT AVAILABLE t-tchtbl THEN DO:
               CREATE T-TCHTBL.
               ASSIGN T-TCHTBL.Station_No = GC_STATION
                      T-TCHTBL.Tch_Option = T-CMPDATA.CMP_OPT
                      T-TCHTBL.Year_Seq   = Lj + Li
                      T-TCHTBL.Age[1]     = T-CMPDATA.InsAge[1] + Lj + Li - 1
                      T-TCHTBL.Age[2]     = T-CMPDATA.InsAge[2] + Lj + Li - 1.
               If T-CMPDATA.InsAge[1] = 0 Then T-TCHTBL.Age[1] = 0.
               If T-CMPDATA.InsAge[2] = 0 Then T-TCHTBL.Age[2] = 0.
               ASSIGN Ldrun_CV   = ROUND(Ldrun_CV * (1 + (T-STRALP.TchRate / 100)), 0)
                      Ldrun_P1   = ROUND(Ldrun_P1 * (1 + (T-STRALP.Proj1Rate / 100)), 0)
                      Ldrun_P2   = ROUND(Ldrun_P2 * (1 + (T-STRALP.Proj2Rate / 100)), 0)
                      Ld_savcvre = ROUND(Ld_savcvre * (1 + (T-CMPDATA.CvrE_var / 100)), 0)
                      T-TCHTBL.MinCashValue = Ldrun_CV
                      T-TCHTBL.P1_CashValue = Ldrun_P1
                      T-TCHTBL.P2_CashValue = Ldrun_P2
                      T-TCHTBL.CvrE_Amt     = Ld_savcvre.
            END.
            IF T-TCHTBL.Age[1] = 0 THEN DO:
               ASSIGN T-TCHTBL.Age[1] = T-CMPDATA.InsAge[1] + Lj + Li - 1
                      T-TCHTBL.Age[2] = T-CMPDATA.InsAge[2] + Lj + Li - 1.
               If T-CMPDATA.InsAge[1] = 0 Then T-TCHTBL.Age[1] = 0.
               If T-CMPDATA.InsAge[2] = 0 Then T-TCHTBL.Age[2] = 0.
            END.
            ASSIGN T-TCHTBL.Annuity_MinCashValue = T-TCHTBL.Annuity_MinCashValue + Ld_amt0
                   T-TCHTBL.Annuity_P1CashValue  = T-TCHTBL.Annuity_P1CashValue + Ld_amt0
                   T-TCHTBL.Annuity_P2CashValue  = T-TCHTBL.Annuity_P2CashValue + Ld_amt0
                   ld_totcvre                    = ld_totcvre + Ld_amt0.

            If li_totyr < T-TCHTBL.Year_Seq THEN li_totyr = T-TCHTBL.Year_Seq.

            FIND FIRST t-TCHDPND WHERE t-TCHDPND.Station_No = GC_STATION
                                   AND t-TCHDPND.Tch_Option = T-CMPDATA.CMP_OPT
                                   AND t-TCHDPND.Year_Seq   = (Lj + Li)
                                   AND t-TCHDPND.DP_SEQ     = T-CMPDPND.Dp_seq
                                  EXCLUSIVE NO-WAIT no-error.

            IF NOT AVAILABLE t-TCHDPND THEN DO:
               CREATE T-TCHDPND.
               ASSIGN T-TCHDPND.Station_No = GC_STATION
                      T-TCHDPND.Tch_Option = T-CMPDATA.CMP_OPT
                      T-TCHDPND.Year_Seq   = Lj + Li
                      T-TCHDPND.Dp_Seq     = T-CMPDPND.Dp_Seq
                      T-TCHDPND.Dp_Age     = T-CMPDPND.Dp_unv_st_age + Li - 1.
            END.
            ASSIGN T-TCHDPND.Dp_minUniversity = Ld_amt0
                   T-TCHDPND.Dp_P1_University = Ld_amt0
                   T-TCHDPND.Dp_P2_University = Ld_amt0
                   Ld_amt0                    = ROUND(Ld_amt0 * (1 + (T-CMPDPND.Dp_unv_var / 100)), 0).
        END.
    END.

    ASSIGN  Ld_amt = 0
            Ld_amt1 = 0
            Ld_amt2 = 0
            Ldn_CV = 0
            Ldn_P1 = 0
            Ldn_P2 = 0
            Ld_savcv = 0
            Ld_savp1cv = 0
            Ld_savp2cv = 0
            Ld_savcvre = 1.

    FOR EACH T-TCHTBL:
        ASSIGN T-TCHTBL.Cvre_tot = ld_totcvre - Ld_amt
               Ldn_CV = ROUND((Ldn_CV + T-TCHTBL.Annuity_MinCashValue) * (1 + (T-STRALP.TchRate / 100)), 0)
               T-TCHTBL.WL_Min_amt = Ldn_CV.

        If T-TCHTBL.WL_Min_amt > T-TCHTBL.MinCashValue And li_totyr <> T-TCHTBL.Year_Seq  /*AND 
           T-TCHTBL.WL_Min_amt > 0 */ THEN DO:
            /*MESSAGE T-TCHTBL.WL_Min_amt SKIP T-TCHTBL.MinCashValue SKIP li_totyr SKIP  T-TCHTBL.Year_Seq.*/
           RETURN "ERROR - Plan not accepted please reduce covers or split children".
        END.
        ASSIGN Ld_amt = Ld_amt + T-TCHTBL.Annuity_MinCashValue.

        If T-TCHTBL.Annuity_MinCashValue > 0 THEN DO:
           ASSIGN Ld_ratio = ((Ld_savp1cv - Ld_savcv) + Ld_savcvre) / Ld_savcvre
                  T-TCHTBL.Annuity_P1CashValue = ROUND(T-TCHTBL.Annuity_P1CashValue * Ld_ratio, 0)
                  Ldn_P1 = (Ldn_P1 + T-TCHTBL.Annuity_P1CashValue) * (1 + (T-STRALP.Proj1Rate / 100))
                  T-TCHTBL.WL_P1_amt = round(Ldn_P1,0)
                  Ld_ratio = ((Ld_savp2cv - Ld_savcv) + Ld_savcvre) / Ld_savcvre
                  T-TCHTBL.Annuity_P2CashValue = ROUND(T-TCHTBL.Annuity_P2CashValue * Ld_ratio, 0)
                  Ldn_P2 = (Ldn_P2 + T-TCHTBL.Annuity_P2CashValue) * (1 + (T-STRALP.Proj2Rate / 100))
                  T-TCHTBL.WL_P2_amt = round(Ldn_P2,0).
        END.
        ELSE DO:
            ASSIGN Ldn_P1 = Ldn_P1 * (1 + (T-STRALP.Proj1Rate / 100))
                   T-TCHTBL.WL_P1_amt = round(Ldn_P1,0)
                   Ldn_P2 = Ldn_P2 * (1 + (T-STRALP.Proj2Rate / 100))
                   T-TCHTBL.WL_P2_amt = round(Ldn_P2,0).
        END.
        If li_totyr = T-TCHTBL.Year_Seq THEN DO:
           If T-TCHTBL.WL_Min_amt <> T-TCHTBL.MinCashValue THEN DO:
              ASSIGN Ldrun_CV   = ROUND(T-TCHTBL.MinCashValue / (1 + (T-STRALP.TchRate / 100)), 0)
                     Ldn_CV     = ROUND(T-TCHTBL.WL_Min_amt / (1 + (T-STRALP.TchRate / 100)), 0)
                     Ld_amt     = Ldrun_CV - Ldn_CV
                     T-TCHTBL.Annuity_MinCashValue = T-TCHTBL.Annuity_MinCashValue + Ld_amt
                     T-TCHTBL.WL_Min_amt = T-TCHTBL.MinCashValue
                     Ldrun_P1   = ROUND(T-TCHTBL.P1_CashValue / (1 + (T-STRALP.Proj1Rate / 100)), 0)
                     Ldn_P1     = ROUND(T-TCHTBL.WL_P1_amt / (1 + (T-STRALP.Proj1Rate / 100)), 0)
                     Ld_amt1    = Ldrun_P1 - Ldn_P1
                     T-TCHTBL.Annuity_P1CashValue = T-TCHTBL.Annuity_P1CashValue + Ld_amt1
                     T-TCHTBL.WL_P1_amt = T-TCHTBL.P1_CashValue
                     Ldrun_P2   = ROUND(T-TCHTBL.P2_CashValue / (1 + (T-STRALP.Proj2Rate / 100)), 0)
                     Ldn_P2     = ROUND(T-TCHTBL.WL_P2_amt / (1 + (T-STRALP.Proj2Rate / 100)), 0)
                     Ld_amt2    = Ldrun_P2 - Ldn_P2
                     T-TCHTBL.Annuity_P2CashValue = T-TCHTBL.Annuity_P2CashValue + Ld_amt2
                     T-TCHTBL.WL_P2_amt = T-TCHTBL.P2_CashValue.
              
              
              FOR EACH t-TCHDPND WHERE t-TCHDPND.Station_No = GC_STATION
                                   AND t-TCHDPND.Tch_Option = T-CMPDATA.CMP_OPT
                                   AND t-TCHDPND.Year_Seq   = T-TCHTBL.Year_Seq:
                  If T-TCHDPND.Dp_minUniversity > 0 THEN DO:
                     ASSIGN T-TCHDPND.Dp_minUniversity = T-TCHDPND.Dp_minUniversity + Ld_amt
                            T-TCHDPND.Dp_P1_University = T-TCHDPND.Dp_P1_University + Ld_amt
                            T-TCHDPND.Dp_P2_University = T-TCHDPND.Dp_P2_University + Ld_amt
                            Ld_amt = 0.
                  End.
              END.
           END.
        END.
        ASSIGN T-TCHTBL.cvre_period = li_totyr + 1 - T-TCHTBL.Year_Seq.
        If T-TCHTBL.Cvre_tot = 0 THEN T-TCHTBL.cvre_period = 0.
        ASSIGN Ld_savcv     = T-TCHTBL.MinCashValue  - T-TCHTBL.WL_Min_amt 
               Ld_savp1cv   = T-TCHTBL.P1_CashValue  - T-TCHTBL.WL_P1_amt 
               Ld_savp2cv   = T-TCHTBL.P2_CashValue  - T-TCHTBL.WL_P2_amt 
               Ld_savcvre   = ROUND(T-TCHTBL.CvrE_Amt * EXP((1 + (T-STRALP.TchRate / 100)),0.5), 0) - T-TCHTBL.WL_Min_amt.
    END.
    ASSIGN  Ld_amt = 0
            Ld_amt1 = 0
            Ld_amt2 = 0.

    FOR EACH T-TCHTBL:
        If T-TCHTBL.Annuity_MinCashValue > 0 THEN DO:
            FOR EACH t-TCHDPND WHERE t-TCHDPND.Station_No = GC_STATION
                                 AND t-TCHDPND.Tch_Option = T-CMPDATA.CMP_OPT
                                 AND t-TCHDPND.Year_Seq   = T-TCHTBL.Year_Seq:
                ASSIGN T-TCHDPND.Dp_P1_University = ROUND(T-TCHDPND.Dp_MINUniversity * T-TCHTBL.Annuity_P1CashValue / T-TCHTBL.Annuity_MinCashValue, 0)
                       T-TCHDPND.Dp_P2_University = ROUND(T-TCHDPND.Dp_MINUniversity * T-TCHTBL.Annuity_P2CashValue / T-TCHTBL.Annuity_MinCashValue, 0).
            END.
        END.
        ASSIGN Ld_amt = Ld_amt + T-TCHTBL.Annuity_MinCashValue
               T-TCHTBL.Annuity_MinCashValue = Ld_amt
               Ld_amt1 = Ld_amt1 + T-TCHTBL.Annuity_P1CashValue
               T-TCHTBL.Annuity_P1CashValue = Ld_amt1
               Ld_amt2 = Ld_amt2 + T-TCHTBL.Annuity_P2CashValue
               T-TCHTBL.Annuity_P2CashValue = Ld_amt2.
    END.

    RETURN "".

end procedure.
